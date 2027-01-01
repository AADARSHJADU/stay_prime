import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/booking/controller/tenant_booking_confirmed_controller.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/bottom_nav/controller/tenant_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';

class _SpyBookingBottomController extends BookingBottomController {
  int fetchCount = 0;

  @override
  Future<void> getTenantBookings({
    bool loadMore = false,
    bool forceRefresh = false,
  }) async {
    fetchCount++;
  }
}

class _TestTenantBookingConfirmedController
    extends TenantBookingConfirmedController {
  @override
  Future<void> fetchListingDetail(String listingId) async {}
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
    'viewMyBookings switches to bottom2 Bookings tab, refreshes bookings, and pops confirmation route; back returns to Home tab',
    (WidgetTester tester) async {
      final session = Get.put(TenantSessionService());
      session.isLoggedIn.value = true;

      final spyBookings = Get.put<BookingBottomController>(
        _SpyBookingBottomController(),
      ) as _SpyBookingBottomController;
      final bottomController = Get.put(TenantBottomController());
      final initialFetches = spyBookings.fetchCount;

      await tester.pumpWidget(
        GetMaterialApp(
          home: Obx(() {
            final currentIndex = bottomController.currentIndex.value;
            return PopScope(
              canPop: currentIndex == 0,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && currentIndex != 0) {
                  bottomController.changeTab(0);
                }
              },
              child: Scaffold(
                body: Text('tab:$currentIndex'),
                floatingActionButton: ElevatedButton(
                  onPressed: () {
                    final confirmedController = Get.put(
                      _TestTenantBookingConfirmedController(),
                    );
                    Get.to(
                      () => Scaffold(
                        body: ElevatedButton(
                          onPressed: confirmedController.viewMyBookings,
                          child: const Text('View My Bookings'),
                        ),
                      ),
                    );
                  },
                  child: const Text('Confirm Booking'),
                ),
              ),
            );
          }),
        ),
      );

      expect(find.text('tab:0'), findsOneWidget);

      await tester.tap(find.text('Confirm Booking'));
      await tester.pumpAndSettle();
      expect(find.text('View My Bookings'), findsOneWidget);

      await tester.tap(find.text('View My Bookings'));
      await tester.pumpAndSettle();

      expect(
        bottomController.currentIndex.value,
        TenantAccessGuard.bookingTabIndex,
      );
      expect(find.text('tab:1'), findsOneWidget);
      expect(find.text('View My Bookings'), findsNothing);
      expect(spyBookings.fetchCount, initialFetches + 1);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(bottomController.currentIndex.value, 0);
      expect(find.text('tab:0'), findsOneWidget);
      expect(find.text('View My Bookings'), findsNothing);
    },
  );
}
