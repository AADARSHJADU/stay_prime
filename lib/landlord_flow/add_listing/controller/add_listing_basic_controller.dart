import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/add_listing/model/property_type_model.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_location_screen.dart';
import '../../../utils/app_constant.dart';
import '../model/listing_type_model.dart';

enum PropertyTypeOption { apartment, house, room, pgBeds }

enum ListingTypeOption { rent, shortStay }

class AddListingBasicController extends GetxController {
  final propertyTitleController = TextEditingController();
  final aboutController = TextEditingController();

  final Rx<PropertyTypeOption> propertyType = PropertyTypeOption.apartment.obs;
  final Rx<ListingTypeOption> listingType = ListingTypeOption.rent.obs;
  final RxString purpose = 'rent'.obs;
  final RxString sellerType = 'owner'.obs;
  final RxInt aboutCharCount = 0.obs;

  static const List<Map<String, String>> sellerTypeOptions = [
    {'value': 'owner', 'label': 'Owner'},
    {'value': 'agent', 'label': 'Agent'},
    {'value': 'developer', 'label': 'Developer'},
    {'value': 'representative', 'label': 'Representative'},
  ];

  bool get isSale => purpose.value == 'sale';

  void selectPurpose(String value) {
    purpose.value = value == 'sale' ? 'sale' : 'rent';
  }

  void selectSellerType(String value) {
    sellerType.value = value;
  }

  final RxList<PropertyTypeDataModel> propertyTypes =
      <PropertyTypeDataModel>[].obs;

  final RxList<ListingTypeDataModel> listingTypes =
      <ListingTypeDataModel>[].obs;

  final RxnInt selectedPropertyTypeId = RxnInt();
  final RxString selectedPropertyTypeName ="".obs;
  final RxString selectedListingTypeName ="".obs;
  final RxnInt selectedListingTypeId = RxnInt();

  // Edit mode variables
  final RxBool isEditMode = false.obs;
  final RxString editListingId = "".obs;

  static const int aboutMaxLength = 200;

  final RxString selectedStayType = 'Long Stay'.obs;

  final List<String> stayTypes = [
    'Long Stay',
    'Short Stay',
  ];

  void selectStayType(String type) {
    selectedStayType.value = type;
    debugPrint('selectedStayType===$selectedStayType');
  }

  @override
  void onInit() {
    super.onInit();
    aboutController.addListener(_updateAboutCount);
    landlordPropertyType();
    landlordListingType();
    _checkEditMode();
  }

  void _checkEditMode() {
    final args = Get.arguments;
    if (args != null && args['isEdit'] == true) {
      isEditMode.value = true;
      editListingId.value = args['listingId'] ?? '';
      final listingData = args['listingData'];
      
      if (listingData != null) {
        // Pre-populate fields
        propertyTitleController.text = listingData['title'] ?? '';
        aboutController.text = listingData['about'] ?? '';
        selectedListingTypeName.value = listingData['stayType'] ?? '';
        print('listingData==$listingData');

        if(listingData['stayType']=='short_stay'){
          selectedStayType.value = 'Short Stay';
        }else{
          selectedStayType.value = 'Long Stay';
        }

        final listingPurpose = listingData['purpose']?.toString().toLowerCase();
        if (listingPurpose == 'sale' || listingPurpose == 'rent') {
          purpose.value = listingPurpose!;
        }
        final listingSeller = listingData['sellerType']?.toString().toLowerCase();
        if (listingSeller != null && listingSeller.isNotEmpty) {
          sellerType.value = listingSeller;
        }

        // Wait for API data to load first
        Future.delayed(const Duration(milliseconds: 500), () {
          selectedPropertyTypeId.value = listingData['propertyTypeId'];
          selectedPropertyTypeName.value = listingData['propertyType']?['name'] ?? '';
          
          selectedListingTypeId.value = listingData['listingTypeId'];
          selectedListingTypeName.value = listingData['listingType']?['name'] ?? '';
        });
      }
    }
  }

  void _updateAboutCount() {
    aboutCharCount.value = aboutController.text.length;
  }

  // void selectPropertyType(PropertyTypeOption type) {
  //   propertyType.value = type;
  // }
  // void selectListingType(ListingTypeOption type) {
  //   listingType.value = type;
  // }

  void selectPropertyType(int id, String? name) {
    selectedPropertyTypeId.value = id;
    selectedPropertyTypeName.value = name!;
  }

  void selectListingType(int id, String? name) {
    selectedListingTypeId.value = id;
    selectedListingTypeName.value = name!;
  }

  void onNext() {
    if (propertyTitleController.text.trim().isEmpty) {
      Get.snackbar(
        'Property Title',
        'Please enter a property title',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    // Pass edit mode data to next screen
    if (isEditMode.value) {
      Get.to(
        () => AddListingLocationScreen(),
        arguments: Get.arguments, // Forward the edit arguments
      );
    } else {
      Get.to(() => AddListingLocationScreen());
    }
  }

  @override
  void onClose() {
    // propertyTitleController.dispose();
    // aboutController.dispose();
    super.onClose();
  }



  Future<void> landlordPropertyType() async {
    try {
      // isLoading.value = true;
      String url = AppConstant.baseUrl + AppConstant.landlordPropertyType;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        debugPrint('Token not found');
        // isLoading.value = false;
        return;
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("landlordPropertyType token: $token");
      debugPrint("landlordPropertyType URL: $url");
      debugPrint("landlordPropertyType Response: ${response.body}");

      if (response.statusCode == 200) {
        final model =
        PropertyTypeModel.fromJson(jsonDecode(response.body));

        propertyTypes.assignAll(model.data ?? []);

        if (propertyTypes.isNotEmpty) {
          selectedPropertyTypeId.value = propertyTypes.first.id;
        }

      } else {
        final responseData = jsonDecode(response.body);
        debugPrint('Error: ${responseData['message']}');
      }
    } catch (e) {
      debugPrint("Error landlordPropertyType: $e");
    } finally {
    }
  }

  Future<void> landlordListingType() async {
    try {
      String url = AppConstant.baseUrl + AppConstant.landlordListingType;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      debugPrint("url==$url");
      debugPrint("response.statusCode==${response.statusCode}");
      if (response.statusCode == 200) {
        final model =
        ListingTypeModel.fromJson(jsonDecode(response.body));

        listingTypes.assignAll(model.data ?? []);

        // 🔥 IMPORTANT FIX
        if (listingTypes.isNotEmpty) {
          Future.delayed(Duration.zero, () {
            selectedListingTypeId.value = listingTypes.first.id;
          });
        }
      }
    } catch (e) {
      debugPrint("Error landlordListingType: $e");
    }
  }
  // Future<void> landlordListingType() async {
  //   try {
  //     // isLoading.value = true;
  //     String url = AppConstant.baseUrl + AppConstant.landlordListingType;
  //
  //     SharedPreferences prefs = await SharedPreferences.getInstance();
  //     String? token = prefs.getString('token');
  //
  //     if (token == null || token.isEmpty) {
  //       debugPrint('Token not found');
  //       // isLoading.value = false;
  //       return;
  //     }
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
  //     debugPrint("landlordListingType token: $token");
  //     debugPrint("landlordListingType URL: $url");
  //     debugPrint("landlordListingType Response: ${response.body}");
  //
  //     if (response.statusCode == 200) {
  //       final model =
  //       ListingTypeModel.fromJson(jsonDecode(response.body));
  //
  //       listingTypes.assignAll(model.data ?? []);
  //
  //       if (listingTypes.isNotEmpty) {
  //         selectedListingTypeId.value = listingTypes.first.id;
  //       }
  //
  //     } else {
  //       final responseData = jsonDecode(response.body);
  //       debugPrint('Error: ${responseData['message']}');
  //     }
  //   } catch (e) {
  //     debugPrint("Error landlordListingType: $e");
  //   } finally {
  //   }
  // }
}
