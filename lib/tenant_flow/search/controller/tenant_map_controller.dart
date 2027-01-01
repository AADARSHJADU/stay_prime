import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/dashboard/controller/tenant_home_controller.dart';
import 'package:stay_prime/tenant_flow/dashboard/screen/tenant_home_screen.dart';
import 'package:stay_prime/tenant_flow/filter/screen/tenant_filter_screen.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/utils/images.dart';

import 'package:stay_prime/utils/listing_utils.dart';
import '../../../utils/app_constant.dart';
import '../../dashboard/model/tenant_listing_model.dart';
import '../../saved_booking/controller/save_booking_list_controller.dart';

class MapPriceMarker {
  MapPriceMarker({
    required this.id,
    required this.position,
    required this.price,
    this.isSelected = false,
  });

  final String id;
  final LatLng position;
  final String price;
  final bool isSelected;
}

class TenantMapController extends GetxController {
  final searchController = TextEditingController();
  final RxString searchKeyword = ''.obs;
  Timer? _searchDebounce;

  final RxString destination = 'San Francisco'.obs;
  final RxString dateRange = ''.obs;
  final RxInt stayCount = 11.obs;
  final RxBool isLoading = false.obs;

  // final Rx<LatLng> mapCenter = const LatLng(37.7749, -122.4194).obs;
  final Rxn<LatLng> mapCenter = Rxn<LatLng>();
  final RxList<MapPriceMarker> priceMarkers = <MapPriceMarker>[].obs;
  // final RxList<TenantPropertyItem> availableStays = <TenantPropertyItem>[].obs;
  final RxList<Items> availableStays = <Items>[].obs;

  // @override
  // void onInit() {
  //   super.onInit();
  //   final args = Get.arguments as Map<String, dynamic>? ?? {};
  //   destination.value = args['destination'] as String? ?? 'San Francisco';
  //   dateRange.value = args['dateRange'] as String? ?? '';
  //   searchController.text = 'Stays';
  //   _loadMapData();
  //   fetchSearchListings();
  // }


  // Add these private fields
  String _searchKeyword = '';
  String _city = '';
  String _state = '';
  final RxString purpose = 'rent'.obs;
  final RxBool showMapView = true.obs;
  int? _propertyTypeId;
  int? _listingTypeId;

  bool get isSaleMode => purpose.value == 'sale';

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    purpose.value = args['purpose']?.toString() ?? 'rent';
    destination.value = args['destination'] as String? ?? '';
    dateRange.value = args['dateRange'] as String? ?? '';

    // Read pre-parsed values passed from TenantSearchController
    _searchKeyword = (args['search'] as String? ?? '').trim();
    searchKeyword.value = _searchKeyword;
    _city = args['city'] as String? ?? '';
    _state = args['state'] as String? ?? '';
    _propertyTypeId = args['propertyTypeId'] as int?;
    _listingTypeId = args['listingTypeId'] as int?;

    searchController.text = _searchKeyword;
    fetchSearchListings();
  }

  void onSearchChanged(String value) {
    searchKeyword.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _searchKeyword = value.trim();
      _city = '';
      _state = '';
      fetchSearchListings();
    });
  }

  void onSearchSubmitted([String? value]) {
    _searchDebounce?.cancel();
    final text = (value ?? searchController.text).trim();
    searchKeyword.value = text;
    _searchKeyword = text;
    _city = '';
    _state = '';
    fetchSearchListings();
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchKeyword.value = '';
    _searchKeyword = '';
    _city = '';
    _state = '';
    fetchSearchListings();
  }

  Future<void> fetchSearchListings() async {
    isLoading.value = true;
    try {
      final queryParams = <String, String>{
        'limit': '20',
        if (isSaleMode) 'purpose': 'sale',
      };

      if (_searchKeyword.isNotEmpty) queryParams['search'] = _searchKeyword;
      if (_city.isNotEmpty) queryParams['city'] = _city;
      if (_state.isNotEmpty) queryParams['state'] = _state;
      if (_propertyTypeId != null) {
        queryParams['propertyTypeId'] = _propertyTypeId.toString();
      }
      if (_listingTypeId != null) {
        queryParams['listingTypeId'] = _listingTypeId.toString();
      }
      final uri = Uri.parse(AppConstant.baseUrl + AppConstant.tenantListings)
          .replace(queryParameters: queryParams);

      debugPrint('Map fetchListings URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final model = TenantListingModel.fromJson(jsonDecode(response.body));
        final items = model.data?.items ?? [];

        availableStays.assignAll(items);
        stayCount.value = items.length;
        _rebuildMarkers(items);
      } else {
        debugPrint('Map search error: ${response.body}');
      }
    } catch (e) {
      debugPrint('Map fetchListings error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _rebuildMarkers(List<Items> items) {
    final markers = <MapPriceMarker>[];
    for (final item in items) {
      final lat = double.tryParse(item.latitude1 ?? '');
      final lng = double.tryParse(item.longitude1 ?? '');

      if (lat != null && lng != null) {
        final isSale = item.purpose == 'sale' || isSaleMode;
        final label = isSale
            ? '${item.currency ?? 'XAF'} ${ListingUtils.formatPriceNumber(item.salePrice)}'
            : 'XAF ${formatPrice(item.rentPrice) ?? '0'}';
        markers.add(MapPriceMarker(
          id: item.id.toString(),
          position: LatLng(lat, lng),
          price: label,
        ));
      }
    }
    priceMarkers.assignAll(markers);
    if (markers.isNotEmpty) {
      mapCenter.value = markers.first.position;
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

        final bool isFavorited =
            data['data']?['isFavorited'] ?? false;


        debugPrint('availableStays isFavorited: $isFavorited');

        final index = availableStays.indexWhere(
              (e) => e.listingId.toString() == listingId,
        );


        print('Found index = $index');

        if (index != -1) {
          availableStays[index].favCount = isFavorited ? 1 : 0;

          print(
            'Updated favCount = ${availableStays[index].favCount}',
          );

          availableStays.refresh();
          update();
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


  String getImageUrl(Items item) {
    if (item.images == null || item.images!.isEmpty) return '';
    final main = item.images!.firstWhere(
          (img) => img.isMain == true,
      orElse: () => item.images!.first,
    );
    return main.imageUrl ?? '';
  }

  void _loadMapData() {
    priceMarkers.assignAll([
      MapPriceMarker(id: 'm1', position: const LatLng(37.7780, -122.4200), price: 'XAF 100'),
      MapPriceMarker(id: 'm2', position: const LatLng(37.7720, -122.4150), price: 'XAF 120'),
      MapPriceMarker(id: 'm3', position: const LatLng(37.7760, -122.4250), price: 'XAF 85', isSelected: true),
      MapPriceMarker(id: 'm4', position: const LatLng(37.7700, -122.4300), price: 'XAF 95'),
      MapPriceMarker(id: 'm5', position: const LatLng(37.7810, -122.4100), price: 'XAF 110'),
    ]);

    // availableStays.assignAll([
    //   TenantPropertyItem(
    //     id: 's1',
    //     imageAsset: ProjectImages.propertyImg,
    //     price: '\$85/Month',
    //     city: 'San Francisco, CA',
    //     address: '75 Howard St, San Francisco',
    //     rating: '4.9',
    //     reviewCount: 24,
    //     tag: 'Highly Rated',
    //     bhk: '1 BHK',
    //   ),
    //   TenantPropertyItem(
    //     id: 's2',
    //     imageAsset: ProjectImages.propertyImg,
    //     price: '\$92/Month',
    //     city: 'San Francisco, CA',
    //     address: '120 Market St, San Francisco',
    //     rating: '4.8',
    //     reviewCount: 18,
    //     tag: 'Highly Rated',
    //     bhk: '2 BHK',
    //   ),
    //   TenantPropertyItem(
    //     id: 's3',
    //     imageAsset: ProjectImages.propertyImg,
    //     price: '\$78/Month',
    //     city: 'Oakland, CA',
    //     address: '45 Lake Merritt Blvd',
    //     rating: '4.7',
    //     reviewCount: 12,
    //     bhk: '1 BHK',
    //   ),
    //   TenantPropertyItem(
    //     id: 's4',
    //     imageAsset: ProjectImages.propertyImg,
    //     price: '\$100/Month',
    //     city: 'San Francisco, CA',
    //     address: '200 Pine St, San Francisco',
    //     rating: '4.9',
    //     reviewCount: 30,
    //     tag: 'Highly Rated',
    //   ),
    //   TenantPropertyItem(
    //     id: 's5',
    //     imageAsset: ProjectImages.propertyImg,
    //     price: '\$88/Month',
    //     city: 'Berkeley, CA',
    //     address: '10 University Ave',
    //     rating: '4.6',
    //     reviewCount: 9,
    //   ),
    // ]);
    stayCount.value = availableStays.length;
  }

  void toggleFavorite(TenantPropertyItem item) {
    item.isFavorite.value = !item.isFavorite.value;
  }

  void onFilter() {
    Get.to(
      () => TenantFilterScreen(),
      arguments: {'source': 'map', 'purpose': purpose.value},
    );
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
      isLoading.value = true;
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
        final allItems = model.data?.items ?? [];
        availableStays.assignAll(allItems);
        stayCount.value = allItems.length;
        _rebuildMarkers(allItems);
      }
    } catch (e) {
      debugPrint('Error applySaleFiltersAndFetch: $e');
    } finally {
      isLoading.value = false;
    }
  }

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
    await fetchMapListingFilter(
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
        // maxPrice: maxPrice,
        locationLate: locationLate,
        locationLong:locationLong,
        address: address
    );
  }

  Future<void> fetchMapListingFilter({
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
          : (_searchKeyword.isNotEmpty
              ? _searchKeyword
              : (address != null && address.trim().isNotEmpty
                  ? address.trim()
                  : ''));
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
      if (address != null && address.isNotEmpty )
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
        availableStays.assignAll(allItems);
        // If filters applied (no isFeatured/isTrending flags), show all in both lists
        // if (isFeatured == null && isTrending == null) {
        //   trendingStaysNew.assignAll(allItems);
        //   featuredPropertiesNew.assignAll(allItems);
        // } else {
        //   trendingStaysNew.assignAll(
        //     allItems.where((e) => e.isTrending == true).toList(),
        //   );
        //   featuredPropertiesNew.assignAll(
        //     allItems.where((e) => e.isFeatured == true).toList(),
        //   );
        // }

        debugPrint('availableStays => ${availableStays.length}');
      } else {
        debugPrint('Error => ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error availableStays => $e');
    } finally {
      isLoading.value = false;
    }
  }






  void openPropertyDetail(TenantPropertyItem item) {
    TenantAccessGuard.openPropertyFromItem(item);
  }
  void onPropertyTapNew(String listingId) {
    TenantAccessGuard.openPropertyFromItemNew(listingId);
  }
  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
