import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' as http_parser;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/screens/choose_continue.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';
import 'package:stay_prime/landlord_flow/profile/help_support/screen/help_support_screen.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/screen/legal_info_screen.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_notification_screen.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_personal_info_screen.dart';
import 'package:stay_prime/socket_service/socket_service.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/tenant_profile/model/profile_model.dart';
import 'package:stay_prime/utils/app_constant.dart';

class TenantProfileController extends GetxController {
  final RxString firstName = ''.obs;
  final RxString lastName = ''.obs;
  final RxString email = ''.obs;
  final RxString phone = ''.obs;
  final RxString addressLine = ''.obs;
  final RxString townCity = ''.obs;
  final RxString postcode = ''.obs;
  final RxString country = ''.obs;
  final RxString profilePicUrl = ''.obs;
  final RxBool isVerified = false.obs;
  final RxBool isLoading = false.obs;

  Rx<File?> selectedImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();

  String get displayName => '${firstName.value} ${lastName.value}'.trim();
  String get fullNameForInfo => displayName;

  String get displayAddress {
    final parts = <String>[
      addressLine.value,
      townCity.value,
      postcode.value,
      country.value,
    ].where((p) => p.trim().isNotEmpty).toList();
    return parts.join(', ');
  }

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  /// Fetch Profile API (GET)
  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      String url = AppConstant.baseUrl + AppConstant.profile;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        debugPrint('Token not found');
        isLoading.value = false;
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

      debugPrint("Get Profile URL: $url");
      debugPrint("Get Profile Response: ${response.body}");

      if (response.statusCode == 200) {
        ProfileModel profileModel =
            ProfileModel.fromJson(jsonDecode(response.body));

        if (profileModel.data != null) {
          // Parse name into first and last name
          String fullName = profileModel.data!.name ?? '';
          List<String> nameParts = fullName.split(' ');
          firstName.value = nameParts.isNotEmpty ? nameParts.first : '';
          lastName.value = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

          email.value = profileModel.data!.email ?? '';
          phone.value = profileModel.data!.mobile ?? '';
          addressLine.value = profileModel.data!.address ?? '';
          townCity.value = profileModel.data!.city ?? '';
          postcode.value = profileModel.data!.postcode ?? '';
          country.value = profileModel.data!.country ?? '';
          profilePicUrl.value = profileModel.data!.profilePicUrl ?? '';
          isVerified.value = profileModel.data!.isVerified ?? false;

          debugPrint('Profile loaded: ${profileModel.data!.name}');
          debugPrint('hasActiveSubscription loaded: ${profileModel.data!.hasActiveSubscription}');
        }
      } else {
        final responseData = jsonDecode(response.body);
        debugPrint('Error: ${responseData['message']}');
      }
    } catch (e) {
      debugPrint("Error fetchProfile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Update Profile API (PUT) with Multipart
  Future<void> updateProfile({
    String? name,
    String? address,
    String? city,
    String? postcodeValue,
    String? countryValue,
    File? profilePic,
  }) async {
    try {
      isLoading.value = true;
      String url = AppConstant.baseUrl + AppConstant.profile;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        Get.snackbar(
          'Error',
          'Token not found. Please login again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        isLoading.value = false;
        return;
      }

      var request = http.MultipartRequest('PUT', Uri.parse(url));
      
      // Add headers
      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      // Add fields (only if provided - all optional)
      if (name != null && name.isNotEmpty) {
        request.fields['name'] = name;
      }
      if (address != null && address.isNotEmpty) {
        request.fields['address'] = address;
      }
      if (city != null && city.isNotEmpty) {
        request.fields['city'] = city;
      }
      if (postcodeValue != null && postcodeValue.isNotEmpty) {
        request.fields['postcode'] = postcodeValue;
      }
      if (countryValue != null && countryValue.isNotEmpty) {
        request.fields['country'] = countryValue;
      }

      // Add profile image if selected
      if (profilePic != null) {
        // Get proper file extension
        String filePath = profilePic.path;
        String fileExtension = filePath.split('.').last.toLowerCase();
        
        // Set proper MIME type based on extension
        String mimeType = 'image/jpeg'; // default
        if (fileExtension == 'png') {
          mimeType = 'image/png';
        } else if (fileExtension == 'jpg' || fileExtension == 'jpeg') {
          mimeType = 'image/jpeg';
        } else if (fileExtension == 'webp') {
          mimeType = 'image/webp';
        } else if (fileExtension == 'svg') {
          mimeType = 'image/svg+xml';
        }

        debugPrint('File path: $filePath');
        debugPrint('File extension: $fileExtension');
        debugPrint('MIME type: $mimeType');

        var stream = http.ByteStream(profilePic.openRead());
        var length = await profilePic.length();
        
        var multipartFile = http.MultipartFile(
          'profile_pic',
          stream,
          length,
          filename: 'profile_image.$fileExtension',
          contentType: http_parser.MediaType.parse(mimeType),
        );
        
        request.files.add(multipartFile);
      }

      debugPrint("Update Profile URL: $url");
      debugPrint("Update Profile Fields: ${request.fields}");

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      debugPrint("Update Profile Response: ${response.body}");

      if (response.statusCode == 200) {
        ProfileModel profileModel =
            ProfileModel.fromJson(jsonDecode(response.body));

        Get.snackbar(
          'Success',
          profileModel.message ?? 'Profile updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Refresh profile data
        await fetchProfile();
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Failed to update profile',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error updateProfile: $e");
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Pick Image from Gallery
  Future<void> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        selectedImage.value = File(image.path);
        // Upload immediately
        await updateProfile(profilePic: selectedImage.value);
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      Get.snackbar(
        'Error',
        'Failed to pick image',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Pick Image from Camera
  Future<void> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null) {
        selectedImage.value = File(image.path);
        // Upload immediately
        await updateProfile(profilePic: selectedImage.value);
      }
    } catch (e) {
      debugPrint("Error taking photo: $e");
      Get.snackbar(
        'Error',
        'Failed to take photo',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void openPersonalInfo() {
    Get.to(() => ProfilePersonalInfoScreen());
  }

  void openNotifications() {
    Get.to(() => ProfileNotificationScreen());
  }

  void openLegalInfo() {
    Get.to(() => LegalInfoScreen());
  }

  void openHelpSupport() {
    Get.to(() => HelpSupportScreen());
  }

  void deleteProfile() {
    Get.offAll(() => ChooseContinue());
  }

  void logout() async {
    if (Get.isRegistered<TenantSessionService>()) {
      TenantSessionService.to.clearPendingAction();
      await TenantSessionService.to.setLoggedIn(false);
    }
    if (Get.isRegistered<SocketService>()) {
      SocketService.to.disconnect();
    }

    // Clear SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    // Delete all controllers to clear cached data
    if (Get.isRegistered<ProfileController>()) {
      Get.delete<ProfileController>(force: true);
    }
    if (Get.isRegistered<TenantProfileController>()) {
      Get.delete<TenantProfileController>(force: true);
    }
    
    debugPrint("Logged out - All controllers deleted");
    
    Get.offAll(() => ChooseContinue());
  }

  void updateName(String first, String last) {
    firstName.value = first.trim();
    lastName.value = last.trim();
    
    // Combine and update via API
    String fullName = '${first.trim()} ${last.trim()}'.trim();
    updateProfile(name: fullName);
  }

  void updateEmail(String value) {
    email.value = value.trim();
  }

  void updatePhone(String value) {
    phone.value = value.trim();
  }

  void updateAddress({
    required String line,
    required String town,
    required String postcodeValue,
    required String countryValue,
  }) {
    addressLine.value = line;
    townCity.value = town;
    postcode.value = postcodeValue;
    country.value = countryValue;

    // Update via API
    updateProfile(
      address: line,
      city: town,
      postcodeValue: postcodeValue,
      countryValue: countryValue,
    );
  }
}
