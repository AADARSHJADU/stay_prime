import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/personal_info/controller/personal_info_controller.dart';

class _TestPersonalInfoController extends PersonalInfoController {
  @override
  Future<void> landlordBusinessType() async {}

  @override
  Future<void> checkStripeStatus({
    bool showFeedback = false,
    bool showSuccessSnackbar = true,
  }) async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'Incomplete Stripe status does not mark account connected and blocks submitVerification',
    (WidgetTester tester) async {
      final controller = Get.put<_TestPersonalInfoController>(
        _TestPersonalInfoController(),
      );

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(body: SizedBox.shrink()),
        ),
      );

      // Suppose user tapped Connect and backed out without completing Stripe setup.
      controller.stripeOnboardingInProgress.value = true;
      controller.governmentIdPath.value = '/tmp/id.png';
      controller.proofOfAddressPath.value = '/tmp/address.png';

      // Backend returns HTTP 200 with status: "success" but details_submitted & payouts_enabled false.
      controller.applyStripeStatusPayload(
        {
          'status': 'success',
          'data': {
            'details_submitted': false,
            'payouts_enabled': false,
            'charges_enabled': false,
          },
        },
        showFeedback: true,
        showSuccessSnackbar: false,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));

      expect(controller.isStripeVerified, isFalse);
      expect(controller.isStripeConnected.value, 'false');
      expect(controller.stripeOnboardingInProgress.value, isFalse);

      await controller.submitVerification();
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));

      expect(controller.isVerificationSubmitted.value, isFalse);

      // Partial completion (details_submitted true, payouts_enabled false) still blocks.
      controller.applyStripeStatusPayload(
        {
          'status': 'success',
          'data': {
            'details_submitted': true,
            'payouts_enabled': false,
          },
        },
        showSuccessSnackbar: false,
      );
      expect(controller.isStripeVerified, isFalse);
      expect(controller.isStripeConnected.value, 'false');

      // Full completion verifies account.
      controller.applyStripeStatusPayload(
        {
          'status': 'success',
          'data': {
            'details_submitted': true,
            'payouts_enabled': true,
          },
        },
        showSuccessSnackbar: false,
      );
      expect(controller.isStripeVerified, isTrue);
      expect(controller.isStripeConnected.value, 'success');
      expect(controller.stripeOnboardingInProgress.value, isFalse);
    },
  );
}
