import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/common/screen/notification_screen.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/dashboard/screen/tenant_see_all_screen.dart';
import 'package:stay_prime/tenant_flow/search/screen/tenant_map_stays_screen.dart';
import 'package:stay_prime/tenant_flow/search/screen/tenant_search_destination_screen.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../landlord_flow/add_listing/model/listing_type_model.dart';
import '../../../landlord_flow/add_listing/model/property_type_model.dart';
import '../../saved_booking/controller/save_booking_list_controller.dart';
import '../model/nearby_listing_model.dart';
import '../model/recommendations_listing_model.dart';
import '../model/tenant_listing_model.dart';

class TenantPropertyItem {
  TenantPropertyItem({
    required this.id,
    required this.imageAsset,
    required this.price,
    required this.city,
    required this.address,
    required this.rating,
    required this.reviewCount,
    this.tag,
    this.furnished = 'Furnished',
    this.bhk = '1 BHK',
    this.baths = '1 Bath',
    bool isFavorite = false,
  }) : isFavorite = isFavorite.obs;

  final String id;
  final String imageAsset;
  final String price;
  final String city;
  final String address;
  final String rating;
  final int reviewCount;
  final String? tag;
  final String furnished;
  final String bhk;
  final String baths;
  final RxBool isFavorite;
}

class TenantCategoryItem {
  TenantCategoryItem({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.iconColor,
    required this.backgroundColor,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final Color iconColor;
  final Color backgroundColor;
}

class TenantDealItem {
  TenantDealItem({
    required this.id,
    required this.imageAsset,
    required this.title,
    required this.discount,
    required this.applyOn,
    required this.condition,
    required this.validity,
    required this.rating,
    required this.reviewCount,
  });

  final String id;
  final String imageAsset;
  final String title;
  final String discount;
  final String applyOn;
  final String condition;
  final String validity;
  final String rating;
  final int reviewCount;
}

class TenantHomeController extends GetxController with WidgetsBindingObserver  {
  final searchController = TextEditingController();
  final RxString searchKeyword = ''.obs;

  final RxString selectedLocation = ''.obs;
  final RxString selectedCityLocation = ''.obs;
// final RxString selectedLocation = 'Tower B, Unit 1204, Palm Heights'.obs;
//   final RxString selectedCityLocation = 'Mumbai, Maharashtra'.obs;

  final RxList<TenantPropertyItem> trendingStays = <TenantPropertyItem>[].obs;
  final RxList<TenantCategoryItem> categories = <TenantCategoryItem>[].obs;
  final RxList<TenantPropertyItem> featuredProperties = <TenantPropertyItem>[].obs;
  final RxList<TenantDealItem> dealsNearYou = <TenantDealItem>[].obs;
  final RxList<TenantPropertyItem> recommended = <TenantPropertyItem>[].obs;


  // final RxList<TenantListingDataModel> trendingStaysNew = <TenantListingDataModel>[].obs;
  final RxList<Items> trendingStaysNew = <Items>[].obs;
  final RxList<Items> featuredPropertiesNew = <Items>[].obs;
  var recommendedListings = <RecommendationListingDataModel>[].obs;

  // RENT / BUY mode state
  final RxString activeMode = 'rent'.obs; // 'rent' | 'buy'
  final RxBool isBuyLoading = false.obs;
  final RxList<Items> saleFeaturedListings = <Items>[].obs;
  final RxList<Items> saleRecentListings = <Items>[].obs;
  final RxList<Items> saleRecentViewedListings = <Items>[].obs;
  final RxList<RecommendationListingDataModel> saleRecommendedListings =
      <RecommendationListingDataModel>[].obs;

  bool get isBuyMode => activeMode.value == 'buy';

  Future<void> switchMode(String mode) async {
    if (activeMode.value == mode) return;
    activeMode.value = mode;
    if (mode == 'buy') {
      await fetchBuyHomeData();
    } else if (trendingStaysNew.isEmpty && featuredPropertiesNew.isEmpty) {
      await fetchListings();
    }
  }



  bool isListingFavorited(String listingId) {
    if (!Get.isRegistered<SaveBookingListController>()) return false;
    final wishlistController = Get.find<SaveBookingListController>();
    return wishlistController.wishlistItemsApi
        .any((e) => e.listingId.toString() == listingId);
  }


  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    getCurrentLocation();
    fetchListings();
    fetchListingTypes();
    tenantPropertyType();
    _loadMockData();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      getCurrentLocation();
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        Get.defaultDialog(
          title: "Location Required",
          middleText: "Please turn on your device location.",
          textConfirm: "Turn On",
          textCancel: "Later",
          onConfirm: () async {
            Get.back();
            await Geolocator.openLocationSettings();
          },
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        Get.defaultDialog(
          title: "Permission Required",
          middleText:
          "Location permission is permanently denied. Please enable it from settings.",
          textConfirm: "Open Settings",
          textCancel: "Cancel",
          onConfirm: () async {
            Get.back();
            await Geolocator.openAppSettings();
          },
        );
        return;
      }

      if (permission == LocationPermission.denied) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks =
      await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );


      Placemark place = placemarks.first;

      currentCity.value = place.locality ?? '';
      currentState.value = place.administrativeArea ?? '';

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        // First Line
        selectedLocation.value =
        '${place.subLocality ?? place.locality ?? ''}';

        // Second Line
        selectedCityLocation.value =
        '${place.locality ?? ''}, ${place.administrativeArea ?? ''}, ${place.country ?? ''}';

        tenantListingNear();
        getRecommendationListing();
        debugPrint('selectedLocation: ${selectedLocation.value}');
        debugPrint('selectedCityLocation: ${selectedCityLocation.value}');
      }
    } catch (e) {
      debugPrint('Location Error: $e');
    }
  }

  void _loadMockData() {
    final baseProperty = TenantPropertyItem(
      id: '1',
      imageAsset: ProjectImages.propertyImg,
      price: 'XAF 85/Month',
      city: 'San Francisco, CA',
      address: '75 Howard St, San Francisco',
      rating: '4.9',
      reviewCount: 24,
      tag: 'Top Listing',
      furnished: 'Furnished',
      bhk: '1 BHK',
      baths: '1 Bath',
      isFavorite: false,
    );

    trendingStays.assignAll([
      baseProperty,
      TenantPropertyItem(
        id: '2',
        imageAsset: ProjectImages.propertyImg,
        price: 'XAF 92/Month',
        city: 'San Francisco, CA',
        address: '120 Market St, San Francisco',
        rating: '4.8',
        reviewCount: 18,
        tag: 'Top Listing',
        isFavorite: true,
      ),
      TenantPropertyItem(
        id: '3',
        imageAsset: ProjectImages.propertyImg,
        price: 'XAF 78/Month',
        city: 'Oakland, CA',
        address: '45 Lake Merritt Blvd',
        rating: '4.7',
        reviewCount: 12,
        isFavorite: false,
      ),
    ]);

    categories.assignAll([
      TenantCategoryItem(
        title: 'Rooms',
        subtitle: 'Find rooms for rent',
        iconAsset: ProjectImages.room,
        backgroundColor: const Color(0xffEDF5F2),
        iconColor: Color(0xff156242)
      ),
      TenantCategoryItem(
        title: 'Apartments',
        subtitle: '1BHK, 2BHK & More',
        iconAsset: ProjectImages.apartment,
        backgroundColor: const Color(0xffEDF6FC),
        iconColor: AppColor.primaryColor
      ),
      TenantCategoryItem(
        title: 'Shorts Stays',
        subtitle: 'Daily stays & guests houses',
        iconAsset: ProjectImages.shortDay,
        backgroundColor: const Color(0xffF4F1F9),
        iconColor: Color(0xff372483)
      ),
      TenantCategoryItem(
        title: 'PG & Beds',
        subtitle: 'Boys, Girls & Co-living',
        iconAsset: ProjectImages.pgBeds,
        backgroundColor: const Color(0xffFDF5EF),
        iconColor: Color(0xff773B02)
      ),
    ]);

    featuredProperties.assignAll([
      TenantPropertyItem(
        id: 'f1',
        imageAsset: ProjectImages.listingDetail,
        price: 'XAF 85/Month',
        city: 'San Francisco, CA',
        address: '75 Howard St, San Francisco',
        rating: '4.9',
        reviewCount: 24,
        bhk: '1 BHK',
        baths: '1 Bath',
        furnished: 'Furnished',
      ),
      TenantPropertyItem(
        id: 'f2',
        imageAsset: ProjectImages.listing_img1,
        price: 'XAF 95/Month',
        city: 'San Jose, CA',
        address: '22 Park Ave, San Jose',
        rating: '4.8',
        reviewCount: 16,
        bhk: '1 BHK',
        baths: '1 Bath',
        furnished: 'Furnished',
      ),
    ]);

    dealsNearYou.assignAll([
      TenantDealItem(
        id: 'd1',
        imageAsset: ProjectImages.dealsNear,
        title: 'Fairmont San Francisco',
        discount: '20%',
        applyOn: 'Family Room',
        condition: 'No min condition',
        validity: 'Till 24 June',
        rating: '4.9',
        reviewCount: 24,
      ),
    ]);

    recommended.assignAll([
      TenantPropertyItem(
        id: 'r1',
        imageAsset: ProjectImages.propertyImg,
        price: 'XAF 85/Month',
        city: 'San Francisco, CA',
        address: '75 Howard St, San Francisco',
        rating: '4.9',
        reviewCount: 24,
        tag: 'Top Listing',
      ),
      TenantPropertyItem(
        id: 'r2',
        imageAsset: ProjectImages.propertyImg,
        price: 'XAF 88/Month',
        city: 'Berkeley, CA',
        address: '10 University Ave',
        rating: '4.6',
        reviewCount: 9,
        isFavorite: true,
      ),
      TenantPropertyItem(
        id: 'r1',
        imageAsset: ProjectImages.propertyImg,
        price: 'XAF 85/Month',
        city: 'San Francisco, CA',
        address: '75 Howard St, San Francisco',
        rating: '4.9',
        reviewCount: 24,
        tag: 'Top Listing',
      ),
    ]);
  }

  void toggleFavorite(TenantPropertyItem item) {
    item.isFavorite.value = !item.isFavorite.value;
  }

  void onSeeAll(String section) {
    Get.to(() => TenantSeeAllScreen(
          initialSection: section,
          purpose: isBuyMode ? 'sale' : 'rent',
        ));
  }

  void openSearch() {
    Get.to(
      () => TenantSearchDestinationScreen(),
      arguments: {'purpose': isBuyMode ? 'sale' : 'rent'},
    );
  }

  void openBuyMapView() {
    Get.to(
      () => TenantMapStaysScreen(),
      arguments: {
        'purpose': 'sale',
        'destination': '',
        'search': '',
        'city': '',
        'state': '',
      },
    );
  }

  void onFilter() {
    openSearch();
  }

  void onNotifications() {
    Get.to(()=> NotificationScreen());
  }

  void onCategoryTap(TenantCategoryItem category) {
    // Get.snackbar(category.title, category.subtitle, snackPosition: SnackPosition.BOTTOM);
  }

  void onCategoryTapNew(int categoryId) {
  debugPrint('categoryId===$categoryId');

  Get.find<TenantHomeController>().applyFiltersAndFetch(
      propertyTypeId: categoryId,
  );

  }


  void onPropertyTap(TenantPropertyItem item) {
    TenantAccessGuard.openPropertyFromItem(item);
  }
  void onPropertyTapNew(String listingId) {
    TenantAccessGuard.openPropertyFromItemNew(listingId);
  }

  @override
  void onClose() {
    searchController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }


  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  int _currentPage = 1;
  var currentCity = ''.obs;
  var currentState = ''.obs;
  final Rx<NearbyListingDataModel?> nearbyListing = Rx<NearbyListingDataModel?>(null);
  final RxList<ListingTypeDataModel> listingTypes = <ListingTypeDataModel>[].obs;
  final RxBool isCategoriesLoading = false.obs;
  static final RxList<PropertyTypeDataModel> propertyTypesNew =
      <PropertyTypeDataModel>[].obs;
  final RxnInt selectedPropertyTypeId = RxnInt();

  Future<void> fetchListings({bool loadMore = false}) async {
    debugPrint('fetchListings called');
    if (loadMore) {
      if (isLoadingMore.value || !hasNextPage.value) return;
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      // if (token == null || token.isEmpty) return;

      // final filter = _statusToFilter(selectedStatus.value);
      // final sort = selectedSort.value.toLowerCase();
      final page = loadMore ? _currentPage : 1;

      // String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}'
      //     '?sort=$sort&page=$page&limit=10';
      // if (filter.isNotEmpty) url += '&filter=$filter';

      String url =AppConstant.baseUrl + AppConstant.tenantListings;
      debugPrint('fetchListings URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        //   "Authorization": "Bearer $token",
        },
      );

      debugPrint('fetchListings status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = TenantListingModel.fromJson(jsonDecode(response.body));
        final newItems = model.data?.items ?? [];
        final pagination = model.data?.pagination;

        // Filter based on flags
        final trending = newItems.where((e) => e.isTrending == true).toList();
        final featured = newItems.where((e) => e.isFeatured == true).toList();
        debugPrint('trending: ${trending.length}');
        debugPrint('featured: ${featured.length}');
        if (loadMore) {
          trendingStaysNew.addAll(trending);
          featuredPropertiesNew.addAll(featured);
        } else {
          trendingStaysNew.assignAll(trending);
          featuredPropertiesNew.assignAll(featured);
          _currentPage = 1;
        }

        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) _currentPage++;

        debugPrint('Trending: ${trendingStaysNew.length} | Featured: ${featuredPropertiesNew.length}');
      } else {
        debugPrint('Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error fetchListings: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> getRecommendationListing() async {
    debugPrint('getRecommendationListing');


    try {

      final uri = Uri.parse(
        AppConstant.baseUrl + AppConstant.getRecommendationListing,
      ).replace(queryParameters: {
        'city': currentCity.value,
        'state': currentState.value,
      });

      debugPrint('getRecommendationListing URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      debugPrint('recommendedListings status: ${response.statusCode}');

      if (response.statusCode == 200) {

        final model = RecommendationListingModel.fromJson(jsonDecode(response.body));
        recommendedListings.value = model.data ?? [];
        debugPrint('recommendedListings: ${jsonDecode(response.body)['message']}');
        debugPrint('recommendedListings: ${recommendedListings.value.length}');
      } else {
        debugPrint('recommendedListings Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error recommendedListings: $e');
    }
  }

  Future<void> addFavoritesListing(String listingId,String whichCall) async {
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

        if(whichCall == 'feature'){
          final index = featuredPropertiesNew.indexWhere(
                (e) => e.listingId.toString() == listingId,
          );


          print('Found index = $index');

          if (index != -1) {
            featuredPropertiesNew[index].favCount = isFavorited ? 1 : 0;

            print(
              'Updated favCount = ${featuredPropertiesNew[index].favCount}',
            );

            featuredPropertiesNew.refresh();
            update();
          }
        }else if(whichCall=='recommended'){
          final index = recommendedListings.indexWhere(
                (e) => e.listingId.toString() == listingId,
          );

          print('Found index = $index');

          if (index != -1) {
            recommendedListings[index].favCount = isFavorited ? 1 : 0;


            print(
              'Updated favCount = ${recommendedListings[index].favCount}',
            );

            recommendedListings.refresh();
            update();
          }
        } else{
          final index = trendingStaysNew.indexWhere(
                (e) => e.listingId.toString() == listingId,
          );

          print('Found index = $index');

          if (index != -1) {
            trendingStaysNew[index].favCount = isFavorited ? 1 : 0;


            print(
              'Updated favCount = ${trendingStaysNew[index].favCount}',
            );

            trendingStaysNew.refresh();
            update();
          }
        }

        if (Get.isRegistered<SaveBookingListController>()) {
          final wishlistController = Get.find<SaveBookingListController>();

          wishlistController.getWishListApi();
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


  // Add these lists if not already present
  // final RxList<Items> trendingStaysNew = <Items>[].obs;
  // final RxList<Items> featuredPropertiesNew = <Items>[].obs;
  // final RxBool isLoading = false.obs;

  void onSearchChanged(String value) {
    searchKeyword.value = value;
  }

  void submitDashboardSearch([String? rawValue]) {
    final query = (rawValue ?? searchController.text).trim();
    searchKeyword.value = query;
    _runDashboardSearch(query);
  }

  void clearDashboardSearch() {
    searchController.clear();
    searchKeyword.value = '';
    _runDashboardSearch('');
  }

  Future<void> _runDashboardSearch(String query) async {
    if (query.isEmpty) {
      if (isBuyMode) {
        await fetchBuyHomeData();
      } else {
        await fetchHomeData();
      }
      return;
    }

    if (isBuyMode) {
      await applySaleFiltersAndFetch(search: query);
    } else {
      await fetchHomeListings(search: query);
    }
  }

  /// Called from TenantFilterController after Apply
  Future<void> applyFiltersAndFetch({
    String? search,
    String? furnishingStatus,
    String? roomDetails,
    int? bathrooms,
    String? duration,
    String? stayType,
    String? availableFrom,
    int? listingTypeId,
    int? propertyTypeId,
    double? minPrice,
    double? maxPrice,
    List<int>? amenityIds,
    double? locationLate,
    double? locationLong,
    String? address,
  }) async {
    await fetchHomeListings(
      search: search,
      furnishingStatus: furnishingStatus,
      roomDetails: roomDetails,
      bathrooms: bathrooms,
      duration: duration,
      stayType: stayType,
      availableFrom: availableFrom,
      listingTypeId: listingTypeId,
      propertyTypeId: propertyTypeId,
      minPrice: minPrice,
      maxPrice: maxPrice,
      locationLate: locationLate,
        locationLong:locationLong,
      address: address
    );
  }

  /// Default home screen fetch (called on init)
  Future<void> fetchHomeData() async {
    await fetchHomeListings(
      isFeatured: true,
      isTrending: true,
    );
  }

  Future<void> fetchHomeListings({
    String? search,
    String? furnishingStatus,
    String? roomDetails,
    int? bathrooms,
    String? duration,
    String? stayType,
    String? availableFrom,
    int? listingTypeId,
    int? propertyTypeId,
    bool? isFeatured,
    bool? isTrending,
    double? minPrice,
    double? maxPrice,
    double? locationLate,
    double? locationLong,
    String? address,
  }) async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final queryParams = <String, String>{};
      final effectiveSearch = (search != null && search.trim().isNotEmpty)
          ? search.trim()
          : (address != null && address.trim().isNotEmpty
              ? address.trim()
              : '');
      if (effectiveSearch.isNotEmpty)
        queryParams['search'] = effectiveSearch;
      if (furnishingStatus != null && furnishingStatus.isNotEmpty)
        queryParams['furnishingStatus'] = furnishingStatus;
      if (roomDetails != null && roomDetails.isNotEmpty)
        queryParams['roomDetails'] = roomDetails;
      if (bathrooms != null)
        queryParams['bathrooms'] = bathrooms.toString();
      if (duration != null && duration.isNotEmpty)
        queryParams['duration'] = duration;
      if (stayType != null && stayType.isNotEmpty)
        queryParams['stayType'] = stayType;
      if (availableFrom != null && availableFrom.isNotEmpty)
        queryParams['availableFrom'] = availableFrom;
      if (listingTypeId != null)
        queryParams['listingTypeId'] = listingTypeId.toString();
      if (propertyTypeId != null)
        queryParams['propertyTypeId'] = propertyTypeId.toString();
      if (isFeatured != null)
        queryParams['isFeatured'] = isFeatured.toString();
      if (isTrending != null)
        queryParams['isTrending'] = isTrending.toString();
      if (minPrice != null)
        queryParams['minPrice'] = minPrice.toString();
      if (maxPrice != null)
        queryParams['maxPrice'] = maxPrice.toString();
      if (locationLate != null)
        queryParams['latitude1'] = locationLate.toString();
      if (locationLong != null)
        queryParams['longitude1'] = locationLong.toString();
      if (address != null && address.isNotEmpty)
        queryParams['address1'] = address.toString();

// Naya code - manually string build karo
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.tenantListings}?$queryString',
      );

      // final uri = Uri.parse(
      //   '${AppConstant.baseUrl}${AppConstant.tenantListings}',
      // ).replace(queryParameters: queryParams);

      debugPrint('roomDetails => $roomDetails');
      debugPrint('fetchHomeListings URL => $uri');

      final response = await http.get(uri, headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      });

      debugPrint('Status => ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = TenantListingModel.fromJson(jsonDecode(response.body));
        final allItems = model.data?.items ?? [];

        // If filters applied (no isFeatured/isTrending flags), show all in both lists
        if (isFeatured == null && isTrending == null) {
          trendingStaysNew.assignAll(allItems);
          featuredPropertiesNew.assignAll(allItems);
        } else {
          trendingStaysNew.assignAll(
            allItems.where((e) => e.isTrending == true).toList(),
          );
          featuredPropertiesNew.assignAll(
            allItems.where((e) => e.isFeatured == true).toList(),
          );
        }

        debugPrint('Trending => ${trendingStaysNew.length}');
        debugPrint('Featured => ${featuredPropertiesNew.length}');
      } else {
        debugPrint('Error => ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error fetchHomeListings => $e');
    } finally {
      isLoading.value = false;
    }
  }



  Future<void> tenantListingNear() async {
    debugPrint('tenantListingNear');
    try {
      // Pehle location permission lo
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location service disabled');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint('Location permission denied');
        return;
      }

      // Current position lo
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final lat = position.latitude;
      final lng = position.longitude;

      debugPrint('Current Location => lat: $lat, lng: $lng');

      final queryString = 'latitude=$lat&longitude=$lng';
      final url = '${AppConstant.baseUrl}${AppConstant.tenantListingNear}?$queryString';

      debugPrint('tenantListingNear URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      debugPrint('tenantListingNear status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = NearbyListingModel.fromJson(jsonDecode(response.body));
        nearbyListing.value = model.data;
        debugPrint('Nearby listing: ${nearbyListing.value?.title}');
      } else {
        debugPrint('Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error tenantListingNear: $e');
    }
  }


  Future<void> tenantPropertyType() async {
    try {
      // isLoading.value = true;
      String url = AppConstant.baseUrl + AppConstant.tenantPropertyType;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      // String? token = prefs.getString('token');
      //
      // if (token == null || token.isEmpty) {
      //   debugPrint('Token not found');
      //   // isLoading.value = false;
      //   return;
      // }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          // "Authorization": "Bearer $token",
        },
      );

      debugPrint("tenantPropertyType URL: $url");
      debugPrint("tenantPropertyType Response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final model =
        PropertyTypeModel.fromJson(jsonDecode(response.body));

        propertyTypesNew.assignAll(model.data ?? []);
        debugPrint('propertyTypesNew: ${propertyTypesNew.length}');


      } else {
        final responseData = jsonDecode(response.body);
        debugPrint('tenantPropertyType Error : ${responseData['message']}');
      }
    } catch (e) {
      debugPrint("Error tenantPropertyType: $e");
    } finally {
    }
  }

  Future<void> fetchListingTypes() async {
    try {
      isCategoriesLoading.value = true;
      final String url = AppConstant.baseUrl + AppConstant.tenantListingTypes;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      debugPrint("tenantListingTypes URL: $url");
      debugPrint("tenantListingTypes Response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final model = ListingTypeModel.fromJson(jsonDecode(response.body));
        listingTypes.assignAll(model.data ?? []);
        debugPrint('listingTypes loaded: ${listingTypes.length}');
      } else {
        final responseData = jsonDecode(response.body);
        debugPrint('tenantListingTypes Error : ${responseData['message']}');
      }
    } catch (e) {
      debugPrint("Error tenantListingTypes: $e");
    } finally {
      isCategoriesLoading.value = false;
    }
  }

  void onCategoryClicked(ListingTypeDataModel cat) {
    Get.to(
      () => TenantSeeAllScreen(
        categoryName: cat.name ?? 'Category',
        listingTypeId: cat.id,
        purpose: isBuyMode ? 'sale' : 'rent',
      ),
      preventDuplicates: false,
    );
  }

  void onPropertyTypeClicked(PropertyTypeDataModel pt) {
    Get.to(
      () => TenantSeeAllScreen(
        categoryName: pt.name ?? 'Properties',
        propertyTypeId: pt.id,
        purpose: isBuyMode ? 'sale' : 'rent',
      ),
      preventDuplicates: false,
    );
  }

  Future<void> fetchBuyHomeData() async {
    try {
      isBuyLoading.value = true;
      await Future.wait([
        _fetchSaleFeatured(),
        _fetchSaleRecent(),
        _fetchSaleRecommended(),
        _fetchSaleRecentViews(),
      ]);
    } catch (e) {
      debugPrint('Error fetchBuyHomeData: $e');
    } finally {
      isBuyLoading.value = false;
    }
  }

  Future<void> _fetchSaleFeatured() async {
    try {
      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.tenantListings}?purpose=sale&isFeatured=true&limit=10',
      );
      final response = await http.get(uri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        final model = TenantListingModel.fromJson(jsonDecode(response.body));
        saleFeaturedListings.assignAll(model.data?.items ?? []);
      }
    } catch (e) {
      debugPrint('Error _fetchSaleFeatured: $e');
    }
  }

  Future<void> _fetchSaleRecent() async {
    try {
      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.tenantListings}?purpose=sale&sort=newest&limit=10',
      );
      final response = await http.get(uri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        final model = TenantListingModel.fromJson(jsonDecode(response.body));
        saleRecentListings.assignAll(model.data?.items ?? []);
      }
    } catch (e) {
      debugPrint('Error _fetchSaleRecent: $e');
    }
  }

  Future<void> _fetchSaleRecommended() async {
    try {
      final params = <String, String>{'purpose': 'sale'};
      if (currentCity.value.isNotEmpty) params['city'] = currentCity.value;
      if (currentState.value.isNotEmpty) params['state'] = currentState.value;
      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.getRecommendationListing}',
      ).replace(queryParameters: params);
      final response = await http.get(uri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        final model = RecommendationListingModel.fromJson(jsonDecode(response.body));
        saleRecommendedListings.assignAll(model.data ?? []);
      }
    } catch (e) {
      debugPrint('Error _fetchSaleRecommended: $e');
    }
  }

  Future<void> _fetchSaleRecentViews() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      if (token.isEmpty) {
        saleRecentViewedListings.clear();
        return;
      }
      final uri = Uri.parse('${AppConstant.baseUrl}${AppConstant.saleRecentViews}');
      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final list = decoded['data'];
        if (list is List) {
          saleRecentViewedListings.assignAll(
            list.whereType<Map<String, dynamic>>().map((e) => Items.fromJson(e)).toList(),
          );
        }
      }
    } catch (e) {
      debugPrint('Error _fetchSaleRecentViews: $e');
    }
  }

  Future<void> applySaleFiltersAndFetch({
    String? search,
    String? country,
    String? city,
    int? propertyTypeId,
    int? listingTypeId,
    double? minPrice,
    double? maxPrice,
    double? minArea,
    double? maxArea,
    String? bedrooms,
    int? bathrooms,
    String? landUseType,
    String? sort,
  }) async {
    try {
      isBuyLoading.value = true;
      final queryParams = <String, String>{
        'purpose': 'sale',
        'limit': '20',
      };
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (country != null && country.isNotEmpty) queryParams['country'] = country;
      if (city != null && city.isNotEmpty) queryParams['city'] = city;
      if (propertyTypeId != null) queryParams['propertyTypeId'] = propertyTypeId.toString();
      if (listingTypeId != null) queryParams['listingTypeId'] = listingTypeId.toString();
      if (minPrice != null) queryParams['minPrice'] = minPrice.toString();
      if (maxPrice != null) queryParams['maxPrice'] = maxPrice.toString();
      if (minArea != null) queryParams['minArea'] = minArea.toString();
      if (maxArea != null) queryParams['maxArea'] = maxArea.toString();
      if (bedrooms != null && bedrooms.isNotEmpty) queryParams['bedrooms'] = bedrooms;
      if (bathrooms != null) queryParams['bathrooms'] = bathrooms.toString();
      if (landUseType != null && landUseType.isNotEmpty) queryParams['landUseType'] = landUseType;
      if (sort != null && sort.isNotEmpty) queryParams['sort'] = sort;

      final uri = Uri.parse('${AppConstant.baseUrl}${AppConstant.tenantListings}')
          .replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        final model = TenantListingModel.fromJson(jsonDecode(response.body));
        final items = model.data?.items ?? [];
        saleFeaturedListings.assignAll(items);
        saleRecentListings.assignAll(items);
      }
    } catch (e) {
      debugPrint('Error applySaleFiltersAndFetch: $e');
    } finally {
      isBuyLoading.value = false;
    }
  }

}
