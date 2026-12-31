import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/dashboard/controller/tenant_home_controller.dart';
import 'package:stay_prime/tenant_flow/property/model/tenant_listing_detail_model.dart';
import 'package:stay_prime/tenant_flow/saved_booking/model/get_tenant_wishlist_model.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../utils/app_constant.dart';

class TenantWishlistItem {
  TenantWishlistItem({
    required this.id,
    required this.imageAsset,
    required this.price,
    required this.title,
    required this.address,
    required this.rating,
    required this.reviewCount,
    this.tag = 'Highly Rated',
    this.beds = '1 Bed',
    this.baths = '1 Bath',
    this.sqft = '250 Sqft',
    this.furnished = 'Furnished',
    this.bhk = '1 BHK',
    bool isFavorite = true,
  }) : isFavorite = isFavorite.obs;

  final String id;
  final String imageAsset;
  final String price;
  final String title;
  final String address;
  final String rating;
  final int reviewCount;
  final String tag;
  final String beds;
  final String baths;
  final String sqft;
  final String furnished;
  final String bhk;
  final RxBool isFavorite;
}

class SaveBookingListController extends GetxController {
  final RxList<TenantWishlistItem> wishlistItems = <TenantWishlistItem>[].obs;
  // final RxList<GetTenantWishListDataModel> wishlistItemsApi = <GetTenantWishListDataModel>[].obs;
  final RxList<GetTenantWishlist> wishlistItemsApi = <GetTenantWishlist>[].obs;
  final ScrollController scrollController = ScrollController();
  Worker? _loginWorker;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<TenantSessionService>()) {
      if (TenantSessionService.to.isLoggedIn.value) {
        getWishListApi();
      }
      _loginWorker = ever<bool>(TenantSessionService.to.isLoggedIn, (loggedIn) {
        if (loggedIn) {
          _currentPage = 1;
          hasNextPage.value = false;
          getWishListApi();
        } else {
          wishlistItemsApi.clear();
          hasNextPage.value = false;
          _currentPage = 1;
        }
      });
    }
    scrollController.addListener(() {
      if (scrollController.hasClients &&
          scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 200) {
        getWishListApi(loadMore: true);
      }
    });
    // _loadWishlist();
  }

  @override
  void onClose() {
    _loginWorker?.dispose();
    scrollController.dispose();
    super.onClose();
  }



  void onPropertyTapNew(String listingId) {
    TenantAccessGuard.openPropertyFromItemNew(listingId);
  }

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  int _currentPage = 1;



  Future<void> getWishListApi({bool loadMore = false}) async {
    debugPrint('getWishListApi');
    if (Get.isRegistered<TenantSessionService>() &&
        !TenantSessionService.to.isLoggedIn.value) {
      wishlistItemsApi.clear();
      hasNextPage.value = false;
      return;
    }

    // Agar already load ho rha hai to skip
    if (isLoading.value || isLoadingMore.value) return;

    if (loadMore) {
      if (!hasNextPage.value) return;
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      if (token == null || token.isEmpty) return;

      final page = loadMore ? _currentPage : 1;

      String url = '${AppConstant.baseUrl}${AppConstant.addFavoritesListing}'
          '?page=$page&limit=10';

      debugPrint('fetchListings URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
            "Authorization": "Bearer $token",
        },
      );

      debugPrint('fetchListings status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = GetTenantWishListModel.fromJson(jsonDecode(response.body));
        final newItems = model.data?.items ?? [];
        final pagination = model.data?.pagination;


        if (loadMore) {
          wishlistItemsApi.addAll(newItems);
        } else {
          wishlistItemsApi.assignAll(newItems);
          _currentPage = 1;
        }

        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) _currentPage++;

        debugPrint('wishlistItemsApi: ${wishlistItemsApi.length}');
      } else {
        debugPrint('Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error wishlistItemsApi: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> addFavoritesListing(String listingId) async {
    print('listingId===$listingId');
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        Get.snackbar(
          'Login Required',
          'Please login first',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      String url = AppConstant.baseUrl + AppConstant.addFavoritesListing;

      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode({
          "listingId": listingId,
        }),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('addFavoritesListing Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Get.snackbar(
        //   'Success',
        //   data['message'] ?? '',
        //   snackPosition: SnackPosition.BOTTOM,
        // );

        final bool isFavorited =
            data['data']?['isFavorited'] ?? false;

        final index = wishlistItemsApi.indexWhere(
              (e) => e.listingId.toString() == listingId,
        );


        print('Found index = $index');

        if (index != -1) {
          wishlistItemsApi[index].favCount = isFavorited ? 1 : 0;

          print(
            'Updated favCount = ${wishlistItemsApi[index].favCount}',
          );
          wishlistItemsApi.removeAt(index);
          wishlistItemsApi.refresh();
          update();
        }
        if (Get.isRegistered<TenantHomeController>()) {
          final tenantHomeController = Get.find<TenantHomeController>();

          tenantHomeController.getRecommendationListing();
          tenantHomeController.fetchListings();
        }


      } else {
        final data = jsonDecode(response.body);

        Get.snackbar(
          'Error',
          data['message'] ?? 'Something went wrong',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint('Error addFavoritesListing: $e');
      // final data = jsonDecode(response.body);
      // Get.snackbar(
      //   'Error',
      //   data['message'] ?? 'Something went wrong',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    }
  }

  void _loadWishlist() {
    wishlistItems.assignAll([
      TenantWishlistItem(
        id: '1',
        imageAsset: ProjectImages.wishListImg,
        price: 'XAF 85',
        title: '1 BHK Apartment in San Francisco',
        address: '75 Howard St, San Francisco',
        rating: '4.9',
        reviewCount: 24,
      ),
      TenantWishlistItem(
        id: '2',
        imageAsset: ProjectImages.wishListImg,
        price: 'XAF 85',
        title: '1 BHK Apartment in San Francisco',
        address: '75 Howard St, San Francisco',
        rating: '4.9',
        reviewCount: 24,
      ),
      TenantWishlistItem(
        id: '3',
        imageAsset: ProjectImages.wishListImg,
        price: 'XAF 85',
        title: '1 BHK Apartment in San Francisco',
        address: '75 Howard St, San Francisco',
        rating: '4.9',
        reviewCount: 24,
      ),
      TenantWishlistItem(
        id: '4',
        imageAsset: ProjectImages.propertyDetailsTenant,
        price: 'XAF 85',
        title: '1 BHK Apartment in San Francisco',
        address: '75 Howard St, San Francisco',
        rating: '4.9',
        reviewCount: 24,
      ),
    ]);
  }

  void toggleFavorite(TenantWishlistItem item) {
    item.isFavorite.value = !item.isFavorite.value;
    if (!item.isFavorite.value) {
      wishlistItems.remove(item);
    }
  }

  void openPropertyDetail(TenantWishlistItem item) {
    TenantAccessGuard.openPropertyDetail({
      'id': item.id,
      'title': item.title,
      'price': item.price,
      'address': item.address,
      'rating': item.rating,
      'reviewCount': item.reviewCount,
      'beds': item.beds,
      'baths': item.baths,
      'sqft': item.sqft,
      'furnished': item.furnished,
      'imageAsset': item.imageAsset,
      'isFavorite': item.isFavorite.value,
    });
  }
}
