import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stay_prime/tenant_flow/filter/model/sale_filter_options_model.dart';
import '../../../landlord_flow/add_listing/model/amenities_model.dart';
import '../../../landlord_flow/add_listing/model/listing_type_model.dart';
import '../../../landlord_flow/add_listing/model/property_type_model.dart';
import '../../../utils/app_constant.dart';
import '../../dashboard/controller/tenant_home_controller.dart';
import '../../dashboard/model/tenant_listing_model.dart';
import '../../search/controller/tenant_map_controller.dart';

class TenantFilterController extends GetxController {

  final locationController = TextEditingController();

  RxBool isLoadingLocation = false.obs;

  final RxDouble minPrice = 200.0.obs;
  final RxDouble maxPrice = 3000.0.obs;
  final RxDouble locationLate = 0.0.obs;
  final RxDouble locationLong = 0.0.obs;

  static const double priceMin = 200;
  static const double priceMax = 3000;

  final RxString selectedPropertyType = 'Apartment'.obs;
  final RxString selectedBedroom = ''.obs;
  // final RxString selectedBedroom = '2 BHK'.obs;
  final RxString selectedBathroom = ''.obs;
  // final RxString selectedBathroom = '3'.obs;
  final RxString selectedFurnishing = ''.obs;
  // final RxString selectedFurnishing = 'Furnished'.obs;
  // final RxString selectedDuration = ''.obs;
  final RxString selectedDuration = ''.obs;
  final RxString selectedStayType = ''.obs;
  final RxString selectedPriceChip = ''.obs;

  final Rx<DateTime?> availableFrom = Rx<DateTime?>(null);
  final Rx<DateTime> calendarMonth = DateTime.now().obs;
  // final Rx<DateTime> calendarMonth = DateTime(2026, 5).obs;
  final RxBool showAvailabilityCalendar = false.obs;

  final RxSet<String> selectedAmenities = <String>{'Parking', 'TV'}.obs;
  final RxSet<String> selectedListingTypes = <String>{}.obs;

  final RxBool chatAvailable = false.obs;
  final RxBool phoneAvailable = false.obs;



  String _source = 'home'; // default
  final RxString purpose = 'rent'.obs;
  bool get isSaleMode => purpose.value == 'sale';

  // Sale filter controllers & states
  final minPriceTextController = TextEditingController();
  final maxPriceTextController = TextEditingController();
  final minAreaTextController = TextEditingController();
  final maxAreaTextController = TextEditingController();
  final RxString selectedCountry = ''.obs;
  final RxString selectedCity = ''.obs;
  final RxString selectedLandUseType = ''.obs;
  final RxString selectedSaleBedrooms = ''.obs;
  final RxString selectedSort = 'newest'.obs;
  final Rx<SaleFilterOptionsModel> saleFilterOptions =
      SaleFilterOptionsModel().obs;


  static const List<String> propertyTypes = [
    'Rooms',
    'Apartment',
    'House',
    'Short Stay',
    'PG / Shared',
  ];

  static const List<String> bedrooms = [
    'Studio',
    '1 BHK',
    '2 BHK',
    '3 BHK',
    '4 BHK',
  ];

  static const List<String> bathrooms = [
    '1',
    '2',
    '3',
    '4',
    '5',
  ];

  static const List<String> furnishing = [
    'Furnished',
    'Semi-Furnished',
    'Unfurnished',
  ];

  static const List<String> durations = [
    'Monthly',
    'Weekly',
    'Daily',
  ];

  static const List<String> priceChips = [
    'Under XAF 600',
    'XAF 600 - XAF 1,500',
    'XAF 1,500 - XAF 3,000',
    'XAF 2,500',
  ];

  static const List<String> amenities = [
    'WiFi',
    'Furnished',
    'Parking',
    'AC',
    'Kitchen',
    'Washing Machine',
    'TV',
    'Gym',
    'Elevator',
    'Pet Friendly',
  ];

  static const List<String> listingTypes = [
    'Top Listing',
    'Verified Properties',
    'New Listing',
  ];

  /// CURRENT LOCATION
  Future<void> getCurrentLocation() async {

    try {

      isLoadingLocation.value = true;

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        Get.snackbar(
          'Location Disabled',
          'Please enable location services',
        );
        return;
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        Get.snackbar(
          'Permission Denied',
          'Location permission denied',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Permission Denied',
          'Location permission permanently denied',
        );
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

      locationLate.value = position.latitude;
      locationLong.value = position.longitude;

      debugPrint('latitude==${locationLate.value}');
      debugPrint('longitude==${locationLong.value}');

      Placemark place = placemarks.first;

      String address =
          '${place.street}, ${place.locality}, ${place.administrativeArea}';


      locationController.text = address;

      debugPrint('address==${locationController.text}');
    } catch (e) {
      debugPrint('address error==$e');
      Get.snackbar(
        'Error',
        'Failed to get location',
      );

    } finally {

      isLoadingLocation.value = false;
    }
  }

  static const List<Map<String, String>> stayTypeOptions = [
    {'value': '', 'label': 'All'},
    {'value': 'short_stay', 'label': 'Short Stay'},
    {'value': 'long_stay', 'label': 'Long Stay'},
  ];

  void selectStayType(String value) {
    if (selectedStayType.value == value) {
      selectedStayType.value = '';
    } else {
      selectedStayType.value = value;
    }
  }

  void selectPriceChip(String chip) {
    selectedPriceChip.value =
    selectedPriceChip.value == chip ? '' : chip;
  }

  void toggleAmenity(String a) {
    if (selectedAmenities.contains(a)) {
      selectedAmenities.remove(a);
    } else {
      selectedAmenities.add(a);
    }
  }

  // void toggleListingType(String t) {
  //   if (selectedListingTypes.contains(t)) {
  //     selectedListingTypes.remove(t);
  //   } else {
  //     selectedListingTypes.add(t);
  //   }
  // }

  void toggleListingType(int id) {
    selectedListingTypeId.value = id;
  }

  void selectAvailableDate(DateTime date) {
    availableFrom.value = date;
    showAvailabilityCalendar.value = false;
  }

  // void applyFilters() => Get.back();
  void applyFilters() {
    if (isSaleMode) {
      final minP = double.tryParse(minPriceTextController.text.trim());
      final maxP = double.tryParse(maxPriceTextController.text.trim());
      final minA = double.tryParse(minAreaTextController.text.trim());
      final maxA = double.tryParse(maxAreaTextController.text.trim());
      final bath = selectedBathroom.value.isEmpty
          ? null
          : int.tryParse(selectedBathroom.value);
      final search = locationController.text.trim();

      if (_source == 'map' && Get.isRegistered<TenantMapController>()) {
        Get.find<TenantMapController>().applySaleFiltersAndFetch(
          search: search.isNotEmpty ? search : null,
          country: selectedCountry.value.isNotEmpty ? selectedCountry.value : null,
          city: selectedCity.value.isNotEmpty ? selectedCity.value : null,
          propertyTypeId: selectedPropertyTypeId.value,
          listingTypeId: selectedListingTypeId.value,
          minPrice: minP,
          maxPrice: maxP,
          minArea: minA,
          maxArea: maxA,
          bedrooms: selectedSaleBedrooms.value.isNotEmpty ? selectedSaleBedrooms.value : null,
          bathrooms: bath,
          landUseType: selectedLandUseType.value.isNotEmpty ? selectedLandUseType.value : null,
          sort: selectedSort.value,
        );
      } else if (Get.isRegistered<TenantHomeController>()) {
        Get.find<TenantHomeController>().applySaleFiltersAndFetch(
          search: search.isNotEmpty ? search : null,
          country: selectedCountry.value.isNotEmpty ? selectedCountry.value : null,
          city: selectedCity.value.isNotEmpty ? selectedCity.value : null,
          propertyTypeId: selectedPropertyTypeId.value,
          listingTypeId: selectedListingTypeId.value,
          minPrice: minP,
          maxPrice: maxP,
          minArea: minA,
          maxArea: maxA,
          bedrooms: selectedSaleBedrooms.value.isNotEmpty ? selectedSaleBedrooms.value : null,
          bathrooms: bath,
          landUseType: selectedLandUseType.value.isNotEmpty ? selectedLandUseType.value : null,
          sort: selectedSort.value,
        );
      }
      Get.back();
      return;
    }

    final params = _buildFilterParams();
    final locationText = locationController.text.trim();

    // Check karo kaunsa controller registered hai
    if (_source == 'map' && Get.isRegistered<TenantMapController>()) {
      Get.find<TenantMapController>().applyFiltersAndFetch(
        search: locationText.isNotEmpty ? locationText : null,
        furnishingStatus: params['furnishingStatus'],
        roomDetails: params['roomDetails'],
        bathrooms: params['bathrooms'] != null
            ? int.tryParse(params['bathrooms']!)
            : null,
        duration: params['duration'],
        stayType: params['stayType'],
        availableFrom: params['availableFrom'],
        listingTypeId: selectedListingTypeId.value,
        propertyTypeId: selectedPropertyTypeId.value,
        minPrice: minPrice.value,
        // maxPrice: maxPrice.value,
        amenityIds: selectedAmenitiesNew.toList(),
        address: locationText,
        locationLate: locationLate.value==0.0?null:locationLate.value,
        locationLong: locationLong.value==0.0?null:locationLong.value,
      );
    }else  if (Get.isRegistered<TenantHomeController>()) {
      Get.find<TenantHomeController>().applyFiltersAndFetch(
        search: locationText.isNotEmpty ? locationText : null,
        locationLate: locationLate.value,
        locationLong: locationLong.value,
        furnishingStatus: params['furnishingStatus'],
        roomDetails: params['roomDetails'],
        bathrooms: params['bathrooms'] != null
            ? int.tryParse(params['bathrooms']!)
            : null,
        duration: params['duration'],
        stayType: params['stayType'],
        availableFrom: params['availableFrom'],
        listingTypeId: selectedListingTypeId.value,
        propertyTypeId: selectedPropertyTypeId.value,
        minPrice: minPrice.value,
        // maxPrice: maxPrice.value,
        amenityIds: selectedAmenitiesNew.toList(),
          address: locationText
      );
    }



    Get.back();
  }

// Common params builder — ek jagah se sab manage ho
  Map<String, String?> _buildFilterParams() {
    return {
      'furnishingStatus': selectedFurnishing.value.isEmpty
          ? null
          : _mapFurnishing(selectedFurnishing.value),
      'roomDetails': selectedBedroom.value.isEmpty || selectedBedroom.value == 'Studio'
          ? null
          : selectedBedroom.value,
      'bathrooms': selectedBathroom.value.isEmpty
          ? null
          : selectedBathroom.value,
      'duration': selectedDuration.value.isEmpty
          ? null
          : _mapDuration(selectedDuration.value),
      'stayType': selectedStayType.value.isEmpty
          ? null
          : selectedStayType.value,
      'availableFrom': availableFrom.value != null
          ? '${availableFrom.value!.year}-'
          '${availableFrom.value!.month.toString().padLeft(2, '0')}-'
          '${availableFrom.value!.day.toString().padLeft(2, '0')}'
          : null,
    };
  }
  ///proper work
  // void applyFilters() {
  //   final homeController = Get.find<TenantHomeController>();
  //
  //   homeController.applyFiltersAndFetch(
  //     furnishingStatus: selectedFurnishing.value.isEmpty
  //         ? null
  //         : _mapFurnishing(selectedFurnishing.value),
  //     roomDetails: selectedBedroom.value.isEmpty
  //         ? null
  //         : (selectedBedroom.value == 'Studio' ? null : selectedBedroom.value),
  //     bathrooms: selectedBathroom.value.isEmpty
  //         ? null
  //         : int.tryParse(selectedBathroom.value),
  //     duration: selectedDuration.value.isEmpty
  //         ? null
  //         : _mapDuration(selectedDuration.value),
  //     availableFrom: availableFrom.value != null
  //         ? '${availableFrom.value!.year}-${availableFrom.value!.month.toString().padLeft(2, '0')}-${availableFrom.value!.day.toString().padLeft(2, '0')}'
  //         : null,
  //     listingTypeId: selectedListingTypeId.value,
  //     propertyTypeId: selectedPropertyTypeId.value,
  //     minPrice: minPrice.value,
  //     // maxPrice: maxPrice.value,
  //     amenityIds: selectedAmenitiesNew.toList(),
  //     locationLate: locationLate.value==0.0?null:locationLate.value,
  //     locationLong: locationLong.value==0.0?null: locationLong.value,
  //     address: locationController.text.toString()
  //   );
  //
  //   Get.back();
  // }
  /*void applyFilters() {

    final homeController = Get.find<TenantHomeController>();

    homeController.applyFiltersAndFetch(
      furnishingStatus: _mapFurnishing(selectedFurnishing.value),
      roomDetails: selectedBedroom.value == 'Studio' ? null : selectedBedroom.value,
      bathrooms: int.tryParse(selectedBathroom.value),
      duration: _mapDuration(selectedDuration.value),
      availableFrom: availableFrom.value != null
          ? '${availableFrom.value!.year}-${availableFrom.value!.month.toString().padLeft(2, '0')}-${availableFrom.value!.day.toString().padLeft(2, '0')}'
          : null,
      listingTypeId: selectedListingTypeId.value,
      propertyTypeId: selectedPropertyTypeId.value,
      minPrice: minPrice.value,
      maxPrice: maxPrice.value,
      amenityIds: selectedAmenitiesNew.toList(),
    );

    Get.back();
  }*/

  String? _mapFurnishing(String val) {
    switch (val) {
      case 'Furnished': return 'furnished';
      case 'Semi-Furnished': return 'semi_furnished';
      case 'Unfurnished': return 'unfurnished';
      // default: return 'furnished';
      default: return null;
    }
  }

  String? _mapDuration(String val) {
    switch (val) {
      case 'Monthly': return 'per_month';
      case 'Weekly': return 'per_week';
      case 'Daily': return 'per_day';
    default: return null;
      // default: return 'per_month';
    }
  }

  // void resetFilters() {
  //
  //   locationController.clear();
  //
  //   minPrice.value = priceMin;
  //   maxPrice.value = priceMax;
  //
  //   selectedPropertyType.value = 'Apartment';
  //   selectedBedroom.value = '2 BHK';
  //   selectedBathroom.value = '3';
  //   selectedFurnishing.value = 'Furnished';
  //   selectedDuration.value = 'Monthly';
  //
  //   selectedPriceChip.value = '';
  //
  //   availableFrom.value = null;
  //
  //   selectedAmenities.assignAll({'Parking', 'TV'});
  //
  //   selectedListingTypes.clear();
  //
  //   chatAvailable.value = false;
  //   phoneAvailable.value = false;
  // }


  void resetFilters() {
    locationController.clear();
    minPrice.value = priceMin;
    maxPrice.value = priceMax;
    selectedBedroom.value = '';
    selectedBathroom.value = '';
    selectedFurnishing.value = '';
    selectedDuration.value = '';
    selectedStayType.value = '';
    selectedPriceChip.value = '';
    availableFrom.value = null;
    selectedAmenitiesNew.clear();
    selectedListingTypes.clear();
    selectedListingTypeId.value = null;
    selectedPropertyTypeId.value = null;
    chatAvailable.value = false;
    phoneAvailable.value = false;

    // Sale resets
    minPriceTextController.clear();
    maxPriceTextController.clear();
    minAreaTextController.clear();
    maxAreaTextController.clear();
    selectedCountry.value = '';
    selectedCity.value = '';
    selectedLandUseType.value = '';
    selectedSaleBedrooms.value = '';
    selectedSort.value = 'newest';

    // Dono controllers reset karo agar registered hain
    if (_source == 'map' && Get.isRegistered<TenantMapController>()) {
      if (isSaleMode) {
        Get.find<TenantMapController>().fetchSearchListings();
      } else {
        Get.find<TenantMapController>().fetchMapListingFilter();
      }
    } else if (Get.isRegistered<TenantHomeController>()) {
      if (isSaleMode) {
        Get.find<TenantHomeController>().fetchBuyHomeData();
      } else {
        Get.find<TenantHomeController>().fetchHomeData();
      }
    }
  }


///proper work
/*  void resetFilters() {
    locationController.clear();
    minPrice.value = priceMin;
    maxPrice.value = priceMax;
    selectedBedroom.value = '';    // empty rakho
    selectedBathroom.value = '';   // empty rakho
    selectedFurnishing.value = ''; // empty rakho
    selectedDuration.value = '';   // empty rakho
    selectedPriceChip.value = '';
    availableFrom.value = null;
    selectedAmenitiesNew.clear();
    selectedListingTypes.clear();
    selectedListingTypeId.value = null;
    selectedPropertyTypeId.value = null;
    chatAvailable.value = false;
    phoneAvailable.value = false;

    final homeController = Get.find<TenantHomeController>();
    homeController.fetchHomeData();
  }*/
  /* void resetFilters() {
    locationController.clear();
    minPrice.value = priceMin;
    maxPrice.value = priceMax;
    selectedPropertyType.value = 'Apartment';
    selectedBedroom.value = '2 BHK';
    selectedBathroom.value = '3';
    selectedFurnishing.value = 'Furnished';
    selectedDuration.value = 'Monthly';
    selectedPriceChip.value = '';
    availableFrom.value = null;
    selectedAmenities.assignAll({'Parking', 'TV'});
    selectedListingTypes.clear();
    selectedListingTypeId.value = null;
    selectedPropertyTypeId.value = null;
    selectedAmenitiesNew.clear();
    chatAvailable.value = false;
    phoneAvailable.value = false;

    // Also reset home screen to default data
    final homeController = Get.find<TenantHomeController>();
    homeController.fetchListings();
  }*/

  @override
  void onClose() {
    locationController.dispose();
    minPriceTextController.dispose();
    maxPriceTextController.dispose();
    minAreaTextController.dispose();
    maxAreaTextController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    _source = args['source'] as String? ?? 'home';
    purpose.value = args['purpose']?.toString() ?? 'rent';
    tenantListingTypes();
    tenantPropertyType();
    tenantAmenities();
    if (isSaleMode) {
      fetchSaleFilterOptions();
    }
  }

  Future<void> fetchSaleFilterOptions() async {
    try {
      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.saleFilterOptions}',
      );
      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          saleFilterOptions.value = SaleFilterOptionsModel.fromJson(data);
        }
      }
    } catch (e) {
      debugPrint('Error fetchSaleFilterOptions: $e');
    }
  }


  static final RxList<ListingTypeDataModel> listingTypesNew =
      <ListingTypeDataModel>[].obs;
  static final RxList<AmenitiesDataModel> amentiesNew =
      <AmenitiesDataModel>[].obs;
  final RxnInt selectedListingTypeId = RxnInt();
  static final RxList<PropertyTypeDataModel> propertyTypesNew =
      <PropertyTypeDataModel>[].obs;
  final RxnInt selectedPropertyTypeId = RxnInt();




  final RxList<int> selectedAmenitiesNew = <int>[].obs;

  void toggleAmenityNew(int id) {
    if (selectedAmenitiesNew.contains(id)) {
      selectedAmenitiesNew.remove(id);
    } else {
      selectedAmenitiesNew.add(id);
    }
    selectedAmenitiesNew.refresh();
  }

  Future<void> tenantListingTypes() async {
    try {
      String url = AppConstant.baseUrl + AppConstant.tenantListingTypes;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      // String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          // "Authorization": "Bearer $token",
        },
      );
      debugPrint("url==$url");
      debugPrint("tenantListingTypes response.statusCode==${response.statusCode}");
      if (response.statusCode == 200) {
        final model =
        ListingTypeModel.fromJson(jsonDecode(response.body));

        listingTypesNew.assignAll(model.data ?? []);


        // if (listingTypesNew.isNotEmpty) {
        //   Future.delayed(Duration.zero, () {
        //     selectedListingTypeId.value = listingTypesNew.first.id;
        //   });
        // }
      }
    } catch (e) {
      debugPrint("Error tenantListingTypes: $e");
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

      debugPrint("landlordPropertyType URL: $url");
      debugPrint("landlordPropertyType Response: ${response.body}");

      if (response.statusCode == 200) {
        final model =
        PropertyTypeModel.fromJson(jsonDecode(response.body));

        propertyTypesNew.assignAll(model.data ?? []);



      } else {
        final responseData = jsonDecode(response.body);
        debugPrint('Error: ${responseData['message']}');
      }
    } catch (e) {
      debugPrint("Error landlordPropertyType: $e");
    } finally {
    }
  }

  Future<void> tenantAmenities() async {
    try {
      String url = AppConstant.baseUrl + AppConstant.tenantAmenities;

      SharedPreferences prefs = await SharedPreferences.getInstance();


      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      debugPrint("landlordAmenities Response: ${response.body}");

      if (response.statusCode == 200) {
        final model = AmenitiesModel.fromJson(jsonDecode(response.body));
        amentiesNew.value = model.data??[];
      }
    } catch (e) {
      debugPrint("Error landlordAmenities: $e");
    }
  }


  Future<void> fetchListings({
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
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final queryParams = <String, String>{};
      if (stayType != null && stayType.isNotEmpty) {
        queryParams['stayType'] = stayType;
      }

      if (furnishingStatus != null && furnishingStatus.isNotEmpty) {
        queryParams['furnishingStatus'] = furnishingStatus;
      }

      if (roomDetails != null && roomDetails.isNotEmpty) {
        queryParams['roomDetails'] = roomDetails;
      }

      if (bathrooms != null) {
        queryParams['bathrooms'] = bathrooms.toString();
      }

      if (duration != null && duration.isNotEmpty) {
        queryParams['duration'] = duration;
      }

      if (availableFrom != null && availableFrom.isNotEmpty) {
        queryParams['availableFrom'] = availableFrom;
      }

      if (listingTypeId != null) {
        queryParams['listingTypeId'] = listingTypeId.toString();
      }

      if (propertyTypeId != null) {
        queryParams['propertyTypeId'] = propertyTypeId.toString();
      }

      if (isFeatured != null) {
        queryParams['isFeatured'] = isFeatured.toString();
      }

      if (isTrending != null) {
        queryParams['isTrending'] = isTrending.toString();
      }

      if (minPrice != null) {
        queryParams['minPrice'] = minPrice.toString();
      }

      if (maxPrice != null) {
        queryParams['maxPrice'] = maxPrice.toString();
      }

      final uri = Uri.parse(
        '${AppConstant.baseUrl}${AppConstant.tenantListings}',
      ).replace(queryParameters: queryParams);

      debugPrint('fetchListings URL => $uri');

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          // "Authorization": "Bearer $token",
        },
      );

      debugPrint('Status => ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = TenantListingModel.fromJson(
          jsonDecode(response.body),
        );

        final newItems = model.data?.items ?? [];

        final trending =
        newItems.where((e) => e.isTrending == true).toList();

        final featured =
        newItems.where((e) => e.isFeatured == true).toList();

        debugPrint('Total Listings => ${newItems.length}');
      } else {
        debugPrint(
          'Error => ${jsonDecode(response.body)['message']}',
        );
      }
    } catch (e) {
      debugPrint('Error fetchListings => $e');
    }
  }



}

// class TenantFilterController extends GetxController {
//   final locationController = TextEditingController();
//
//   final RxDouble minPrice = 200.0.obs;
//   final RxDouble maxPrice = 3000.0.obs;
//   static const double priceMin = 200;
//   static const double priceMax = 3000;
//
//   final RxString selectedPropertyType = 'Apartment'.obs;
//   final RxString selectedBedroom = '2 BHK'.obs;
//   final RxString selectedBathroom = '3'.obs;
//   final RxString selectedFurnishing = 'Furnished'.obs;
//   final RxString selectedDuration = 'Monthly'.obs;
//   final RxString selectedPriceChip = ''.obs;
//
//   final Rx<DateTime?> availableFrom = Rx<DateTime?>(null);
//   final Rx<DateTime> calendarMonth = DateTime(2026, 5).obs;
//   final RxBool showAvailabilityCalendar = false.obs;
//
//   final RxSet<String> selectedAmenities = <String>{'Parking', 'TV'}.obs;
//   final RxSet<String> selectedListingTypes = <String>{}.obs;
//   final RxBool chatAvailable = false.obs;
//   final RxBool phoneAvailable = false.obs;
//
//   static const List<String> propertyTypes = [
//     'Rooms', 'Apartment', 'House', 'Short Stay', 'PG / Shared',
//   ];
//   static const List<String> bedrooms = [
//     'Studio', '1 BHK', '2 BHK', '3 BHK', '4+ BHK',
//   ];
//   static const List<String> bathrooms = ['1', '2', '3', '4+', '5+'];
//   static const List<String> furnishing = ['Furnished', 'Semi-Furnished', 'Unfurnished'];
//   static const List<String> durations = ['Monthly', 'Weekly', 'Daily'];
//   static const List<String> priceChips = [
//     'Under \$600', '\$600 - \$1,500', '\$1,500 - \$3,000', '\$2,500',
//   ];
//   static const List<String> amenities = [
//     'WiFi', 'Furnished', 'Parking', 'AC', 'Kitchen',
//     'Washing Machine', 'TV', 'Gym', 'Elevator', 'Pet Friendly',
//   ];
//   static const List<String> listingTypes = [
//     'Top Listing', 'Verified Properties', 'New Listing',
//   ];
//
//   void selectPriceChip(String chip) {
//     selectedPriceChip.value = selectedPriceChip.value == chip ? '' : chip;
//   }
//
//   void toggleAmenity(String a) {
//     if (selectedAmenities.contains(a)) {
//       selectedAmenities.remove(a);
//     } else {
//       selectedAmenities.add(a);
//     }
//   }
//
//   void toggleListingType(String t) {
//     if (selectedListingTypes.contains(t)) {
//       selectedListingTypes.remove(t);
//     } else {
//       selectedListingTypes.add(t);
//     }
//   }
//
//   void selectAvailableDate(DateTime date) {
//     availableFrom.value = date;
//     showAvailabilityCalendar.value = false;
//   }
//
//   void applyFilters() => Get.back();
//
//   void resetFilters() {
//     locationController.clear();
//     minPrice.value = priceMin;
//     maxPrice.value = priceMax;
//     selectedPropertyType.value = 'Apartment';
//     selectedBedroom.value = '2 BHK';
//     selectedBathroom.value = '3';
//     selectedFurnishing.value = 'Furnished';
//     selectedDuration.value = 'Monthly';
//     selectedPriceChip.value = '';
//     availableFrom.value = null;
//     selectedAmenities.assignAll({'Parking', 'TV'});
//     selectedListingTypes.clear();
//     chatAvailable.value = false;
//     phoneAvailable.value = false;
//   }
//
//   @override
//   void onClose() {
//     locationController.dispose();
//     super.onClose();
//   }
// }
