import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/screens/choose_continue.dart';
import 'package:stay_prime/auth/screens/splash_screen.dart';
import 'package:stay_prime/landlord_flow/dashboard/screen/main_shell_screen.dart';
import 'package:stay_prime/tenant_flow/bottom_nav/screen/tenant_bottom_nav_screen.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  test(
    'TenantSessionService.init syncs tenant session from token and clears ghost session when token missing',
    () async {
      SharedPreferences.setMockInitialValues({
        'token': 'valid_jwt',
        'isLoggedIn': true,
        'user': jsonEncode({'id': 1, 'role': 'tenant'}),
      });

      final session = await Get.putAsync(() => TenantSessionService().init());
      expect(session.isLoggedIn.value, isTrue);

      Get.reset();

      SharedPreferences.setMockInitialValues({
        'tenant_logged_in': true,
      });

      final clearedSession =
          await Get.putAsync(() => TenantSessionService().init());
      expect(clearedSession.isLoggedIn.value, isFalse);
    },
  );

  test(
    'SplashScreen.resolveNextScreen restores logged-in tenant on 200 and offline, clears only on 401',
    () async {
      // Case 1: No token -> ChooseContinue
      SharedPreferences.setMockInitialValues({});
      var screen = await SplashScreen.resolveNextScreen(
        client: MockClient((_) async => http.Response('{}', 200)),
      );
      expect(screen, isA<ChooseContinue>());

      Get.reset();

      // Case 2: Valid tenant token + 200 auth/me -> TenantBottomNavScreen
      SharedPreferences.setMockInitialValues({
        'token': 'tenant_jwt',
        'isLoggedIn': true,
        'tenant_logged_in': true,
        'user': jsonEncode({'id': 10, 'role': 'tenant'}),
      });
      screen = await SplashScreen.resolveNextScreen(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'id': 10,
                'role': 'tenant',
                'hasActiveSubscription': true,
              },
            }),
            200,
          ),
        ),
      );
      expect(screen, isA<TenantBottomNavScreen>());
      expect(TenantSessionService.to.isLoggedIn.value, isTrue);
      expect(TenantSessionService.to.hasSubscription.value, isTrue);

      Get.reset();

      // Case 3: Network error / offline -> preserves tenant session
      SharedPreferences.setMockInitialValues({
        'token': 'tenant_jwt',
        'isLoggedIn': true,
        'tenant_logged_in': true,
        'user': jsonEncode({'id': 10, 'role': 'tenant'}),
      });
      screen = await SplashScreen.resolveNextScreen(
        client: MockClient(
          (_) async => throw const SocketException('Offline'),
        ),
      );
      expect(screen, isA<TenantBottomNavScreen>());
      expect(TenantSessionService.to.isLoggedIn.value, isTrue);

      Get.reset();

      // Case 4: 401 Unauthorized -> clears session and goes to ChooseContinue
      SharedPreferences.setMockInitialValues({
        'token': 'expired_jwt',
        'isLoggedIn': true,
        'tenant_logged_in': true,
        'user': jsonEncode({'id': 10, 'role': 'tenant'}),
      });
      screen = await SplashScreen.resolveNextScreen(
        client: MockClient((_) async => http.Response('{"message":"Unauthorized"}', 401)),
      );
      expect(screen, isA<ChooseContinue>());
      expect(TenantSessionService.to.isLoggedIn.value, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('token'), isNull);
      expect(prefs.getBool('isLoggedIn'), isFalse);

      Get.reset();

      // Case 5: Logged-in landlord -> MainShellScreen
      SharedPreferences.setMockInitialValues({
        'token': 'landlord_jwt',
        'isLoggedIn': true,
        'user': jsonEncode({'id': 20, 'role': 'landlord', 'isFirstTime': false}),
      });
      screen = await SplashScreen.resolveNextScreen(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'success': true,
              'data': {'id': 20, 'role': 'landlord', 'isFirstTime': false},
            }),
            200,
          ),
        ),
      );
      expect(screen, isA<MainShellScreen>());
    },
  );
}
