import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/screens/verify_otp_screen.dart';
import 'package:stay_prime/utils/app_constant.dart';

class ForgotPasswordController extends GetxController {
  final emailController = TextEditingController();
  RxBool isLoading = false.obs;

  Future<void> submit() async {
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

    isLoading.value = true;
    SharedPreferences prefs =
    await SharedPreferences.getInstance();
    // Call login API directly - it will handle navigation based on API response role
    String? whichLogin = prefs.getString('whichLogin');
    // Navigate based on API response role, not SharedPreferences
    debugPrint('whichLogin==$whichLogin');
    await forgotPasswordApi(email);
    isLoading.value = false;
  }

  /// Forgot Password API
  Future<void> forgotPasswordApi(String email) async {
    try {
      String url = AppConstant.baseUrl + AppConstant.forgotPassword;

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "email": email,
        }),
      );

      debugPrint("Forgot Password URL: $url");
      debugPrint("Forgot Password Response: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        Get.snackbar(
          'Success',
          responseData['message'] ?? 'OTP sent to your email',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to OTP screen
        Get.to(() => VerifyOtpScreen(), arguments: email);
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Failed to send OTP',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error forgotPasswordApi: $e");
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
