import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'Opening ProfileScreen(isViewOnly: true) does not throw Obx build error or overwrite shared profilePicUrl',
    (WidgetTester tester) async {
      final sharedController = Get.put(ProfileController(), permanent: true);
      sharedController.profilePicUrl.value = 'https://example.com/tenant.jpg';

      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Obx(() => Text('pic:${sharedController.profilePicUrl.value}')),
                ElevatedButton(
                  onPressed: () {
                    Get.to(
                      () => const ProfileScreen(
                        isViewOnly: true,
                        landlordId: 42,
                        landlordName: 'John Landlord',
                        landlordPhoto: '',
                        landlordEmail: 'john@example.com',
                        landlordMobile: '+123456789',
                      ),
                    );
                  },
                  child: const Text('View Profile'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('View Profile'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('John Landlord'), findsNWidgets(2));
      expect(find.text('john@example.com'), findsOneWidget);
      expect(find.text('+123456789'), findsOneWidget);
      expect(
        sharedController.profilePicUrl.value,
        'https://example.com/tenant.jpg',
      );
    },
  );
}
