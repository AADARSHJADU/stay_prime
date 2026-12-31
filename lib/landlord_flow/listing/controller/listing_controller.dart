import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_submitted_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_basic_screen.dart';
import 'package:stay_prime/landlord_flow/listing/screen/listing_detail_screen.dart';
import 'package:stay_prime/tenant_flow/subscription/screen/tenant_subscription_screen.dart';

import '../../../utils/app_constant.dart';
import '../model/get_listing_model.dart';

enum ListingStatus { all, active, boosted, underReview, reject, archived }

class ListingController extends GetxController {
  final selectedStatus = ListingStatus.all.obs;
  final RxString selectedPurposeFilter = 'all'.obs;
  final RxString selectedSort = 'Newest'.obs;
  final RxList<Items> getListingList = <Items>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  int _currentPage = 1;


  @override
  void onInit() {
    super.onInit();
    fetchListings();
    // Status ya sort change hone par auto re-fetch
    ever(selectedStatus, (_) => fetchListings());
    ever(selectedSort, (_) => fetchListings());
    ever(selectedPurposeFilter, (_) => fetchListings());
  }

  void selectPurposeFilter(String purpose) {
    if (selectedPurposeFilter.value == purpose) return;
    selectedPurposeFilter.value = purpose;
  }

  // Status enum → API filter string
  String _statusToFilter(ListingStatus status) {
    switch (status) {
      case ListingStatus.all:       return '';
      case ListingStatus.active:    return 'approved';
      case ListingStatus.boosted:   return 'boosted';
      case ListingStatus.underReview: return 'pending';
      case ListingStatus.reject:    return 'rejected';
      case ListingStatus.archived:  return 'archived';
    }
  }

  // Future<void> fetchListings() async {
  //   try {
  //     isLoading.value = true;
  //
  //     SharedPreferences prefs = await SharedPreferences.getInstance();
  //     String? token = prefs.getString('token');
  //
  //     if (token == null || token.isEmpty) {
  //       debugPrint('Token not found');
  //       return;
  //     }
  //
  //     // Query params build karo
  //     final filter = _statusToFilter(selectedStatus.value);
  //     final sort = selectedSort.value.toLowerCase();
  //
  //     String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}?sort=$sort';
  //     if (filter.isNotEmpty) url += '&filter=$filter';
  //
  //     debugPrint('fetchListings URL: $url');
  //
  //     final response = await http.get(
  //       Uri.parse(url),
  //       headers: {
  //         "Accept": "application/json",
  //         "Content-Type": "application/json",
  //         "Authorization": "Bearer $token",
  //       },
  //     );
  //
  //     debugPrint('fetchListings status: ${response.statusCode}');
  //     debugPrint('fetchListings body: ${response.body}');
  //
  //     if (response.statusCode == 200) {
  //       final model = GetListingModel.fromJson(jsonDecode(response.body));
  //       getListingList.assignAll(model.data?.items ?? []);
  //     } else {
  //       final responseData = jsonDecode(response.body);
  //       debugPrint('Error: ${responseData['message']}');
  //     }
  //   } catch (e) {
  //     debugPrint('Error fetchListings: $e');
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
  Future<void> fetchListings({bool loadMore = false}) async {
    debugPrint('fetchAllListingsApi');
    // Agar already load ho rha hai to skip
    if (isLoading.value || isLoadingMore.value) return;

    if (loadMore) {
      if (!hasNextPage.value) return;   // aur page nahi hai
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      if (token == null || token.isEmpty) return;

      final filter = _statusToFilter(selectedStatus.value);
      final sort = selectedSort.value.toLowerCase();
      final page = loadMore ? _currentPage : 1;

      String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}'
          '?sort=$sort&page=$page&limit=10';
      if (filter.isNotEmpty) url += '&filter=$filter';
      if (selectedPurposeFilter.value != 'all') {
        url += '&purpose=${selectedPurposeFilter.value}';
      }

      debugPrint('token: $token');
      debugPrint('fetchAllListingsApi URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('fetchAllListingsApi status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = GetListingModel.fromJson(jsonDecode(response.body));
        final newItems = model.data?.items ?? [];
        final pagination = model.data?.pagination;

        if (loadMore) {
          getListingList.addAll(newItems);    // ✅ append karo
        } else {
          getListingList.assignAll(newItems); // ✅ replace karo
          _currentPage = 1;
        }

        // Pagination state update
        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) _currentPage++;  // ✅ next page ready

        debugPrint('Page: $page | hasNextPage: ${hasNextPage.value} | total: ${getListingList.length}');
      } else {
        debugPrint('fetchAllListingsApi Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {

      debugPrint('Error fetchAllListingsApi: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }
  // Items → ListingStatus convert
  ListingStatus _itemStatus(Items item) {
    if (item.isArchived == true) return ListingStatus.archived;
    switch (item.status) {
      case 'approved':  return ListingStatus.active;
      case 'pending':   return ListingStatus.underReview;
      case 'rejected':  return ListingStatus.reject;
      default:          return ListingStatus.all;
    }
  }

  String statusLabel(ListingStatus status) {
    switch (status) {
      case ListingStatus.all:         return 'All';
      case ListingStatus.active:      return 'Active';
      case ListingStatus.boosted:     return 'Boosted';
      case ListingStatus.underReview: return 'Under Review';
      case ListingStatus.reject:      return 'Reject';
      case ListingStatus.archived:    return 'Archived';
    }
  }

  Color statusColor(ListingStatus status) {
    switch (status) {
      case ListingStatus.active:      return const Color(0xff16A34A);
      case ListingStatus.boosted:     return const Color(0xff2563EB);
      case ListingStatus.underReview: return const Color(0xffF59E0B);
      case ListingStatus.reject:      return const Color(0xff6B7280);
      case ListingStatus.archived:    return const Color(0xff9CA3AF);
      case ListingStatus.all:         return const Color(0xff2563EB);
    }
  }

  Future<void> openBoostProperty(String listingId) async {
    await Get.to(
      () => TenantSubscriptionScreen(),
      arguments: {
        'whichCall': 'landlord',
        'listingId': listingId,
      },
    );
    fetchListings();
  }

  Future<void> updateSaleStatus({
    required String listingId,
    required String saleStatus,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      if (token.isEmpty) return;

      final url =
          '${AppConstant.baseUrl}${AppConstant.landlordListings}/$listingId/sale-status';
      final response = await http.patch(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"saleStatus": saleStatus}),
      );

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        Get.snackbar(
          'Updated',
          body['message']?.toString() ?? 'Sale status updated',
          snackPosition: SnackPosition.BOTTOM,
        );
        await fetchListings();
      } else {
        Get.snackbar(
          'Error',
          body['message']?.toString() ?? 'Could not update sale status',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('Error updateSaleStatus: $e');
    }
  }

  void changeStatus(ListingStatus status) => selectedStatus.value = status;

  void toggleSort() {
    selectedSort.value = selectedSort.value == 'Newest' ? 'Oldest' : 'Newest';
  }

  void onAddNew() {
    AddListingSubmittedController.clearListingFlowControllers();
    Get.to(() => AddListingBasicScreen());
  }
  void onView(String id)       => Get.to(() => ListingDetailScreen(),
      arguments: {'id': id});
  void onEdit(String id) async {
    debugPrint('Edit listing id: $id');
    await _fetchAndEditListing(id);
  }
  void onMore(String id)       {}
  void onContinueEditing(String id) {}
  void onRestore(String id)    {}

  Future<void> _fetchAndEditListing(String listingId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      
      if (token == null || token.isEmpty) {
        debugPrint('Token not found');
        return;
      }

      String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}/$listingId';
      debugPrint('Fetch listing for edit URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('Fetch listing status: ${response.statusCode}');
      debugPrint('Fetch listing response: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final listingData = responseData['data'];

        print('listingData===$listingData');
        AddListingSubmittedController.clearListingFlowControllers();
        // Navigate to edit flow with listing data
        Get.to(
          () => AddListingBasicScreen(),
          arguments: {
            'isEdit': true,
            'listingId': listingId,
            'listingData': listingData,
          },
        );
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Failed to fetch listing details',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('Error fetching listing for edit: $e');
      Get.snackbar(
        'Error',
        'Failed to load listing details',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> listingArchive(String listingId,bool isArchived) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        debugPrint('Token not found');
        return;
      }

      String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}/$listingId/archive';
      debugPrint('token: $token');
      debugPrint('listingId: $listingId');
      debugPrint('listingArchive for edit URL: $url');

      final response = await http.patch(
        body: jsonEncode({
          "isArchived": isArchived,
        }),
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('listingArchive status: ${response.statusCode}');
      debugPrint('listingArchive response: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final listingData = responseData['data'];

        Get.snackbar(
          'Success',
          responseData['message'] ?? 'Failed to fetch listing details',
          snackPosition: SnackPosition.BOTTOM,
        );

        getListingList.refresh();
        update();
        getListingList.removeWhere(
              (e) => e.listingId == listingId,
        );
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Failed to fetch listing details',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('Error fetching listing for edit: $e');
      Get.snackbar(
        'Error',
        'Failed to load listing details',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }




}
// enum ListingStatus { all, active, underReview, draft, archived }
// //active==approved,underReview=pending,reject=reject,archived=archived
class ListingItem {
  ListingItem({
    required this.id,
    required this.title,
    required this.location,
    required this.price,
    required this.beds,
    required this.baths,
    required this.furnished,
    required this.status,
    this.imageUrl,
    this.listingId,
  });
  final String? imageUrl;    // ✅ new
  final String? listingId;    // ✅ new

  final String id;
  final String title;
  final String location;
  final String price;
  final String beds;
  final String baths;
  final String furnished;
  final ListingStatus status;
}
//
// class ListingController extends GetxController {
//   final selectedStatus = ListingStatus.all.obs;
//   final RxString selectedSort = 'Newest'.obs;
//
//   final List<ListingItem> allListings = [
//     ListingItem(
//       id: '1',
//       title: '1 BHK Apartment in San Francisco',
//       location: '76 Howard St, San Francisco',
//       price: '\$85/Month',
//       beds: '1',
//       baths: '1',
//       furnished: 'Furnished',
//       status: ListingStatus.active,
//     ),
//     ListingItem(
//       id: '2',
//       title: '1 BHK Apartment in San Francisco',
//       location: '76 Howard St, San Francisco',
//       price: '\$85/Month',
//       beds: '1',
//       baths: '1',
//       furnished: 'Furnished',
//       status: ListingStatus.underReview,
//     ),
//     ListingItem(
//       id: '3',
//       title: '1 BHK Apartment in San Francisco',
//       location: '76 Howard St, San Francisco',
//       price: '\$85/Month',
//       beds: '1',
//       baths: '1',
//       furnished: 'Furnished',
//       status: ListingStatus.reject,
//     ),
//     ListingItem(
//       id: '4',
//       title: '1 BHK Apartment in San Francisco',
//       location: '76 Howard St, San Francisco',
//       price: '\$85/Month',
//       beds: '1',
//       baths: '1',
//       furnished: 'Furnished',
//       status: ListingStatus.archived,
//     ),
//     // ListingItem(
//     //   id: '5',
//     //   title: '2 BHK Apartment in San Francisco',
//     //   location: '315 Mission St, San Francisco',
//     //   price: '\$125/Month',
//     //   beds: '2',
//     //   baths: '2',
//     //   furnished: 'Semi-furnished',
//     //   status: ListingStatus.active,
//     // ),
//   ];
//
//   List<ListingItem> get filteredListings {
//     final status = selectedStatus.value;
//     final listings = status == ListingStatus.all
//         ? allListings
//         : allListings.where((item) => item.status == status).toList();
//     if (selectedSort.value == 'Oldest') {
//       return listings.reversed.toList();
//     }
//     return [...listings];
//   }
//   final RxList<GetListingDataModel> getListingList =
//       <GetListingDataModel>[].obs;
//   String statusLabel(ListingStatus status) {
//     switch (status) {
//       case ListingStatus.all:
//         return 'All';
//       case ListingStatus.active:
//         return 'Active';
//       case ListingStatus.underReview:
//         return 'Under Review';
//       case ListingStatus.reject:
//         return 'Reject';
//       case ListingStatus.archived:
//         return 'Archived';
//     }
//   }
//
//   Color statusColor(ListingStatus status) {
//     switch (status) {
//       case ListingStatus.active:
//         return const Color(0xff16A34A);
//       case ListingStatus.underReview:
//         return const Color(0xffF59E0B);
//       case ListingStatus.reject:
//         return const Color(0xff6B7280);
//       case ListingStatus.archived:
//         return const Color(0xff9CA3AF);
//       case ListingStatus.all:
//         return const Color(0xff2563EB);
//     }
//   }
//
//   void changeStatus(ListingStatus status) {
//     selectedStatus.value = status;
//   }
//
//   void toggleSort() {
//     selectedSort.value = selectedSort.value == 'Newest' ? 'Oldest' : 'Newest';
//   }
//
//   void onAddNew() {
//     Get.to(() => AddListingBasicScreen());
//   }
//
//   void onView(String id) {
//     Get.to(() => ListingDetailScreen(), arguments: {'id': id});
//   }
//
//   void onEdit(String id) {
//     // Get.snackbar('Edit', 'Edit listing #$id');
//   }
//
//   void onMore(String id) {
//     // Get.snackbar('More', 'More actions for #$id');
//   }
//
//   void onContinueEditing(String id) {
//     // Get.snackbar('Draft', 'Continue editing listing #$id');
//   }
//
//   void onRestore(String id) {
//     // Get.snackbar('Restore', 'Restore listing #$id');
//   }
//
//   Future<void> landlordListingType() async {
//     debugPrint("landlordListingType");
//     try {
//       String url = AppConstant.baseUrl + AppConstant.landlordListingType;
//
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       String? token = prefs.getString('token');
//
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {
//           "Accept": "application/json",
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $token",
//         },
//       );
//       debugPrint("url==$url");
//       debugPrint("response.statusCode==${response.statusCode}");
//       if (response.statusCode == 200) {
//         final model = GetListingModel.fromJson(jsonDecode(response.body));
//
//         getListingList = model.data?.items??[];
//
//
//       }
//     } catch (e) {
//       debugPrint("Error landlordListingType: $e");
//     }
//   }
//
//
//
//
//
// }