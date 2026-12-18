import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/screens/reset_password_screen.dart';
import 'package:stay_prime/utils/app_constant.dart';

class VerifyOtpController extends GetxController {
  Timer? _resendTimer;
  final List<TextEditingController> otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  RxBool isLoading = false.obs;
  RxInt resendSeconds = 0.obs;
  RxString resetToken = ''.obs;

  String get email => Get.arguments as String? ?? '';

  String get otp => otpControllers.map((controller) => controller.text.trim()).join();

  @override
  void onInit() {
    super.onInit();
    _startResendTimer();
  }

  void onOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }
  }

  void resendCode() {
    if (resendSeconds.value > 0) return;
    resendOtpApi();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    resendSeconds.value = 30;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value <= 1) {
        resendSeconds.value = 0;
        timer.cancel();
      } else {
        resendSeconds.value--;
      }
    });
  }

  Future<void> verifyOtp() async {
    if (otp.length < 6) {
      Get.snackbar(
        'Error',
        'Please enter the 6-digit OTP',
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
    await verifyOtpApi();
    isLoading.value = false;
  }

  /// Verify OTP API
  Future<void> verifyOtpApi() async {
    try {
      String url = AppConstant.baseUrl + AppConstant.verifyOtp;

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "email": email,
          "otp": otp,
        }),
      );

      debugPrint("Verify OTP URL: $url");
      debugPrint("Verify OTP Response: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Store reset token from response
        if (responseData['data'] != null && responseData['data']['resetToken'] != null) {
          resetToken.value = responseData['data']['resetToken'];
        }

        Get.snackbar(
          'Success',
          responseData['message'] ?? 'OTP verified successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to reset password screen with email and reset token
        Get.to(() => ResetPasswordScreen(), arguments: {
          'email': email,
          'resetToken': resetToken.value,
        });
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Invalid OTP',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error verifyOtpApi: $e");
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Resend OTP API
  Future<void> resendOtpApi() async {
    try {
      String url = AppConstant.baseUrl + AppConstant.resendOtp;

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

      debugPrint("Resend OTP URL: $url");
      debugPrint("Resend OTP Response: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        Get.snackbar(
          'Success',
          responseData['message'] ?? 'A new code has been sent to your email',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        _startResendTimer();
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Failed to resend OTP',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error resendOtpApi: $e");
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
    _resendTimer?.cancel();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final node in focusNodes) {
      node.dispose();
    }
    super.onClose();
  }
}
