import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_submitted_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_basic_screen.dart';
import 'package:stay_prime/landlord_flow/inquiries/controller/inquiries_controller.dart';
import 'package:stay_prime/landlord_flow/inquiries/screen/chat_screen.dart';
import 'package:stay_prime/landlord_flow/inquiries/screen/inquires_screen.dart';
import 'package:stay_prime/landlord_flow/listing/model/get_listing_model.dart';
import 'package:stay_prime/landlord_flow/listing/screen/listing_detail_screen.dart';
import 'package:stay_prime/landlord_flow/received_bookings/model/landlord_received_booking_model.dart';
import 'package:stay_prime/tenant_flow/subscription/screen/tenant_subscription_screen.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/listing_utils.dart';
import 'package:url_launcher/url_launcher.dart';

class ReceivedBookingsController extends GetxController {
  final Rx<BookingStayFilter> selectedStayFilter = BookingStayFilter.all.obs;
  final Rx<BookingPurposeFilter> selectedPurposeFilter =
      BookingPurposeFilter.all.obs;
  final Rx<BookingStateFilter> selectedStateFilter =
      BookingStateFilter.all.obs;
  final Rx<ReceivedMainFilter> selectedMainFilter =
      ReceivedMainFilter.booked.obs;
  final RxString selectedSaleStatusFilter = 'all'.obs;
  final RxString selectedSort = 'newest'.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  final RxList<ReceivedBookingItem> shortStayBookings =
      <ReceivedBookingItem>[].obs;
  final RxList<ReceivedBookingItem> longStayBookings =
      <ReceivedBookingItem>[].obs;
  final RxList<ReceivedSaleEnquiryItem> saleEnquiries =
      <ReceivedSaleEnquiryItem>[].obs;
  final RxList<Items> propertyListings = <Items>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString updatingBookingId = ''.obs;
  final RxString actionListingId = ''.obs;
  final RxString errorMessage = ''.obs;

  final ScrollController scrollController = ScrollController();
  Timer? _searchDebounce;

  int _shortPage = 1;
  int _longPage = 1;
  int _salePage = 1;
  int _listingsPage = 1;
  bool _shortHasMore = false;
  bool _longHasMore = false;
  bool _saleHasMore = false;
  bool _listingsHasMore = false;

  static const int _pageLimit = 10;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    refreshBookings();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      loadMore();
    }
  }

  List<ReceivedMainFilter> get availableMainFilters =>
      ReceivedMainFilterX.optionsForPurpose(selectedPurposeFilter.value);

  bool get isBookingsView =>
      selectedMainFilter.value == ReceivedMainFilter.booked;

  bool get isSaleEnquiriesView =>
      selectedMainFilter.value == ReceivedMainFilter.saleEnquiries &&
      selectedPurposeFilter.value == BookingPurposeFilter.sale;

  bool get isPropertyListingsView => !isBookingsView && !isSaleEnquiriesView;

  bool get isShowingSaleEnquiries => isSaleEnquiriesView;

  void selectStayFilter(BookingStayFilter filter) {
    if (selectedStayFilter.value == filter) return;
    selectedStayFilter.value = filter;
  }

  void selectMainFilter(ReceivedMainFilter filter) {
    if (selectedMainFilter.value == filter) return;
    selectedMainFilter.value = filter;
    refreshBookings();
  }

  void selectPurposeFilter(BookingPurposeFilter filter) {
    if (selectedPurposeFilter.value == filter) return;
    selectedPurposeFilter.value = filter;

    if (filter == BookingPurposeFilter.sale &&
        selectedMainFilter.value == ReceivedMainFilter.booked) {
      selectedMainFilter.value = ReceivedMainFilter.saleEnquiries;
    } else if (filter != BookingPurposeFilter.sale &&
        selectedMainFilter.value == ReceivedMainFilter.saleEnquiries) {
      selectedMainFilter.value = ReceivedMainFilter.booked;
    }

    if (filter != BookingPurposeFilter.sale) {
      selectedSaleStatusFilter.value = 'all';
    }

    refreshBookings();
  }

  void selectSaleStatusFilter(String saleStatus) {
    if (selectedSaleStatusFilter.value == saleStatus) return;
    selectedSaleStatusFilter.value = saleStatus;
    if (isPropertyListingsView) {
      refreshBookings();
    }
  }

  void selectSortOrder(String sort) {
    if (selectedSort.value == sort) return;
    selectedSort.value = sort;
    if (isPropertyListingsView) {
      refreshBookings();
    }
  }

  void onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      final trimmed = value.trim();
      if (searchQuery.value == trimmed) return;
      searchQuery.value = trimmed;
      if (isPropertyListingsView) {
        refreshBookings();
      }
    });
  }

  void clearSearch() {
    searchController.clear();
    _searchDebounce?.cancel();
    if (searchQuery.value.isNotEmpty) {
      searchQuery.value = '';
      if (isPropertyListingsView) {
        refreshBookings();
      }
    }
  }

  void selectStateFilter(BookingStateFilter filter) {
    if (selectedStateFilter.value == filter) return;
    selectedStateFilter.value = filter;
  }

  List<ReceivedBookingItem> get filteredBookings {
    final stay = selectedStayFilter.value;
    final purpose = selectedPurposeFilter.value;
    final state = selectedStateFilter.value;

    final List<ReceivedBookingItem> source;
    if (stay == BookingStayFilter.shortStay) {
      source = shortStayBookings.toList();
    } else if (stay == BookingStayFilter.longStay) {
      source = longStayBookings.toList();
    } else {
      source = [...shortStayBookings, ...longStayBookings];
      source.sort((a, b) {
        final da = a.createdDateTime;
        final db = b.createdDateTime;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return db.compareTo(da);
      });
    }

    return source
        .where(
          (item) =>
              item.matchesStay(stay) &&
              item.matchesPurpose(purpose) &&
              item.matchesState(state),
        )
        .toList();
  }

  List<ReceivedSaleEnquiryItem> get filteredSaleEnquiries {
    final state = selectedStateFilter.value;
    return saleEnquiries.where((e) => e.matchesState(state)).toList();
  }

  Future<void> refreshBookings() async {
    isLoading.value = true;
    errorMessage.value = '';
    _shortPage = 1;
    _longPage = 1;
    _salePage = 1;
    _listingsPage = 1;

    try {
      if (isSaleEnquiriesView) {
        await fetchSaleEnquiries(loadMore: false);
      } else if (isPropertyListingsView) {
        await fetchLandlordListings(loadMore: false);
      } else {
        await Future.wait([
          fetchShortStayBookings(loadMore: false),
          fetchLongStayBookings(loadMore: false),
        ]);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value) return;

    if (isSaleEnquiriesView) {
      if (!_saleHasMore) return;
      isLoadingMore.value = true;
      try {
        await fetchSaleEnquiries(loadMore: true);
      } finally {
        isLoadingMore.value = false;
      }
      return;
    }

    if (isPropertyListingsView) {
      if (!_listingsHasMore) return;
      isLoadingMore.value = true;
      try {
        await fetchLandlordListings(loadMore: true);
      } finally {
        isLoadingMore.value = false;
      }
      return;
    }

    final stay = selectedStayFilter.value;
    final needShort =
        (stay == BookingStayFilter.all || stay == BookingStayFilter.shortStay) &&
            _shortHasMore;
    final needLong =
        (stay == BookingStayFilter.all || stay == BookingStayFilter.longStay) &&
            _longHasMore;

    if (!needShort && !needLong) return;

    isLoadingMore.value = true;
    try {
      await Future.wait([
        if (needShort) fetchShortStayBookings(loadMore: true),
        if (needLong) fetchLongStayBookings(loadMore: true),
      ]);
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? '';
  }

  Map<String, dynamic> _extractPayloadData(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) return <String, dynamic>{};
    final inner = decoded['data'];
    if (inner is Map<String, dynamic>) return inner;
    return decoded;
  }

  List<dynamic> _extractItems(Map<String, dynamic> payload) {
    final raw = payload['items'] ?? payload['rows'];
    if (raw is List) return raw;
    return const [];
  }

  bool _extractHasNextPage(Map<String, dynamic> payload, int currentPage) {
    final pagination = payload['pagination'];
    if (pagination is Map<String, dynamic>) {
      if (pagination['hasNextPage'] is bool) {
        return pagination['hasNextPage'] as bool;
      }
      final totalPages = int.tryParse('${pagination['totalPages'] ?? 1}') ?? 1;
      return currentPage < totalPages;
    }
    final totalPages = int.tryParse('${payload['totalPages'] ?? 1}') ?? 1;
    return currentPage < totalPages;
  }

  Future<void> fetchLandlordListings({bool loadMore = false}) async {
    try {
      final token = await _getToken();
      if (token.isEmpty) return;

      final page = loadMore ? _listingsPage : 1;
      final queryParams = <String, String>{
        'page': '$page',
        'limit': '$_pageLimit',
        'sort': selectedSort.value,
      };

      if (selectedPurposeFilter.value != BookingPurposeFilter.all) {
        queryParams['purpose'] =
            selectedPurposeFilter.value == BookingPurposeFilter.sale
                ? 'sale'
                : 'rent';
      }

      if (selectedPurposeFilter.value == BookingPurposeFilter.sale &&
          selectedSaleStatusFilter.value != 'all') {
        queryParams['saleStatus'] = selectedSaleStatusFilter.value;
      }

      if (searchQuery.value.isNotEmpty) {
        queryParams['search'] = searchQuery.value;
      }

      if (selectedMainFilter.value != ReceivedMainFilter.all &&
          selectedMainFilter.value != ReceivedMainFilter.booked &&
          selectedMainFilter.value != ReceivedMainFilter.saleEnquiries) {
        queryParams['filter'] = selectedMainFilter.value.apiValue;
      }

      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.landlordListings}',
      ).replace(queryParameters: queryParams);

      debugPrint('fetchLandlordListings (ReceivedBookings) URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('fetchLandlordListings status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = GetListingModel.fromJson(jsonDecode(response.body));
        final newItems = model.data?.items ?? [];
        final pagination = model.data?.pagination;

        if (loadMore) {
          propertyListings.addAll(newItems);
        } else {
          propertyListings.assignAll(newItems);
          _listingsPage = 1;
        }
        _listingsHasMore = pagination?.hasNextPage ?? false;
        if (_listingsHasMore) _listingsPage++;
      } else {
        final body = jsonDecode(response.body);
        errorMessage.value =
            (body is Map ? body['message']?.toString() : null) ??
                'Failed to load listings';
      }
    } catch (e) {
      debugPrint('fetchLandlordListings error: $e');
    }
  }

  Future<void> fetchShortStayBookings({bool loadMore = false}) async {
    try {
      final token = await _getToken();
      if (token.isEmpty) return;

      final page = loadMore ? _shortPage : 1;
      final url = '${AppConstant.baseUrl}${AppConstant.landlordBookings}'
          '?page=$page&limit=$_pageLimit&stayType=short_stay';

      debugPrint('fetchShortStayBookings URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('fetchShortStayBookings status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final payload = _extractPayloadData(jsonDecode(response.body));
        final parsed = _extractItems(payload)
            .whereType<Map<String, dynamic>>()
            .map(
              (item) => ReceivedBookingItem.fromJson(
                item,
                defaultStayType: 'short_stay',
              ),
            )
            .toList();

        if (loadMore) {
          shortStayBookings.addAll(parsed);
        } else {
          shortStayBookings.assignAll(parsed);
          _shortPage = 1;
        }
        _shortHasMore = _extractHasNextPage(payload, page);
        if (_shortHasMore) _shortPage++;
      } else {
        final body = jsonDecode(response.body);
        errorMessage.value =
            (body is Map ? body['message']?.toString() : null) ??
                'Failed to load bookings';
      }
    } catch (e) {
      debugPrint('fetchShortStayBookings error: $e');
      if (shortStayBookings.isEmpty && longStayBookings.isEmpty) {
        errorMessage.value = 'Unable to load bookings. Please try again.';
      }
    }
  }

  Future<void> fetchLongStayBookings({bool loadMore = false}) async {
    try {
      final token = await _getToken();
      if (token.isEmpty) return;

      final page = loadMore ? _longPage : 1;
      final url = '${AppConstant.baseUrl}${AppConstant.landlordLongStayBookings}'
          '?page=$page&limit=$_pageLimit';

      debugPrint('fetchLongStayBookings URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('fetchLongStayBookings status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final payload = _extractPayloadData(jsonDecode(response.body));
        final parsed = _extractItems(payload)
            .whereType<Map<String, dynamic>>()
            .map(
              (item) => ReceivedBookingItem.fromJson(
                item,
                defaultStayType: 'long_stay',
              ),
            )
            .toList();

        if (loadMore) {
          longStayBookings.addAll(parsed);
        } else {
          longStayBookings.assignAll(parsed);
          _longPage = 1;
        }
        _longHasMore = _extractHasNextPage(payload, page);
        if (_longHasMore) _longPage++;
      } else {
        final body = jsonDecode(response.body);
        errorMessage.value =
            (body is Map ? body['message']?.toString() : null) ??
                'Failed to load long stay bookings';
      }
    } catch (e) {
      debugPrint('fetchLongStayBookings error: $e');
      if (shortStayBookings.isEmpty && longStayBookings.isEmpty) {
        errorMessage.value = 'Unable to load bookings. Please try again.';
      }
    }
  }

  Future<void> fetchSaleEnquiries({bool loadMore = false}) async {
    try {
      final token = await _getToken();
      if (token.isEmpty) return;

      final page = loadMore ? _salePage : 1;
      final url = '${AppConstant.baseUrl}${AppConstant.getEnquiries}'
          '?purpose=sale&asLandlord=true&page=$page&limit=$_pageLimit';

      debugPrint('fetchSaleEnquiries URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('fetchSaleEnquiries status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final payload = _extractPayloadData(jsonDecode(response.body));
        final parsed = _extractItems(payload)
            .whereType<Map<String, dynamic>>()
            .map(ReceivedSaleEnquiryItem.fromJson)
            .toList();

        if (loadMore) {
          saleEnquiries.addAll(parsed);
        } else {
          saleEnquiries.assignAll(parsed);
          _salePage = 1;
        }
        _saleHasMore = _extractHasNextPage(payload, page);
        if (_saleHasMore) _salePage++;
      }
    } catch (e) {
      debugPrint('fetchSaleEnquiries error: $e');
    }
  }

  Future<void> approveLongStayApplication(String bookingId) async {
    if (bookingId.isEmpty || updatingBookingId.value.isNotEmpty) return;
    try {
      updatingBookingId.value = bookingId;
      final token = await _getToken();
      if (token.isEmpty) return;

      final url =
          '${AppConstant.baseUrl}${AppConstant.landlordLongStayBookings}/$bookingId/status';
      debugPrint('approveLongStayApplication URL: $url');

      final response = await http.put(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': 'confirmed'}),
      );

      debugPrint(
        'approveLongStayApplication status: ${response.statusCode} body: ${response.body}',
      );

      if (response.statusCode == 200) {
        markLongStayBookingApprovedLocally(bookingId);
        Get.snackbar(
          'Success',
          'Booking status updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await fetchLongStayBookings(loadMore: false);
      } else {
        final body = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          (body is Map ? body['message']?.toString() : null) ??
              'Failed to update status',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('approveLongStayApplication error: $e');
      Get.snackbar(
        'Error',
        'Failed to update booking status',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      updatingBookingId.value = '';
    }
  }

  void markLongStayBookingApprovedLocally(String bookingId) {
    final idx = longStayBookings.indexWhere((b) => b.bookingId == bookingId);
    if (idx != -1) {
      longStayBookings[idx] = longStayBookings[idx].copyWith(
        status: 'confirmed',
      );
      longStayBookings.refresh();
    }
  }

  void openListingDetails(String listingId) {
    if (listingId.trim().isEmpty) return;
    Get.to(() => ListingDetailScreen(), arguments: {'id': listingId});
  }

  Future<void> onEditListing(String listingId) async {
    if (listingId.trim().isEmpty || actionListingId.value.isNotEmpty) return;
    try {
      actionListingId.value = listingId;
      final token = await _getToken();
      if (token.isEmpty) return;

      final url = '${AppConstant.baseUrl}${AppConstant.landlordListings}/$listingId';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final listingData = responseData['data'];
        AddListingSubmittedController.clearListingFlowControllers();
        await Get.to(
          () => AddListingBasicScreen(),
          arguments: {
            'isEdit': true,
            'listingId': listingId,
            'listingData': listingData,
          },
        );
        await fetchLandlordListings(loadMore: false);
      } else {
        final body = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          (body is Map ? body['message']?.toString() : null) ??
              'Failed to load listing details',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('onEditListing error: $e');
      Get.snackbar(
        'Error',
        'Failed to load listing details',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      actionListingId.value = '';
    }
  }

  Future<void> onBoostListing(String listingId) async {
    if (listingId.trim().isEmpty) return;
    await Get.to(
      () => TenantSubscriptionScreen(),
      arguments: {
        'whichCall': 'landlord',
        'listingId': listingId,
      },
    );
    await fetchLandlordListings(loadMore: false);
  }

  Future<void> onToggleArchiveListing(String listingId, bool isArchived) async {
    if (listingId.trim().isEmpty || actionListingId.value.isNotEmpty) return;
    try {
      actionListingId.value = listingId;
      final token = await _getToken();
      if (token.isEmpty) return;

      final url =
          '${AppConstant.baseUrl}${AppConstant.landlordListings}/$listingId/archive';
      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'isArchived': isArchived}),
      );

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        Get.snackbar(
          'Success',
          (body is Map ? body['message']?.toString() : null) ??
              (isArchived ? 'Property archived' : 'Property unarchived'),
          snackPosition: SnackPosition.BOTTOM,
        );
        await fetchLandlordListings(loadMore: false);
      } else {
        Get.snackbar(
          'Error',
          (body is Map ? body['message']?.toString() : null) ??
              'Failed to update archive status',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('onToggleArchiveListing error: $e');
    } finally {
      actionListingId.value = '';
    }
  }

  Future<void> onUpdateSaleStatus({
    required String listingId,
    required String saleStatus,
  }) async {
    if (listingId.trim().isEmpty) return;
    try {
      final token = await _getToken();
      if (token.isEmpty) return;

      final url =
          '${AppConstant.baseUrl}${AppConstant.landlordListings}/$listingId/sale-status';
      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'saleStatus': saleStatus}),
      );

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        Get.snackbar(
          'Updated',
          (body is Map ? body['message']?.toString() : null) ??
              'Sale status updated',
          snackPosition: SnackPosition.BOTTOM,
        );
        await fetchLandlordListings(loadMore: false);
      } else {
        Get.snackbar(
          'Error',
          (body is Map ? body['message']?.toString() : null) ??
              'Could not update sale status',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('onUpdateSaleStatus error: $e');
    }
  }

  void openMessagesForListing({String? purpose}) {
    if (purpose == 'sale' && Get.isRegistered<InquiriesController>()) {
      Get.find<InquiriesController>().selectPurposeFilter('sale');
    }
    Get.to(() => InquiresScreen(showBackButton: true));
  }

  void openSaleEnquiryChat(ReceivedSaleEnquiryItem item) {
    Get.to(
      () => const ChatScreen(),
      arguments: {
        'image': ListingUtils.resolveImageUrl(item.buyerProfilePic),
        'name': item.buyerName,
        'enquiryId': item.id,
      },
    );
  }

  Future<void> callTenant(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) return;
    final uri = Uri.parse('tel:$cleaned');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
