import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/screens/choose_continue.dart';
import 'package:stay_prime/landlord_flow/dashboard/screen/main_shell_screen.dart';
import 'package:stay_prime/landlord_flow/personal_info/screen/personal_info_screen.dart';
import 'package:stay_prime/socket_service/socket_service.dart';
import 'package:stay_prime/tenant_flow/bottom_nav/screen/tenant_bottom_nav_screen.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static Future<Widget> resolveNextScreen({http.Client? client}) async {
    if (!Get.isRegistered<TenantSessionService>()) {
      await Get.putAsync(() => TenantSessionService().init(), permanent: true);
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (token.isEmpty || !isLoggedIn) {
      return const ChooseContinue();
    }

    String role = '';
    bool isFirstTime = false;
    bool hasActiveSubscription = false;

    final rawUser = prefs.getString('user') ?? '';
    if (rawUser.isNotEmpty) {
      try {
        final decodedUser = jsonDecode(rawUser);
        if (decodedUser is Map<String, dynamic>) {
          role = (decodedUser['role'] ?? '').toString().toLowerCase();
          isFirstTime = decodedUser['isFirstTime'] == true;
          hasActiveSubscription = decodedUser['hasActiveSubscription'] == true;
        }
      } catch (_) {}
    }

    final httpClient = client ?? http.Client();
    final shouldCloseClient = client == null;
    try {
      final response = await httpClient
          .get(
            Uri.parse('${AppConstant.baseUrl}${AppConstant.profile}'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 401) {
        await TenantSessionService.to.clearSession();
        return const ChooseContinue();
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
        if (data is Map<String, dynamic>) {
          await prefs.setString('user', jsonEncode(data));
          role = (data['role'] ?? role).toString().toLowerCase();
          isFirstTime = data['isFirstTime'] == true;
          hasActiveSubscription = data['hasActiveSubscription'] == true;
        }
      }
    } catch (_) {
      // Preserve existing local session on transient network/timeout errors.
    } finally {
      if (shouldCloseClient) {
        httpClient.close();
      }
    }

    if (role == 'tenant') {
      await TenantSessionService.to.setLoggedIn(true);
      await prefs.setString('whichLogin', '1');
      if (hasActiveSubscription) {
        await TenantSessionService.to.activateSubscription('0');
      }
      if (Get.isRegistered<SocketService>()) {
        SocketService.to.connect(token);
      }
      return TenantBottomNavScreen();
    }

    if (role == 'landlord') {
      await prefs.setString('whichLogin', '2');
      if (Get.isRegistered<SocketService>()) {
        SocketService.to.connect(token);
      }
      return isFirstTime ? PersonalInfoScreen() : MainShellScreen();
    }

    return const ChooseContinue();
  }

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    final nextScreen = await SplashScreen.resolveNextScreen();
    if (!mounted) return;
    Get.offAll(() => nextScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: Center(child: SvgPicture.asset(ProjectImages.splash)),
    );
  }
}
