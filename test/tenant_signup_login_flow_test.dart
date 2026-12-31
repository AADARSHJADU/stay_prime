import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/controller/login_controller.dart';
import 'package:stay_prime/auth/controller/signup_controller.dart';
import 'package:stay_prime/auth/model/registration_model.dart';
import 'package:stay_prime/auth/screens/login_screen.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'whichLogin': '1'});
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'Creating account returns to the single existing LoginScreen so first login pops cleanly back to Tenant screen',
    (WidgetTester tester) async {
      final session = Get.put(TenantSessionService());
      session.isLoggedIn.value = false;

      bool loginCompletedOnFirstTry = false;

      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  await Get.to(
                    () => const LoginScreen(),
                    arguments: {'whichLogin': '1'},
                  );
                  loginCompletedOnFirstTry = session.isLoggedIn.value;
                },
                child: const Text('Open Login'),
              ),
            ),
          ),
        ),
      );

      // 1. Open LoginScreen #1 from Tenant flow
      await tester.tap(find.text('Open Login'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      final loginController = Get.find<LoginController>();
      loginController.emailController.text = 'old@example.com';
      loginController.passwordController.text = 'oldpass';

      // 2. Tap Create an Account -> opens SignupScreen
      await tester.ensureVisible(find.text('Create an Account'));
      await tester.tap(find.text('Create an Account'));
      await tester.pumpAndSettle();

      final signupController = Get.find<SignupController>();
      final prefs = await SharedPreferences.getInstance();

      // 3. Complete account registration -> pops back to the same LoginScreen #1
      await signupController.handleRegisterSuccess(
        RegistrationModel(
          success: true,
          message: 'Registration successful!',
          data: Data(
            id: 99,
            name: 'New Tenant',
            email: 'tenant@example.com',
            role: 'tenant',
          ),
        ),
        prefs,
        '1',
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));

      // Verify no duplicate LoginScreen is stacked & prefs.isLoggedIn wasn't falsely set before login
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(prefs.getBool('isLoggedIn'), isNot(true));
      expect(loginController.emailController.text, isEmpty);
      expect(loginController.passwordController.text, isEmpty);

      // 4. First login succeeds and immediately returns to Tenant screen (not another empty LoginScreen)
      await session.setLoggedIn(true);
      Get.closeAllSnackbars();
      Get.back();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Open Login'), findsOneWidget);
      expect(loginCompletedOnFirstTry, isTrue);
    },
  );
}
