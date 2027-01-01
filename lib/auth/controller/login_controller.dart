import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/screens/forgot_password.dart';
import 'package:stay_prime/auth/screens/signup_screen.dart';
import '../../common/notification_service.dart';
import '../../landlord_flow/dashboard/screen/main_shell_screen.dart';
import '../../landlord_flow/personal_info/screen/personal_info_screen.dart';
import '../../socket_service/socket_service.dart';
import '../../tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';
import '../../tenant_flow/bottom_nav/screen/tenant_bottom_nav_screen.dart';
import '../../tenant_flow/core/tenant_access_guard.dart';
import '../../tenant_flow/core/tenant_session_service.dart';
import '../../utils/app_constant.dart';
import '../model/login_model.dart';

class LoginController extends GetxController {
  // Text editing controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Observable variables
  RxString selectLogin = '0'.obs;
  RxBool isPasswordVisible = false.obs;
  RxBool isLoading = false.obs;



  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();

    final arguments = Get.arguments ?? {};

    final String whichLogin = arguments['whichLogin'] ?? '';
    print('whichLogin===$whichLogin');
    getLogin(whichLogin);
  }

void getLogin(String whichLogin)async{
  SharedPreferences prefs =
      await SharedPreferences.getInstance();

  await prefs.setString('whichLogin', whichLogin,);
  print('login==${prefs.getString('whichLogin',)}');
}

  // Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // Login function
  Future<void> login() async {

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    // Email Empty Check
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

    // Email Format Check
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

    // Password Empty Check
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

    // Password Length Check
    if (password.length < 3) {
      Get.snackbar(
        'Error',
        'Password must be at least 3 characters',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    await loginApi(email, password);
    isLoading.value = false;
  }

  // Social login functions
  void loginWithGoogle() {
    Get.snackbar(
      'Google Login',
      'Google login clicked',
      snackPosition: SnackPosition.BOTTOM,
    );
    // Add Google login logic here
  }

  void loginWithApple() {
    Get.snackbar(
      'Apple Login',
      'Apple login clicked',
      snackPosition: SnackPosition.BOTTOM,
    );
    // Add Apple login logic here
  }

  void loginWithFacebook() {
    Get.snackbar(
      'Facebook Login',
      'Facebook login clicked',
      snackPosition: SnackPosition.BOTTOM,
    );
    // Add Facebook login logic here
  }

  void forgotPassword() async{
    SharedPreferences prefs =
        await SharedPreferences.getInstance();
    String? whichLogin = prefs.getString('whichLogin') ;
    // Navigate based on API response role, not SharedPreferences
    debugPrint('whichLogin==$whichLogin');
    Get.to(() => ForgotPassword());
  }

  // Create account
  void createAccount() {
    Get.to(() => SignupScreen());
    // Navigate to signup screen
  }

  @override
  void onClose() {
    print("LoginController disposed");
    // emailController.dispose();
    // passwordController.dispose();
    super.onClose();
  }

  ///api

  Future<void> loginApi(String email, String password) async {
    try {
      String url = AppConstant.baseUrl + AppConstant.loginApi;

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      debugPrint("Login URL: $url");
      debugPrint("Login Response: ${response.body}");

      if (response.statusCode == 200) {
        LoginModel loginModel =
        LoginModel.fromJson(jsonDecode(response.body));

        SharedPreferences prefs =
        await SharedPreferences.getInstance();

        // Get role from API response
        String? userRole = loginModel.data?.user?.role;
        bool? isFirstLogin = loginModel.data?.user?.isFirstTime;

        debugPrint("isFirstLogin => $isFirstLogin");
        debugPrint("Token => ${loginModel.data?.token}");
        debugPrint("User Name => ${loginModel.data?.user?.name}");
        debugPrint("User Role from API => $userRole");
        String? whichLogin = prefs.getString('whichLogin');
        // Navigate based on API response role, not SharedPreferences
        debugPrint('whichLogin==$whichLogin');
// Tenant selected but landlord account
        if (whichLogin == '1' && userRole == 'landlord') {
          Get.snackbar(
            'Wrong Account Type',
            'This account is registered as a Landlord. Please login as Landlord.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

// Landlord selected but tenant account
        if (whichLogin == '2' && userRole == 'tenant') {
          Get.snackbar(
            'Wrong Account Type',
            'This account is registered as a Tenant. Please login as Tenant.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

        // Save Token
        await prefs.setString("token", loginModel.data?.token ?? "");

        // Save User Data
        await prefs.setString("user", jsonEncode(loginModel.data?.user?.toJson()));

        // Save Login Status
        await prefs.setBool("isLoggedIn", true);
        if (Get.isRegistered<SocketService>() &&
            (loginModel.data?.token ?? "").isNotEmpty) {
          await SocketService.to.connect(loginModel.data!.token.toString());
        }
        await sendFcmToken();
        // if (whichLogin == '1') {
        if (userRole == 'tenant') {
          debugPrint('Navigating to Tenant Flow');

          // Set tenant session
          final session = TenantSessionService.to;
          await session.setLoggedIn(true);

          // Navigate to tenant dashboard
          Get.closeAllSnackbars();
          if (session.hasPendingAction) {
            if (Get.key.currentState?.canPop() ?? false) {
              Get.back();
            //   Get.snackbar(
            //     'Error',
            //     "Email is already registered as tenant",
            //     snackPosition: SnackPosition.BOTTOM,
            //     backgroundColor: Colors.red,
            //     colorText: Colors.white,
            //   );
            }

            // if (Get.isRegistered<BookingBottomController>()) {
            //   Get.delete<BookingBottomController>();
            // }
            await TenantAccessGuard.resumePendingAction();
          } else if (Get.key.currentState?.canPop() ?? false) {
            Get.back();
            // Get.offAll(() => TenantBottomNavScreen());
          } else {
            Get.offAll(() => TenantBottomNavScreen());
          }
        } else if (whichLogin != '1') {
          debugPrint('Navigating to Landlord Flow');
          if(isFirstLogin!){
            Get.to(() => PersonalInfoScreen());
          }else{
            Get.offAll(() => MainShellScreen());
          }
        } else {
          // Default fallback based on whichLogin if role is not recognized
          String? whichLogin = prefs.getString('whichLogin');
          debugPrint('Role not recognized, using whichLogin: $whichLogin');

          if (whichLogin == '1' || userRole == 'tenant' ) {
            final session = TenantSessionService.to;
            await session.setLoggedIn(true);
            Get.offAll(() => TenantBottomNavScreen());
          } else {
            if(isFirstLogin!){
              Get.to(() => PersonalInfoScreen());
            }else{
              Get.offAll(() => MainShellScreen());
            }
            // Get.to(() => PersonalInfoScreen());
            // Get.offAll(() => MainShellScreen());
          }
        }

        // Get.snackbar(
        //   'Success',
        //   'Login successful!',
        //   snackPosition: SnackPosition.BOTTOM,
        //   backgroundColor: Colors.green,
        //   colorText: Colors.white,
        // );

      } else {
        final responseData = jsonDecode(response.body);

        Get.snackbar(
          'Error',
          responseData['message'] ?? 'Login Failed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("Error loginApi: $e");
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> sendFcmToken() async {
    debugPrint('sendFcmToken');
    try {
      final notificationService = NotificationService.to;
      // FCM Token
      String? fcmToken = notificationService.fcmToken;

      fcmToken ??= await FirebaseMessaging.instance.getToken();
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";
      if (fcmToken == null || fcmToken.isEmpty) {
        debugPrint("❌ FCM Token not found");
        return;
      }

      // Device ID
      final String deviceId = await notificationService.getDeviceId();
      final String url =AppConstant.baseUrl + AppConstant.fcmToken;

      final Map<String, dynamic> body = {
        "token": fcmToken,
        "deviceType": notificationService.deviceType, // android / ios
        "deviceId": deviceId,
      };

      debugPrint("url => $url");
      debugPrint("FCM Body => ${jsonEncode(body)}");

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("✅ FCM Token sent successfully");
        debugPrint(response.body);
      } else {
        debugPrint("❌ Failed to send FCM Token");
        debugPrint("Status Code: ${response.statusCode}");
        debugPrint(response.body);
      }
    } catch (e) {
      debugPrint("❌ sendFcmToken Error: $e");
    }
  }

}