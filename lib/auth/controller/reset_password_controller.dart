import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart' show SharedPreferences;
import 'package:stay_prime/auth/screens/login_screen.dart';
import 'package:stay_prime/utils/app_constant.dart';

class ResetPasswordController extends GetxController {
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  RxBool isNewPasswordVisible = false.obs;
  RxBool isConfirmPasswordVisible = false.obs;
  RxBool isLoading = false.obs;

  String email = '';
  String resetToken = '';

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments as Map<String, dynamic>? ?? {};
    email = arguments['email'] ?? '';
    resetToken = arguments['resetToken'] ?? '';
    debugPrint('Reset Password - Email: $email, Token: $resetToken');
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future<void> resetPassword() async {
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (newPassword.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter new password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (newPassword.length < 4) {
      Get.snackbar(
        'Error',
        'Password must be at least 4 characters',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (confirmPassword.isEmpty) {
      Get.snackbar(
        'Error',
        'Please confirm your password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (newPassword != confirmPassword) {
      Get.snackbar(
        'Error',
        'Passwords do not match',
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
    prefs.setString('whichLogin',whichLogin!);

    await resetPasswordApi(newPassword);
    isLoading.value = false;
  }

  /// Reset Password API
  Future<void> resetPasswordApi(String newPassword) async {
    try {
      String url = AppConstant.baseUrl + AppConstant.resetPassword;

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "email": email,
          "resetToken": resetToken,
          "newPassword": newPassword,
        }),
      );

      debugPrint("Reset Password URL: $url");
      debugPrint("Reset Password Response: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        Get.snackbar(
          'Success',
          responseData['message'] ?? 'Password reset successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to login screen
        SharedPreferences prefs = await SharedPreferences.getInstance();
        String whichLogin = prefs.getString('whichLogin') ?? '';

        Get.offAll(
              () => LoginScreen(),
          arguments: {
            'whichLogin': whichLogin,
          },
        );

        // Get.offAll(() => LoginScreen());
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Failed to reset password',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error resetPasswordApi: $e");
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
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
