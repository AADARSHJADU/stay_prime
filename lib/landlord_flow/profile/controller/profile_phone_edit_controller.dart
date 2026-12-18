import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';

import '../../../tenant_flow/tenant_profile/model/profile_model.dart';
import '../../../utils/app_constant.dart';

class ProfilePhoneEditController extends GetxController {
  final phoneController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    phoneController.text = Get.find<ProfileController>().phone.value;
  }

  void save() {

    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      Get.snackbar('Error', 'Please enter phone number', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (phone.length < 8) {
      Get.snackbar('Error', 'Please enter a valid phone number', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    Get.find<ProfileController>().updatePhone(phone);
    Get.back();
    // Get.find<ProfileController>().updatePhone(phone);
    // updateProfile(mobile: phone);

  }


  Future<void> updateProfile({
    String? mobile,
  }) async {
    try {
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
        return;
      }

      var request = http.MultipartRequest('PUT', Uri.parse(url));

      // Add headers
      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      // Add fields (only if provided - all optional)
      if (mobile != null && mobile.isNotEmpty) {
        request.fields['mobile'] = mobile;
      }
      // if (address != null && address.isNotEmpty) {
      //   request.fields['address'] = address;
      // }
      // if (city != null && city.isNotEmpty) {
      //   request.fields['city'] = city;
      // }
      // if (postcodeValue != null && postcodeValue.isNotEmpty) {
      //   request.fields['postcode'] = postcodeValue;
      // }
      // if (countryValue != null && countryValue.isNotEmpty) {
      //   request.fields['country'] = countryValue;
      // }
      //
      // // Add profile image if selected
      // if (profilePic != null) {
      //   // Get proper file extension
      //   String filePath = profilePic.path;
      //   String fileExtension = filePath.split('.').last.toLowerCase();
      //
      //   // Set proper MIME type based on extension
      //   String mimeType = 'image/jpeg'; // default
      //   if (fileExtension == 'png') {
      //     mimeType = 'image/png';
      //   } else if (fileExtension == 'jpg' || fileExtension == 'jpeg') {
      //     mimeType = 'image/jpeg';
      //   } else if (fileExtension == 'webp') {
      //     mimeType = 'image/webp';
      //   } else if (fileExtension == 'svg') {
      //     mimeType = 'image/svg+xml';
      //   }
      //
      //   debugPrint('File path: $filePath');
      //   debugPrint('File extension: $fileExtension');
      //   debugPrint('MIME type: $mimeType');
      //
      //   var stream = http.ByteStream(profilePic.openRead());
      //   var length = await profilePic.length();
      //
      //   var multipartFile = http.MultipartFile(
      //     'profile_pic',
      //     stream,
      //     length,
      //     filename: 'profile_image.$fileExtension',
      //     contentType: http_parser.MediaType.parse(mimeType),
      //   );
      //
      //   request.files.add(multipartFile);
      // }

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
        Get.back();
        // Refresh profile data
        // await fetchProfile();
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
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
