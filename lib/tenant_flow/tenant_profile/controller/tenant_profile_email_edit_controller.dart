import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_email_verify_screen.dart';
import 'package:stay_prime/tenant_flow/tenant_profile/controller/tenant_profile_controller.dart';
import 'package:stay_prime/utils/app_constant.dart';

import '../screen/tenant_profile_email_verify_screen.dart';

class TenantProfileEmailEditController extends GetxController {
  final emailController = TextEditingController();
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Try to get TenantProfileController first, fallback to ProfileController
    if (Get.isRegistered<TenantProfileController>()) {
      emailController.text = Get.find<TenantProfileController>().email.value;
    }
  }

  Future<void> onContinue() async {
    final email = emailController.text.trim();
    
    if (email.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    
    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        'Error',
        'Please enter a valid email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Check if email is same as current
    String currentEmail = '';
    if (Get.isRegistered<TenantProfileController>()) {
      currentEmail = Get.find<TenantProfileController>().email.value;
    }
    
    if (email == currentEmail) {
      Get.snackbar(
        'Error',
        'Please enter a different email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    await requestEmailChange(email);
    isLoading.value = false;
  }

  /// Request Email Change API
  Future<void> requestEmailChange(String newEmail) async {
    try {
      String url = AppConstant.baseUrl + AppConstant.changeEmail;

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

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "newEmail": newEmail,
        }),
      );

      debugPrint("Request Email Change URL: $url");
      debugPrint("Request Email Change Response: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        Get.snackbar(
          'Success',
          responseData['message'] ?? 'OTP sent to your new email',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to verify OTP screen
        Get.to(
          () => TenantProfileEmailVerifyScreen(),
          // () => ProfileEmailVerifyScreen(),
          arguments: {'email': newEmail},
        );
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Failed to request email change',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error requestEmailChange: $e");
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
