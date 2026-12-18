import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/bottom_nav/screen/tenant_bottom_nav_screen.dart';
import 'package:stay_prime/tenant_flow/tenant_profile/controller/tenant_profile_controller.dart';
import 'package:stay_prime/utils/app_constant.dart';

class  TenantProfileEmailVerifyController extends GetxController {
  final List<TextEditingController> otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  late final String pendingEmail;
  final RxInt resendSeconds = 0.obs;
  final RxBool isLoading = false.obs;
  Timer? _resendTimer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    pendingEmail = (args is Map ? args['email'] : null)?.toString() ?? '';
    _startResendTimer();
  }

  String get otp =>
      otpControllers.map((c) => c.text.trim()).join();

  void onOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> resendCode() async {
    if (resendSeconds.value > 0) return;
    await resendOtpApi();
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

  Future<void> save() async {
    if (otp.length < 6) {
      Get.snackbar(
        'Error',
        'Please enter the 6-digit code',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    await verifyOtpApi();
    isLoading.value = false;
  }

  /// Verify OTP API
  Future<void> verifyOtpApi() async {
    try {
      String url = AppConstant.baseUrl + AppConstant.changeEmailVerify;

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
          "otp": otp,
        }),
      );

      debugPrint("Verify Email OTP URL: $url");
      debugPrint("Verify Email OTP Response: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        Get.snackbar(
          'Success',
          responseData['message'] ?? 'Email changed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Update email in tenant profile controller
        if (pendingEmail.isNotEmpty && Get.isRegistered<TenantProfileController>()) {
          Get.find<TenantProfileController>().email.value = pendingEmail;
        }

        // Refresh profile to get updated data

        Get.offAll(() => TenantBottomNavScreen());
        // if (Get.isRegistered<TenantProfileController>()) {
        //   await Get.find<TenantProfileController>().fetchProfile();
        // }
        //
        // // Go back to profile screen
        // Get.back(); // Close verify screen
        // Get.back(); // Close email edit screen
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
      String url = AppConstant.baseUrl + AppConstant.changeEmailResendOtp;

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
      );

      debugPrint("Resend Email OTP URL: $url");
      debugPrint("Resend Email OTP Response: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        Get.snackbar(
          'Success',
          responseData['message'] ?? 'OTP sent successfully',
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
    for (final c in otpControllers) {
      c.dispose();
    }
    for (final n in focusNodes) {
      n.dispose();
    }
    super.onClose();
  }
}
