import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:http/http.dart' as http;
import 'package:http/http.dart' as http_parser show MediaType;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_basic_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_location_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_photos_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_property_details_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_basic_screen.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_location_screen.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_photos_screen.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_property_details_screen.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_submitted_screen.dart';
import 'package:stay_prime/landlord_flow/listing/controller/listing_controller.dart';

import '../../../utils/app_constant.dart';
import '../../../utils/listing_utils.dart';
import '../../dashboard/controller/dashboard_controller.dart';
import '../../profile/controller/profile_controller.dart';

class AddListingReviewController extends GetxController {
  final RxBool isSubmitting = false.obs;
  final RxBool isEditMode = false.obs;
  final RxString editListingId = "".obs;

  @override
  void onInit() {
    super.onInit();
    _checkEditMode();
  }

  void _checkEditMode() {
    final args = Get.arguments;
    if (args != null && args['isEdit'] == true) {
      isEditMode.value = true;
      editListingId.value = args['listingId'] ?? '';
      debugPrint('Review screen in EDIT mode for listing: ${editListingId.value}');
    }
  }

  AddListingBasicController get basic => Get.find<AddListingBasicController>();
  AddListingLocationController get location => Get.find<AddListingLocationController>();
  AddListingPropertyDetailsController get details =>
      Get.find<AddListingPropertyDetailsController>();
  AddListingPhotosController get photos => Get.find<AddListingPhotosController>();

  String get propertyTypeLabel => basic.selectedPropertyTypeName.value;/*{
    switch (basic.propertyType.value) {
      case PropertyTypeOption.apartment:
        return 'Apartment';
      case PropertyTypeOption.house:
        return 'House';
      case PropertyTypeOption.room:
        return 'Room';
      case PropertyTypeOption.pgBeds:
        return "PG's & Beds";
    }
  }*/


  String get listingTypeLabel => basic.selectedListingTypeName.value;
  // String get listingTypeLabel => basic.selectedListingTypeName.value;
  String get getSelectedStayType => basic.selectedStayType.value;
  // String get listingTypeLabel => basic.listingType.value == ListingTypeOption.rent ? 'Rent' : 'Short Stay';

  String get propertyTitle =>
      basic.propertyTitleController.text.trim().isEmpty
          ? '2 BHK Apartment in indore'
          : basic.propertyTitleController.text.trim();

  String get description => basic.aboutController.text.trim().isEmpty
      ? 'No description added.'
      : basic.aboutController.text.trim();

  String get fullAddress {
    final parts = [
      location.addressLine1Controller.text,
      location.addressLine2Controller.text,
      location.cityController.text,
      location.selectedState.value,
      location.pincodeController.text,
      location.selectedCountry.value,
    ].where((p) => p.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  String get furnishingLabel {
    switch (details.furnishing.value) {
      case FurnishingOption.furnished:
        return 'Furnished';
      case FurnishingOption.semiFurnished:
        return 'Semi-Furnished';
      case FurnishingOption.unfurnished:
        return 'Unfurnished';
    }
  }

  String get rentDisplay => 'XAF ${details.rentController.text}/${details.rentPeriod.value}';
  String get salePriceDisplay {
    final val = double.tryParse(details.salePriceController.text.trim()) ?? 0;
    return ListingUtils.formatPriceNumber(val, currency: details.currency.value);
  }

  String get sellerTypeDisplay =>
      ListingUtils.formatSellerType(basic.sellerType.value);

  int _parseBedroomsCount(String value) {
    final v = value.toLowerCase().trim();
    if (v == 'none' || v == '0') return 0;
    if (v == 'studio') return 1;
    final match = RegExp(r'\d+').firstMatch(v);
    return int.tryParse(match?.group(0) ?? '') ?? 0;
  }
  String get rooms => details.selectedBedroom.value;
  String get bathrooms => details.selectedBathroom.value;

  String get depositDisplay => 'XAF ${details.depositController.text}';

  List<AmenityOption> get selectedAmenities =>
      details.amenities.where((a) => a.selected).toList();

  int get extraAmenityCount {
    final count = selectedAmenities.length;
    return count > 4 ? count - 4 : 0;
  }

  void editBasic() => Get.to(() => AddListingBasicScreen());
  void editLocation() => Get.to(() => AddListingLocationScreen());
  void editDetails() => Get.to(() => AddListingPropertyDetailsScreen());
  void editPhotos() => Get.to(() => AddListingPhotosScreen());
  final ProfileController profileController = Get.put(ProfileController());
  Future<void> submitListing() async {
    isSubmitting.value = true;
    await Future.delayed(const Duration(milliseconds: 500));

    // Listing creation is completely free for landlords (optional Boosts happen post-creation).
    if (isEditMode.value) {
      await updateListingApi();
    } else {
      await landlordOnboardingApi();
    }

    isSubmitting.value = false;
  }

  String _dashboardTitle() {
    final title = propertyTitle;
    if (title.toLowerCase().contains('bhk') || title.toLowerCase().contains('apartment')) {
      return title;
    }
    return '${details.layoutLabel(details.layout.value)} Apartment';
  }

  String _dashboardLocation() {
    final line = location.addressLine1Controller.text.trim();
    final city = location.cityController.text.trim();
    if (line.isNotEmpty && city.isNotEmpty) return '$line, $city';
    return fullAddress;
  }

  String _formatSubmittedDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  Future<http.MultipartFile> createImageMultipartFile(
      String fieldName,
      String imagePath,
      ) async {

    File imageFile = File(imagePath);

    String fileExtension =
    imagePath.split('.').last.toLowerCase();

    String mimeType = 'image/jpeg';

    if (fileExtension == 'png') {
      mimeType = 'image/png';
    } else if (fileExtension == 'jpg' ||
        fileExtension == 'jpeg') {
      mimeType = 'image/jpeg';
    } else if (fileExtension == 'webp') {
      mimeType = 'image/webp';
    } else if (fileExtension == 'svg') {
      mimeType = 'image/svg+xml';
    } else if (fileExtension == 'pdf') {
      mimeType = 'application/pdf';
    }

    debugPrint("Field: $fieldName");
    debugPrint("Path: $imagePath");
    debugPrint("Extension: $fileExtension");
    debugPrint("MimeType: $mimeType");

    var stream = http.ByteStream(imageFile.openRead());
    var length = await imageFile.length();



    return http.MultipartFile(
      fieldName,
      stream,
      length,
      filename: "${fieldName}.$fileExtension",
      contentType: http_parser.MediaType.parse(mimeType),
    );
  }

  Future<void> landlordOnboardingApi() async {
    try {

      SharedPreferences prefs =
      await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";

      String url =
          AppConstant.baseUrl + AppConstant.landlordListings;

      var request = http.MultipartRequest(
        "POST",
        Uri.parse(url),
      );

      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      /// Text Fields
      request.fields["purpose"] = basic.purpose.value;
      request.fields["title"] = propertyTitle.toString();
      request.fields["about"] = basic.aboutController.text.toString();
      request.fields["propertyTypeId"] =
          basic.selectedPropertyTypeId.value.toString();
      request.fields["listingTypeId"] =
          basic.selectedListingTypeId.value.toString();
      request.fields["address1"] =
          location.addressLine1Controller.text.toString();
      request.fields["address2"] = location.addressLine2Controller.text;

      final lat = location.mapPosition.value.latitude;
      final lng = location.mapPosition.value.longitude;
      if (lat != 0.0 && lng != 0.0) {
        request.fields["latitude1"] = lat.toString();
        request.fields["longitude1"] = lng.toString();
      }
      request.fields["city"] = location.cityController.text.toString();
      request.fields["state"] = location.selectedState.value.toString();
      request.fields["pincode"] = location.pincodeController.text.toString();
      request.fields["country"] = location.selectedCountry.value.toString();
      request.fields["propertyArea"] = details.areaController.text.trim();
      request.fields["propertyUnit"] = details.areaUnit.value;

      if (basic.isSale) {
        request.fields["sellerType"] = basic.sellerType.value;
        request.fields["salePrice"] = details.salePriceController.text.trim();
        request.fields["currency"] = details.currency.value;
        request.fields["bedrooms"] =
            _parseBedroomsCount(details.selectedBedroom.value).toString();
        request.fields["bathrooms"] =
            (int.tryParse(details.selectedBathroom.value) ?? 0).toString();
        if (details.landUseType.value.isNotEmpty) {
          request.fields["landUseType"] = details.landUseType.value;
        }
        if (details.roadAccess.value.isNotEmpty) {
          request.fields["roadAccess"] = details.roadAccess.value;
        }
        if (details.selectedUtilities.isNotEmpty) {
          request.fields["utilities"] =
              jsonEncode(details.selectedUtilities.toList());
        }
        if (details.titleSurveyController.text.trim().isNotEmpty) {
          request.fields["titleSurveyInfo"] =
              details.titleSurveyController.text.trim();
        }
        if (details.videoUrlController.text.trim().isNotEmpty) {
          request.fields["videoUrl"] = details.videoUrlController.text.trim();
        }
      } else {
        request.fields["stayType"] =
            getSelectedStayType == "Long Stay" ? "long_stay" : "short_stay";
        request.fields["roomDetails"] =
            details.selectedBedroom.value.toString();
        request.fields["bathrooms"] =
            details.selectedBathroom.value.toString();
        request.fields["furnishingStatus"] =
            furnishingLabel.toLowerCase().toString();
        request.fields["rentPrice"] = details.rentController.text;
        request.fields["rentPriceUnit"] =
            details.rentPeriod.value.toString().toLowerCase();
        request.fields["securityDeposit"] = details.depositController.text;
        request.fields["availableFrom"] =
            details.availableFrom.value.toString();
      }

      final selectedAmenityIds = details.amenities
          .where((a) => a.selected && int.tryParse(a.id) != null)
          .map((a) => int.parse(a.id))
          .toList();
      request.fields["amenityIds"] = selectedAmenityIds.join(',');

      /// Images
      for (String path in photos.allPhotoPaths) {
        if (path.startsWith('http://') ||
            path.startsWith('https://') ||
            path.startsWith('/uploads/')) {
          continue;
        }
        request.files.add(
          await createImageMultipartFile(
            "images",
            path,
          ),
        );
      }

      /// Optional Private Authority Document (Sale)
      if (basic.isSale &&
          photos.authorityDocumentPath.value != null &&
          photos.authorityDocumentPath.value!.isNotEmpty) {
        request.files.add(
          await createImageMultipartFile(
            "authority_document",
            photos.authorityDocumentPath.value!,
          ),
        );
      }
      // if (photos.mainPhotoPath.value != null) {
      //   request.files.add(
      //     await createImageMultipartFile(
      //       "images", //array<string> list
      //       photos.allPhotoPaths.toString(),
      //     ),
      //   );
      // }

      debugPrint("URL => $url");
      debugPrint("Fields => ${request.fields}");

      final streamedResponse = await request.send();

      final response =
      await http.Response.fromStream(streamedResponse);

      debugPrint("Status => ${response.statusCode}");
      debugPrint("Response => ${response.body}");
      for (var file in request.files) {
        debugPrint(
          "UPLOAD => ${file.field} | ${file.filename}",
        );
      }
      debugPrint("landlordOnboardingApi Error => ${response.statusCode}");
      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        final json =
        jsonDecode(response.body);
        String listingId = json['data']['listingId'];
        print('listingId====$listingId');
        Get.snackbar(
          "Success",
          json["message"] ?? "Listing created successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        final refId = 'REF-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
        final submittedAt = DateTime.now();
// Refresh the listing controller
        if (Get.isRegistered<ListingController>()) {
          Get.find<ListingController>().fetchListings();
        }
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().fetchListings();
        }

            Get.off(
          () => AddListingSubmittedScreen(),
          arguments: {
            'referenceId': listingId,
            'submittedAt': submittedAt,
            'listing': {
              'id': listingId,
              'title': _dashboardTitle(),
              'location': _dashboardLocation(),
              'propertyType': details.layoutLabel(details.layout.value),
              'area': '${details.areaController.text} ${details.areaUnit.value}',
              'rent': 'XAF ${details.rentController.text}',
              'submittedOn': _formatSubmittedDate(submittedAt),
              'imagePath': photos.mainPhotoPath.value,
            },
          },
        );
        // Get.snackbar(
        //   "Success",
        //   "Verification submitted successfully",
        //   snackPosition: SnackPosition.BOTTOM,
        //   backgroundColor: Colors.green,
        //   colorText: Colors.white,
        // );
      } else {
        final json =
        jsonDecode(response.body);
        debugPrint("landlordOnboardingApi Error => ${response.statusCode}");
        debugPrint("landlordOnboardingApi Error => ${json["message"]}");
        String errorMessage = json["message"] ?? "Something went wrong";

        if (json["errors"] != null &&
            json["errors"] is List &&
            json["errors"].isNotEmpty) {
          errorMessage = json["errors"][0]["message"] ?? errorMessage;
        }

        Get.snackbar(
          "Error",
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {

      debugPrint("landlordOnboardingApi Error => $e");

      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
    }
  }

  // ✅ NEW: Update Listing API (PATCH)
  Future<void> updateListingApi() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";

      String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}/${editListingId.value}';

      var request = http.MultipartRequest("PATCH", Uri.parse(url));

      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      /// Text Fields - same as POST
      request.fields["purpose"] = basic.purpose.value;
      request.fields["title"] = propertyTitle.toString();
      request.fields["about"] = basic.aboutController.text.toString();
      request.fields["propertyTypeId"] =
          basic.selectedPropertyTypeId.value.toString();
      request.fields["listingTypeId"] =
          basic.selectedListingTypeId.value.toString();
      request.fields["address1"] =
          location.addressLine1Controller.text.toString();
      request.fields["address2"] = location.addressLine2Controller.text;

      final lat = location.mapPosition.value.latitude;
      final lng = location.mapPosition.value.longitude;
      if (lat != 0.0 && lng != 0.0) {
        request.fields["latitude1"] = lat.toString();
        request.fields["longitude1"] = lng.toString();
      }
      request.fields["city"] = location.cityController.text.toString();
      request.fields["state"] = location.selectedState.value.toString();
      request.fields["pincode"] = location.pincodeController.text.toString();
      request.fields["country"] = location.selectedCountry.value.toString();
      request.fields["propertyArea"] = details.areaController.text.trim();
      request.fields["propertyUnit"] = details.areaUnit.value;

      if (basic.isSale) {
        request.fields["sellerType"] = basic.sellerType.value;
        request.fields["salePrice"] = details.salePriceController.text.trim();
        request.fields["currency"] = details.currency.value;
        request.fields["bedrooms"] =
            _parseBedroomsCount(details.selectedBedroom.value).toString();
        request.fields["bathrooms"] =
            (int.tryParse(details.selectedBathroom.value) ?? 0).toString();
        if (details.landUseType.value.isNotEmpty) {
          request.fields["landUseType"] = details.landUseType.value;
        }
        if (details.roadAccess.value.isNotEmpty) {
          request.fields["roadAccess"] = details.roadAccess.value;
        }
        request.fields["utilities"] =
            jsonEncode(details.selectedUtilities.toList());
        if (details.titleSurveyController.text.trim().isNotEmpty) {
          request.fields["titleSurveyInfo"] =
              details.titleSurveyController.text.trim();
        }
        if (details.videoUrlController.text.trim().isNotEmpty) {
          request.fields["videoUrl"] = details.videoUrlController.text.trim();
        }
      } else {
        request.fields["stayType"] =
            getSelectedStayType == "Long Stay" ? "long_stay" : "short_stay";
        request.fields["roomDetails"] =
            details.selectedBedroom.value.toString();
        request.fields["bathrooms"] =
            (int.tryParse(details.selectedBathroom.value.toString()) ?? 1)
                .toString();
        request.fields["furnishingStatus"] =
            furnishingLabel.toLowerCase().toString();
        request.fields["rentPrice"] = details.rentController.text;
        request.fields["rentPriceUnit"] =
            details.rentPeriod.value.toString().toLowerCase();
        request.fields["securityDeposit"] = details.depositController.text;
        request.fields["availableFrom"] =
            details.availableFrom.value.toString();
      }

      final selectedAmenityIds = details.amenities
          .where((a) => a.selected && int.tryParse(a.id) != null)
          .map((a) => int.parse(a.id))
          .toList();
      request.fields["amenityIds"] = selectedAmenityIds.join(',');

      if (photos.retainedImageIds.isNotEmpty) {
        request.fields["retainedImageIds"] = jsonEncode(photos.retainedImageIds);
      }

      /// Images - only add new ones if user selected
      if (photos.allPhotoPaths.isNotEmpty) {
        for (String path in photos.allPhotoPaths) {
          if (path.startsWith('/uploads/') ||
              path.startsWith('http://') ||
              path.startsWith('https://')) {
            debugPrint('Skipping existing image: $path');
            continue;
          }

          debugPrint('Uploading new image: $path');
          request.files.add(
            await createImageMultipartFile("images", path),
          );
        }
      }

      if (basic.isSale &&
          photos.authorityDocumentPath.value != null &&
          photos.authorityDocumentPath.value!.isNotEmpty) {
        request.files.add(
          await createImageMultipartFile(
            "authority_document",
            photos.authorityDocumentPath.value!,
          ),
        );
      }
      // if (photos.allPhotoPaths.isNotEmpty) {
      //   for (String path in photos.allPhotoPaths) {
      //     print('path===$path');
      //     request.files.add(
      //       await createImageMultipartFile("images", path),
      //     );
      //   }
      // }

      debugPrint("UPDATE URL => $url");
      debugPrint("UPDATE Fields => ${request.fields}");

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("UPDATE Status => ${response.statusCode}");
      debugPrint("UPDATE Response => ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body);
        
        Get.snackbar(
          "Success",
          json["message"] ?? "Listing updated successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate back to listing screen and refresh
        Get.until((route) => route.isFirst);
        
        // Refresh the listing controller
        if (Get.isRegistered<ListingController>()) {
          Get.find<ListingController>().fetchListings();
        }
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().fetchListings();
        }
      } else {
        final json = jsonDecode(response.body);
        debugPrint("updateListingApi Error => ${json["message"]}");
        String errorMessage = json["message"] ?? "Something went wrong";

        if (json["errors"] != null &&
            json["errors"] is List &&
            json["errors"].isNotEmpty) {
          errorMessage = json["errors"][0]["message"] ?? errorMessage;
        }

        Get.snackbar(
          "Error",
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("updateListingApi Error => $e");
      Get.snackbar(
        "Error",
        "Something went wrong",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }



}
