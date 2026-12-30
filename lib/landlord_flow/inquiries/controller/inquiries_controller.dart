import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../utils/app_constant.dart';
import '../model/get_landlord_enquiries_model.dart';

// enum InquiryTab { all, open,newInquiry, resolved, inContact, closed }


enum InquiryTab { all, open, resolved, closed }

class InquiryItem {
  InquiryItem({
    required this.id,
    required this.name,
    required this.propertyTitle,
    required this.timeAgo,
    required this.snippet,
    required this.profession,
    required this.location,
  });

  final String id;
  final String name;
  final String propertyTitle;
  final String timeAgo;
  final String snippet;
  final String profession;
  final String location;
}


class InquiriesController extends GetxController {
  final Rx<InquiryTab> selectedTab = InquiryTab.all.obs;
  final RxString selectedPurposeFilter = 'all'.obs;
  //api data
  final RxList<Items> getAllItems = <Items>[].obs;

  void selectPurposeFilter(String purpose) {
    if (selectedPurposeFilter.value == purpose) return;
    selectedPurposeFilter.value = purpose;
    getEnquiries(isRefresh: true);
  }

  // ── Search ───────────────────────────────────────
  final TextEditingController searchTextController = TextEditingController();
  final RxBool isSearchActive = false.obs; // controls search bar visibility
  final RxString searchQuery = ''.obs;     // live search text (lowercased)

  // Pagination
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  int currentPage = 1;
  final int pageSize = 10;
  // Scroll controller for pagination
  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    getEnquiries(isRefresh: true);

    // Scroll end pe next page load karo
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 100) {
        if (hasNextPage.value && !isLoadingMore.value) {
          getEnquiries();
        }
      }
    });

    // Note: search text is wired via TextField's onChanged directly in the
    // screen (see inquiries_screen.dart) instead of a controller listener,
    // to avoid rebuilding/re-wrapping the TextField itself inside Obx.
  }

  // Called from TextField's onChanged — updates search query reactively.
  void onSearchChanged(String value) {
    searchQuery.value = value.trim().toLowerCase();
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchTextController.dispose();
    super.onClose();
  }

  final List<InquiryItem> allItems = [
    InquiryItem(
      id: '1',
      name: 'Tim David',
      propertyTitle: 'Interested in 2BHK Apartment',
      timeAgo: '2 hours ago',
      snippet: 'Hi, I am interested in this property. Is it still available?',
      profession: 'IT Professional',
      location: 'San Francisco',
    ),
    InquiryItem(
      id: '2',
      name: 'Sarah Lee',
      propertyTitle: 'Interested in 1BHK Apartment',
      timeAgo: '5 hours ago',
      snippet: 'Could we schedule a visit this weekend?',
      profession: 'Designer',
      location: 'Oakland',
    ),
    InquiryItem(
      id: '3',
      name: 'James Wilson',
      propertyTitle: 'Interested in Studio',
      timeAgo: '1 day ago',
      snippet: 'Is the rent negotiable?',
      profession: 'Engineer',
      location: 'San Jose',
    ),
  ];

  // Count per tab — search text ke saath bhi consistent count chahiye to
  // hum yaha tab-status + search dono apply karte hain (jo list mein dikhta
  // hai wahi count hoga).
  int countFor(InquiryTab tab) {
    final base = tab == InquiryTab.all
        ? getAllItems
        : getAllItems.where((e) => e.status == _statusFor(tab)).toList();
    if (searchQuery.value.isEmpty) return base.length;
    return base.where(_matchesSearch).length;
  }

  void selectTab(InquiryTab tab) {
    selectedTab.value = tab;
  }

  // ── Tab helpers ──────────────────────────────────
  String tabLabel(InquiryTab tab) {
    switch (tab) {
      case InquiryTab.all:      return 'All';
      case InquiryTab.open:     return 'New';
      case InquiryTab.resolved: return 'Resolved';
      case InquiryTab.closed:   return 'Closed';
    }
  }

  // Status string from API → tab match
  String _statusFor(InquiryTab tab) {
    switch (tab) {
      case InquiryTab.open:     return 'open';
      case InquiryTab.resolved: return 'resolved';
      case InquiryTab.closed:   return 'closed';
      default:                  return '';
    }
  }

  // Ek item search query se match karta hai ya nahi — name, property title,
  // aur latest message content teeno ke against check karte hain.
  bool _matchesSearch(Items e) {
    final q = searchQuery.value;
    if (q.isEmpty) return true;

    final name = e.tenant?.name?.toLowerCase() ?? '';
    final propertyTitle = e.listing?.title?.toLowerCase() ?? '';
    final message = e.latestMessage?.content?.toLowerCase() ?? '';
    final mobile = e.tenant?.mobile?.toLowerCase() ?? '';

    return name.contains(q) ||
        propertyTitle.contains(q) ||
        message.contains(q) ||
        mobile.contains(q);
  }

  // Filtered list based on selected tab + search query
  List<Items> get filteredItems {
    Iterable<Items> result = getAllItems;

    if (selectedTab.value != InquiryTab.all) {
      final status = _statusFor(selectedTab.value);
      result = result.where((e) => e.status == status);
    }

    if (searchQuery.value.isNotEmpty) {
      result = result.where(_matchesSearch);
    }

    return result.toList();
  }

  // ── Search actions ───────────────────────────────
  void toggleSearch() {
    isSearchActive.value = !isSearchActive.value;
    if (!isSearchActive.value) {
      // search band karte waqt query clear kar do
      clearSearch();
    }
  }

  void clearSearch() {
    searchTextController.clear();
    searchQuery.value = '';
  }

  void onSearch() {
    toggleSearch();
  }

  void onFilter() {
    Get.snackbar('Filter', 'Filter inquiries — coming soon', snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> callNumber(String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    print('cleanedNumber == $cleanedNumber');

    final Uri uri = Uri.parse('tel:$cleanedNumber');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      print('Error');
    }
  }

  // ── API ──────────────────────────────────────────
  Future<void> getEnquiries({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      allItems.clear();
      getAllItems.clear();
      isLoading.value = true;
    } else {
      if (isLoadingMore.value) return;
      isLoadingMore.value = true;
    }

    try {
      final queryParams = <String, String>{
        'page': currentPage.toString(),
        'limit': pageSize.toString(),
      };
      if (selectedPurposeFilter.value != 'all') {
        queryParams['purpose'] = selectedPurposeFilter.value;
      }
      final uri = Uri.parse(
        AppConstant.baseUrl + AppConstant.getEnquiries,
      ).replace(queryParameters: queryParams);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer ${token ?? ''}",
        },
      );

      debugPrint("getEnquiries URL: $uri");
      debugPrint("getEnquiries Response: ${response.body}");

      if (response.statusCode == 200) {
        final model = GetLandlordEnquiriesModel.fromJson(
            jsonDecode(response.body));

        final newItems = model.data?.items ?? [];
        getAllItems.addAll(newItems);

        // Pagination update
        final pagination = model.data?.pagination;
        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) currentPage++;

      } else {
        debugPrint('Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint("Error getEnquiries: $e");
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }
}




///working code
/*enum InquiryTab { all, open, resolved, closed }

class InquiryItem {
  InquiryItem({
    required this.id,
    required this.name,
    required this.propertyTitle,
    required this.timeAgo,
    required this.snippet,
    required this.profession,
    required this.location,
  });

  final String id;
  final String name;
  final String propertyTitle;
  final String timeAgo;
  final String snippet;
  final String profession;
  final String location;
}


class InquiriesController extends GetxController {
  final Rx<InquiryTab> selectedTab = InquiryTab.all.obs;
  final RxString selectedPurposeFilter = 'all'.obs;
  //api data
  final RxList<Items> getAllItems = <Items>[].obs;

  void selectPurposeFilter(String purpose) {
    if (selectedPurposeFilter.value == purpose) return;
    selectedPurposeFilter.value = purpose;
    getEnquiries(isRefresh: true);
  }


  // Pagination
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  int currentPage = 1;
  final int pageSize = 10;
  // Scroll controller for pagination
  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    getEnquiries(isRefresh: true);

    // Scroll end pe next page load karo
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 100) {
        if (hasNextPage.value && !isLoadingMore.value) {
          getEnquiries();
        }
      }
    });
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  final List<InquiryItem> allItems = [
    InquiryItem(
      id: '1',
      name: 'Tim David',
      propertyTitle: 'Interested in 2BHK Apartment',
      timeAgo: '2 hours ago',
      snippet: 'Hi, I am interested in this property. Is it still available?',
      profession: 'IT Professional',
      location: 'San Francisco',
    ),
    InquiryItem(
      id: '2',
      name: 'Sarah Lee',
      propertyTitle: 'Interested in 1BHK Apartment',
      timeAgo: '5 hours ago',
      snippet: 'Could we schedule a visit this weekend?',
      profession: 'Designer',
      location: 'Oakland',
    ),
    InquiryItem(
      id: '3',
      name: 'James Wilson',
      propertyTitle: 'Interested in Studio',
      timeAgo: '1 day ago',
      snippet: 'Is the rent negotiable?',
      profession: 'Engineer',
      location: 'San Jose',
    ),
  ];

  // int countFor(InquiryTab tab) {
  //   switch (tab) {
  //     case InquiryTab.all:
  //       return allItems.length;
  //     case InquiryTab.newInquiry:
  //       return 3;
  //     case InquiryTab.inContact:
  //       return 2;
  //     case InquiryTab.closed:
  //       return 3;
  //     case InquiryTab.open:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //     case InquiryTab.resolved:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //   }
  // }
// Count per tab
  int countFor(InquiryTab tab) {
    if (tab == InquiryTab.all) return getAllItems.length;
    final status = _statusFor(tab);
    return getAllItems.where((e) => e.status == status).length;
  }
  void selectTab(InquiryTab tab) {
    selectedTab.value = tab;
  }
// ── Tab helpers ──────────────────────────────────
  String tabLabel(InquiryTab tab) {
    switch (tab) {
      case InquiryTab.all:      return 'All';
      case InquiryTab.open:     return 'New';
      case InquiryTab.resolved: return 'Resolved';
      // case InquiryTab.resolved: return 'In Contact';
      case InquiryTab.closed:   return 'Closed';
    }
  }
  // String tabLabel(InquiryTab tab) {
  //   switch (tab) {
  //     case InquiryTab.all:
  //       return 'All';
  //     case InquiryTab.newInquiry:
  //       return 'New';
  //     case InquiryTab.inContact:
  //       return 'In Contact';
  //     case InquiryTab.closed:
  //       return 'Closed';
  //     case InquiryTab.open:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //     case InquiryTab.resolved:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //   }
  // }
  // Status string from API → tab match
  String _statusFor(InquiryTab tab) {
    switch (tab) {
      case InquiryTab.open:     return 'open';
      case InquiryTab.resolved: return 'resolved';
      case InquiryTab.closed:   return 'closed';
      default:                  return '';
    }
  }

  // Filtered list based on selected tab
  List<Items> get filteredItems {
    if (selectedTab.value == InquiryTab.all) return getAllItems;
    final status = _statusFor(selectedTab.value);
    return getAllItems.where((e) => e.status == status).toList();
  }
  //
  // void selectTab(InquiryTab tab) {
  //   selectedTab.value = tab;
  // }

  void onSearch() {
    Get.snackbar('Search', 'Search inquiries — coming soon', snackPosition: SnackPosition.BOTTOM);
  }

  void onFilter() {
    Get.snackbar('Filter', 'Filter inquiries — coming soon', snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> callNumber(String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    print('cleanedNumber == $cleanedNumber');

    final Uri uri = Uri.parse('tel:$cleanedNumber');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      print('Error');
      // Get.snackbar(
      //   'Error',
      //   'Could not launch dialer',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    }
  }




  // ── API ──────────────────────────────────────────
  Future<void> getEnquiries({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      allItems.clear();
      getAllItems.clear();
      isLoading.value = true;
    } else {
      if (isLoadingMore.value) return;
      isLoadingMore.value = true;
    }

    try {
      final queryParams = <String, String>{
        'page': currentPage.toString(),
        'limit': pageSize.toString(),
      };
      if (selectedPurposeFilter.value != 'all') {
        queryParams['purpose'] = selectedPurposeFilter.value;
      }
      final uri = Uri.parse(
        AppConstant.baseUrl + AppConstant.getEnquiries,
      ).replace(queryParameters: queryParams);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer ${token ?? ''}",
        },
      );

      debugPrint("getEnquiries URL: $uri");
      debugPrint("getEnquiries Response: ${response.body}");

      if (response.statusCode == 200) {
        final model = GetLandlordEnquiriesModel.fromJson(
            jsonDecode(response.body));

        final newItems = model.data?.items ?? [];
        getAllItems.addAll(newItems);

        // Pagination update
        final pagination = model.data?.pagination;
        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) currentPage++;

      } else {
        debugPrint('Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint("Error getEnquiries: $e");
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }
}*/
