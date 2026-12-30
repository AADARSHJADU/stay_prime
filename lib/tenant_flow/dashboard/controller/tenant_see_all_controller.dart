import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/dashboard/model/tenant_listing_model.dart';
import 'package:stay_prime/tenant_flow/saved_booking/controller/save_booking_list_controller.dart';
import 'package:stay_prime/tenant_flow/search/screen/tenant_map_stays_screen.dart';
import 'package:stay_prime/utils/app_constant.dart';

class TenantSeeAllController extends GetxController {
  final int? listingTypeId;
  final int? propertyTypeId;
  final String? categoryName;
  final String purpose;

  TenantSeeAllController({
    String? initialSection,
    this.listingTypeId,
    this.propertyTypeId,
    this.categoryName,
    this.purpose = 'rent',
  }) {
    if (initialSection != null && initialSection.isNotEmpty) {
      selectedSection.value = initialSection;
    }
  }

  final RxList<Items> listings = <Items>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  final RxInt totalCount = 0.obs;

  int _currentPage = 1;
  final int limit = 10;

  final RxString selectedSection = 'All'.obs;
  final RxString sortBy = 'newest'.obs;

  bool get isSaleMode => purpose == 'sale';

  List<String> get availableSections {
    if (isSaleMode) {
      return categoryName != null
          ? ['All', 'Featured for Sale']
          : ['All', 'Featured for Sale', 'Recently Added'];
    }
    return categoryName != null
        ? ['All', 'Trending Stays', 'Featured Properties']
        : ['All', 'Trending Stays', 'Featured Properties', 'Recommended'];
  }

  final searchController = TextEditingController();
  final RxString searchKeyword = ''.obs;
  final ScrollController scrollController = ScrollController();
  Timer? _debounceTimer;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    fetchListings(initial: true);
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;

    // Load more when user scrolls within 180px of bottom
    if (maxScroll - currentScroll <= 180) {
      if (!isLoading.value && !isLoadingMore.value && hasNextPage.value) {
        fetchListings(loadMore: true);
      }
    }
  }

  Future<void> fetchListings({
    bool loadMore = false,
    bool initial = false,
  }) async {
    if (loadMore) {
      if (isLoadingMore.value || !hasNextPage.value) return;
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
      _currentPage = 1;
    }

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      final page = loadMore ? _currentPage : 1;
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
        if (isSaleMode) 'purpose': 'sale',
        if (isSaleMode) 'sort': sortBy.value,
      };

      if (listingTypeId != null) {
        queryParams['listingTypeId'] = listingTypeId.toString();
      }
      if (propertyTypeId != null) {
        queryParams['propertyTypeId'] = propertyTypeId.toString();
      }

      final section = selectedSection.value.toLowerCase();
      if (section.contains('trending')) {
        queryParams['isTrending'] = 'true';
      } else if (section.contains('featured')) {
        queryParams['isFeatured'] = 'true';
      } else if (section.contains('recently added')) {
        queryParams['sort'] = 'newest';
      }

      final query = searchKeyword.value.trim();
      if (query.isNotEmpty) {
        queryParams['search'] = query;
      }

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.tenantListings}?$queryString',
      );

      debugPrint('TenantSeeAll fetch URL => $uri');

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      );

      debugPrint('TenantSeeAll status code => ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = TenantListingModel.fromJson(jsonDecode(response.body));
        final newItems = model.data?.items ?? [];
        final pagination = model.data?.pagination;

        if (loadMore) {
          listings.addAll(newItems);
        } else {
          listings.assignAll(newItems);
          _currentPage = 1;
        }

        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) {
          _currentPage++;
        }

        totalCount.value = pagination?.totalItems ?? listings.length;
        debugPrint(
          'Loaded ${listings.length} items (hasNextPage: ${hasNextPage.value}, nextPage: $_currentPage)',
        );
      } else {
        debugPrint(
          'TenantSeeAll Error response: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('TenantSeeAll fetchListings exception => $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void onSectionChanged(String section) {
    if (selectedSection.value == section) return;
    selectedSection.value = section;
    fetchListings();
  }

  void changeSort(String sort) {
    if (sortBy.value == sort) return;
    sortBy.value = sort;
    fetchListings();
  }

  void openMapView() {
    Get.to(
      () => TenantMapStaysScreen(),
      arguments: {
        'purpose': purpose,
        'destination': searchKeyword.value.trim(),
        'search': searchKeyword.value.trim(),
        'city': '',
        'state': '',
        'propertyTypeId': propertyTypeId,
        'listingTypeId': listingTypeId,
      },
    );
  }

  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      searchKeyword.value = query;
      fetchListings();
    });
  }

  void clearSearch() {
    searchController.clear();
    searchKeyword.value = '';
    fetchListings();
  }

  Future<void> toggleFavorite(Items item) async {
    final listingId = item.listingId?.toString();
    if (listingId == null || listingId.isEmpty) return;

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        Get.snackbar(
          'Login Required',
          'Please login to save properties to your wishlist.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final url = '${AppConstant.baseUrl}${AppConstant.addFavoritesListing}';
      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode({'listingId': listingId}),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final bool isFavorited = data['data']?['isFavorited'] ?? false;

        final index = listings.indexWhere((e) => e.listingId == listingId);
        if (index != -1) {
          listings[index].favCount = isFavorited ? 1 : 0;
          listings.refresh();
        }

        if (Get.isRegistered<SaveBookingListController>()) {
          Get.find<SaveBookingListController>().getWishListApi();
        }
      }
    } catch (e) {
      debugPrint('toggleFavorite exception => $e');
    }
  }

  bool isItemFavorited(Items item) {
    if (Get.isRegistered<SaveBookingListController>()) {
      final wishlist = Get.find<SaveBookingListController>();
      final isFavInWishlist = wishlist.wishlistItemsApi
          .any((e) => e.listingId.toString() == item.listingId.toString());
      if (isFavInWishlist) return true;
    }
    return item.favCount == 1;
  }

  void openPropertyDetail(Items item) {
    if (item.listingId != null && item.listingId!.isNotEmpty) {
      TenantAccessGuard.openPropertyFromItemNew(item.listingId!);
    }
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
