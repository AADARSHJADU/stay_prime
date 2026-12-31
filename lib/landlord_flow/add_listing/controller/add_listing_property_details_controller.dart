import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_basic_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_photos_screen.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

import '../../../utils/app_constant.dart';
import '../model/amenities_model.dart';

enum PropertyLayoutOption { bhk2, bhk3, studio, rk1 }

enum FurnishingOption { furnished, semiFurnished, unfurnished }

class AmenityOption {
  AmenityOption({
    required this.id,
    required this.label,
    required this.iconPath,
    this.iconUrl,
    this.selected = false,
  });

  final String id;
  final String label;
  final String iconPath;
  final String? iconUrl;
  bool selected;
}

class AddListingPropertyDetailsController extends GetxController {
  final areaController = TextEditingController(text: '120');
  final rentController = TextEditingController(text: '85');
  final depositController = TextEditingController(text: '85');
  final salePriceController = TextEditingController();
  final titleSurveyController = TextEditingController();
  final videoUrlController = TextEditingController();
  final RxString currency = 'USD'.obs;
  final RxString landUseType = ''.obs;
  final RxString roadAccess = ''.obs;
  final RxList<String> selectedUtilities = <String>[].obs;
  final RxString selectedBedroom = '2 BHK'.obs;
  final RxString selectedBathroom = '3'.obs;
  final Rx<PropertyLayoutOption> layout = PropertyLayoutOption.bhk2.obs;
  final Rx<FurnishingOption> furnishing = FurnishingOption.furnished.obs;
  final RxString areaUnit = 'sq ft'.obs;
  final RxString rentPeriod = 'per_month'.obs;
  // final Rx<DateTime> availableFrom = DateTime(2024, 5, 25).obs;
  Rx<DateTime> availableFrom = DateTime.now().obs;

  final RxString purpose = 'rent'.obs;

  bool get isSale => purpose.value == 'sale';

  void _syncPurposeFromBasic() {
    if (Get.isRegistered<AddListingBasicController>()) {
      final basic = Get.find<AddListingBasicController>();
      purpose.value = basic.purpose.value;
      ever<String>(basic.purpose, (val) => purpose.value = val);
    }
  }

  void toggleUtility(String utility) {
    if (selectedUtilities.contains(utility)) {
      selectedUtilities.remove(utility);
    } else {
      selectedUtilities.add(utility);
    }
  }

  final RxList<AmenityOption> amenities = <AmenityOption>[
    AmenityOption(id: 'wifi', label: 'Wifi', iconPath: ProjectImages.wifiWithoutBg,selected: true ),
    AmenityOption(id: 'parking', label: 'Parking', iconPath: ProjectImages.parking, selected: true),
    AmenityOption(id: 'ac', label: 'AC', iconPath:ProjectImages.acIconWithoutBg,selected: true ),
    AmenityOption(id: 'tv', label: 'Tv', iconPath: ProjectImages.tvWithoutBg,selected: true ),
    AmenityOption(id: 'geyser', label: 'Geyser', iconPath: ProjectImages.geyserWithoutBg,selected: true ),
    AmenityOption(id: 'washing', label: 'Washing', iconPath: ProjectImages.washingWithoutBg,selected: true ),
    AmenityOption(id: 'fridge', label: 'Refrigerator', iconPath: ProjectImages.refrigerator),
    AmenityOption(id: 'security', label: 'Security', iconPath: ProjectImages.security),
    AmenityOption(id: 'power', label: 'Power Backup', iconPath: ProjectImages.powerBackup),
    AmenityOption(id: 'pool', label: 'Swimming Pool', iconPath: ProjectImages.pool),
  ].obs;

  static const List<String> bedrooms = [
    'Studio',
    '1 BHK',
    '2 BHK',
    '3 BHK',
    '4+ BHK',
  ];

  static const List<String> saleBedrooms = [
    'None',
    'Studio',
    '1 BHK',
    '2 BHK',
    '3 BHK',
    '4+ BHK',
  ];

  static const List<String> bathrooms = [
    '1',
    '2',
    '3',
    '4',
    '5',
  ];

  static const List<String> saleBathrooms = [
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
  ];

  static const List<String> areaUnits = ['sq ft', 'sq m', 'acres', 'hectares'];
  static const List<String> rentPeriods = ['per_month', 'per_week', 'per_day'];
  static const List<String> currencies = ['USD', 'XAF', 'EUR', 'GBP', 'INR'];
  static const List<String> landUseTypes = [
    '',
    'residential',
    'commercial',
    'agricultural',
    'industrial',
    'mixed_use',
  ];
  static const List<String> roadAccessOptions = [
    '',
    'paved',
    'unpaved',
    'highway',
    'private',
    'none',
  ];
  static const List<String> utilityOptions = [
    'Water',
    'Electricity',
    'Sewage',
    'Gas',
    'Internet',
  ];

  final RxList<AmenitiesDataModel> amenitiesList =
      <AmenitiesDataModel>[].obs;



  String layoutLabel(PropertyLayoutOption o) {
    switch (o) {
      case PropertyLayoutOption.bhk2:
        return '2 BHK';
      case PropertyLayoutOption.bhk3:
        return '3 BHK';
      case PropertyLayoutOption.studio:
        return 'Studio';
      case PropertyLayoutOption.rk1:
        return '1 RK';
    }
  }

  String layoutSubtitle(PropertyLayoutOption o) {
    switch (o) {
      case PropertyLayoutOption.bhk2:
        return '2 Bed, 1 Hall, Kitchen';
      case PropertyLayoutOption.bhk3:
        return '3 Bed, 1 Hall, Kitchen';
      case PropertyLayoutOption.studio:
        return 'Studio + Kitchen';
      case PropertyLayoutOption.rk1:
        return '1 Room, Kitchen';
    }
  }

  void selectLayout(PropertyLayoutOption value) => layout.value = value;
  void selectFurnishing(FurnishingOption value) => furnishing.value = value;

  void toggleAmenity(String id) {
    final index = amenities.indexWhere((a) => a.id == id);
    if (index < 0) return;
    amenities[index].selected = !amenities[index].selected;
    amenities.refresh();
  }

  // Future<void> pickAvailableDate(BuildContext context) async {
  //   final picked = await showDatePicker(
  //     context: context,
  //     initialDate: availableFrom.value,
  //     firstDate: DateTime.now(),
  //     lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
  //   );
  //   if (picked != null) availableFrom.value = picked;
  // }
  Future<void> pickAvailableDate(BuildContext context) async {

    final now = DateTime.now();

    final initial = availableFrom.value.isBefore(now)
        ? now
        : availableFrom.value;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 3)),
    );

    if (picked != null) {
      availableFrom.value = picked;
    }
  }
  String get formattedAvailableDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final d = availableFrom.value;
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  void onNext() {
    if (isSale) {
      final price = double.tryParse(salePriceController.text.trim()) ?? 0;
      if (price <= 0) {
        Get.snackbar(
          'Sale Price',
          'Please enter a valid sale price',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      final area = double.tryParse(areaController.text.trim()) ?? 0;
      if (area <= 0) {
        Get.snackbar(
          'Property Area',
          'Please enter a valid property area',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }
    // Pass edit mode data to next screen
    Get.to(
      () => AddListingPhotosScreen(),
      arguments: Get.arguments, // Forward the edit arguments
    );
  }

  @override
  void onClose() {
    // Route transition animations may still read TextEditingControllers briefly during pop/offAll.
    super.onClose();
  }
  
  @override
  void onInit() {
    super.onInit();
    _syncPurposeFromBasic();
    landlordAmenities();
    _checkEditMode();
  }

  void _checkEditMode() {
    final args = Get.arguments;
    if (args != null && args['isEdit'] == true) {
      final listingData = args['listingData'];
      
      if (listingData != null) {
        final listingPurpose = listingData['purpose']?.toString().toLowerCase();
        if (listingPurpose == 'sale' || listingPurpose == 'rent') {
          purpose.value = listingPurpose!;
        }

        // Pre-populate property detail fields
        areaController.text = listingData['propertyArea']?.toString() ?? '';
        rentController.text = listingData['rentPrice']?.toString() ?? '';
        depositController.text = listingData['securityDeposit']?.toString() ?? '';
        salePriceController.text = listingData['salePrice']?.toString() ?? '';
        titleSurveyController.text = listingData['titleSurveyInfo']?.toString() ?? '';
        videoUrlController.text = listingData['videoUrl']?.toString() ?? '';

        final rawCurrency = listingData['currency']?.toString().toUpperCase();
        if (rawCurrency != null && currencies.contains(rawCurrency)) {
          currency.value = rawCurrency;
        }
        final rawLandUse = listingData['landUseType']?.toString().toLowerCase() ?? '';
        if (landUseTypes.contains(rawLandUse)) {
          landUseType.value = rawLandUse;
        }
        final rawRoadAccess = listingData['roadAccess']?.toString().toLowerCase() ?? '';
        if (roadAccessOptions.contains(rawRoadAccess)) {
          roadAccess.value = rawRoadAccess;
        }
        selectedUtilities.assignAll(
          ListingUtils.parseStringList(listingData['utilities']),
        );

        final roomDetails = listingData['roomDetails']?.toString();
        final bedroomCount = listingData['bedrooms'];
        if (roomDetails != null && roomDetails.isNotEmpty) {
          selectedBedroom.value = roomDetails;
        } else if (bedroomCount != null) {
          final bInt = int.tryParse(bedroomCount.toString()) ?? 0;
          selectedBedroom.value = bInt == 0
              ? 'None'
              : (bInt >= 4 ? '4+ BHK' : '$bInt BHK');
        }
        selectedBathroom.value = listingData['bathrooms']?.toString() ?? '1';

        final rawUnit = listingData['propertyUnit']?.toString() ?? 'sq ft';
        areaUnit.value = areaUnits.contains(rawUnit) ? rawUnit : 'sq ft';
        rentPeriod.value = listingData['rentPriceUnit'] ?? 'per_month';
        
        // Furnishing status
        final furnishStatus = listingData['furnishingStatus']?.toString().toLowerCase() ?? 'furnished';
        if (furnishStatus.contains('semi')) {
          furnishing.value = FurnishingOption.semiFurnished;
        } else if (furnishStatus.contains('unfurnished')) {
          furnishing.value = FurnishingOption.unfurnished;
        } else {
          furnishing.value = FurnishingOption.furnished;
        }
        
        // Available from date
        if (listingData['availableFrom'] != null) {
          try {
            availableFrom.value = DateTime.parse(listingData['availableFrom']);
          } catch (e) {
            debugPrint('Error parsing date: $e');
          }
        }
        
        // Pre-select amenities after API loads
        Future.delayed(const Duration(seconds: 1), () {
          final amenityIdsString = listingData['amenityIds']?.toString() ?? '';
          final amenityIdsRaw = listingData['amenityIds'];

          List<String> selectedIds = [];

          if (amenityIdsRaw is String) {
            selectedIds = amenityIdsRaw
                .replaceAll('[', '')
                .replaceAll(']', '')
                .split(',')
                .map((e) => e.trim())
                .toList();
          } else if (amenityIdsRaw is List) {
            selectedIds = amenityIdsRaw
                .map((e) => e.toString())
                .toList();
          }

          debugPrint('selectedIds: $selectedIds');

          for (var amenity in amenities) {
            amenity.selected = selectedIds.contains(amenity.id);
          }

          amenities.refresh();
          // debugPrint('listingData: $listingData');
          // debugPrint('amenityIdsString: $amenityIdsString');
          // if (amenityIdsString.isNotEmpty) {
          //   final selectedIds = amenityIdsString.split(',').map((e) => e.trim()).toList();
          //
          //   for (var amenity in amenities) {
          //     if (selectedIds.contains(amenity.id)) {
          //       amenity.selected = true;
          //     }
          //   }
          //   amenities.refresh();
          // }
        });
      }
    }
  }

  Future<void> landlordAmenities() async {
    try {
      String url = AppConstant.baseUrl + AppConstant.landlordAmenities;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) return;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("landlordAmenities Response: ${response.body}");

      if (response.statusCode == 200) {
        final model = AmenitiesModel.fromJson(jsonDecode(response.body));
        amenitiesList.assignAll(model.data ?? []);

        // ✅ API data ko amenities list mein convert karo
        if (amenitiesList.isNotEmpty) {
          amenities.assignAll(
            amenitiesList.map((item) => AmenityOption(
              id: item.id?.toString() ?? '',
              label: item.name ?? '',
              iconPath: '',          // Local asset nahi hai ab
              iconUrl: item.icon,    // API se aaya icon URL
              selected: false,
            )).toList(),
          );
        }
      }
    } catch (e) {
      debugPrint("Error landlordAmenities: $e");
    }
  }



}
