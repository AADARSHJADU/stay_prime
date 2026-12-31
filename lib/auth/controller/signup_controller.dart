import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/controller/login_controller.dart';
import 'package:stay_prime/auth/screens/login_screen.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import '../../landlord_flow/personal_info/screen/personal_info_screen.dart';
import '../../utils/app_constant.dart';
import '../model/registration_model.dart';

class SignupController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  RxBool isPasswordVisible = false.obs;
  RxBool isLoading = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your name',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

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

    if (phone.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your phone number',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (password.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (password.length < 4) {
      Get.snackbar(
        'Error',
        'Password must be at least 4 characters',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    await registerApi(name, phone, email, password);
    isLoading.value = false;
  }

  Future<void> handleRegisterSuccess(
    RegistrationModel registrationModel,
    SharedPreferences prefs,
    String? whichLogin,
  ) async {
    await prefs.setString("userName", registrationModel.data?.name ?? '');
    await prefs.setString("userEmail", registrationModel.data?.email ?? '');
    await prefs.setString("userId", registrationModel.data?.id.toString() ?? '');
    await prefs.setString("userRole", registrationModel.data?.role ?? '');

    if (Get.isRegistered<LoginController>()) {
      final loginController = Get.find<LoginController>();
      loginController.emailController.clear();
      loginController.passwordController.clear();
      Get.closeAllSnackbars();
      Get.back();
    } else {
      Get.off(
        () => LoginScreen(),
        arguments: {'whichLogin': whichLogin},
      );
    }

    Get.snackbar(
      'Success',
      registrationModel.message ?? 'Registration successful!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  ///Register API
  Future<void> registerApi(
      String name, String mobile, String email, String password) async {
    try {
      String url = AppConstant.baseUrl + AppConstant.registerApi;
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String? whichLogin = prefs.getString('whichLogin');
      debugPrint('Signup - whichLogin: $whichLogin');
      
      String role = '';
      if (whichLogin == '1') {
        role = 'tenant';
      } else {
        role = 'landlord';
      }

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "name": name,
          "mobile": mobile,
          "email": email,
          "password": password,
          "role": role,
        }),
      );

      debugPrint("Register URL: $url");
      debugPrint("Register Response: ${response.body}");

      if (response.statusCode == 201) {
        RegistrationModel registrationModel =
            RegistrationModel.fromJson(jsonDecode(response.body));

        await handleRegisterSuccess(
          registrationModel,
          prefs,
          whichLogin,
        );
      } else {
        final responseData = jsonDecode(response.body);
        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Registration Failed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error registerApi: $e");
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void goToLogin() {
    Get.back();
  }

  @override
  void onClose() {
    debugPrint("SignupController disposed");
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
