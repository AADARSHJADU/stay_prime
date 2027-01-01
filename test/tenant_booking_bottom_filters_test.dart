import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/booking/controller/tenant_booking_confirmed_controller.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/model/get_tenant_booking_model.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/screen/booking_bottom.dart';
import 'package:stay_prime/tenant_flow/bottom_nav/controller/tenant_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';

class _SpyBookingBottomController extends BookingBottomController {
  final List<String> fetchedUrls = [];

  @override
  Future<void> getTenantBookings({
    bool loadMore = false,
    bool forceRefresh = false,
  }) async {
    fetchedUrls.add(buildBookingsUrl(1));
  }
}

class _TestConfirmedController extends TenantBookingConfirmedController {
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

  Items buildBooking({
    required String bookingId,
    required String status,
    String stayType = 'long_stay',
    String? invoicePaymentId,
  }) {
    return Items.fromJson({
      'id': bookingId.hashCode,
      'bookingId': bookingId,
      'status': status,
      'stayType': stayType,
      'createdAt': '2026-12-30T10:00:00.000Z',
      'invoicePaymentId': invoicePaymentId,
      'listing': {
        'id': 1,
        'listingId': 'LST-1',
        'title': 'Booking $bookingId',
        'address1': '10 Ocean Rd',
        'city': 'Douala',
        'rentPrice': 75000,
        'rentPriceUnit': 'per_month',
        'stayType': stayType,
        'images': [],
      },
    });
  }

  test(
    'BookingBottomController builds stayType URLs and filters All Status, Applied/Pending, Confirmed, Completed, Cancelled',
    () {
      final session = Get.put(TenantSessionService());
      session.isLoggedIn.value = true;

      final c = Get.put<_SpyBookingBottomController>(
        _SpyBookingBottomController(),
      );

      // Default is Long Stay
      expect(c.selectedStayType.value, TenantStayTypeFilter.longStay);
      expect(c.fetchedUrls.last, contains('stayType=long_stay'));

      // Switching to Short Stay hits stayType=short_stay
      c.selectStayType(TenantStayTypeFilter.shortStay);
      expect(c.selectedStayType.value, TenantStayTypeFilter.shortStay);
      expect(c.fetchedUrls.last, contains('stayType=short_stay'));

      c.getTenantBooking.assignAll([
        buildBooking(bookingId: 'BK-APPLIED', status: 'applied'),
        buildBooking(bookingId: 'BK-PENDING', status: 'pending'),
        buildBooking(bookingId: 'BK-CONFIRMED', status: 'confirmed'),
        buildBooking(bookingId: 'BK-COMPLETED', status: 'completed'),
        buildBooking(bookingId: 'BK-CANCELLED', status: 'cancelled'),
      ]);

      expect(c.filteredBookings.length, 5);

      c.selectStatusFilter(TenantBookingStatusFilter.appliedPending);
      expect(
        c.filteredBookings.map((e) => e.bookingId),
        ['BK-APPLIED', 'BK-PENDING'],
      );

      c.selectStatusFilter(TenantBookingStatusFilter.confirmed);
      expect(c.filteredBookings.map((e) => e.bookingId), ['BK-CONFIRMED']);

      c.selectStatusFilter(TenantBookingStatusFilter.completed);
      expect(c.filteredBookings.map((e) => e.bookingId), ['BK-COMPLETED']);

      c.selectStatusFilter(TenantBookingStatusFilter.cancelled);
      expect(c.filteredBookings.map((e) => e.bookingId), ['BK-CANCELLED']);
    },
  );

  testWidgets(
    'BookingBottom renders Stay Type and Status filters and gates Add Review by status',
    (WidgetTester tester) async {
      final session = Get.put(TenantSessionService());
      session.isLoggedIn.value = true;

      final c = Get.put<BookingBottomController>(_SpyBookingBottomController());
      c.getTenantBooking.assignAll([
        buildBooking(
          bookingId: 'LSB-1',
          status: 'pending',
          stayType: 'long_stay',
        ),
        buildBooking(
          bookingId: 'LSB-2',
          status: 'confirmed',
          stayType: 'long_stay',
          invoicePaymentId: 'PAY-1',
        ),
      ]);

      await tester.pumpWidget(
        GetMaterialApp(home: BookingBottom()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Long Stay'), findsNWidgets(5)); // tab + 2 badges + 2 stay type columns
      expect(find.text('Short Stay'), findsOneWidget);
      expect(find.text('All Status'), findsOneWidget);
      expect(find.text('Applied / Pending'), findsOneWidget);
      expect(find.text('Confirmed'), findsNWidgets(2)); // pill + badge
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);

      // Only confirmed booking has Add Review
      expect(find.text('Add Review'), findsOneWidget);
      expect(find.text('Invoice'), findsOneWidget);

      // Filter by Applied / Pending hides confirmed booking
      await tester.tap(find.text('Applied / Pending'));
      await tester.pumpAndSettle();
      expect(find.text('Pending Approval'), findsOneWidget);
      expect(find.text('Add Review'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Short stay confirmation viewMyBookings auto-selects Short Stay tab on BookingBottom',
    (WidgetTester tester) async {
      final session = Get.put(TenantSessionService());
      session.isLoggedIn.value = true;

      final spyBookings = Get.put<BookingBottomController>(
        _SpyBookingBottomController(),
      ) as _SpyBookingBottomController;
      Get.put(TenantBottomController());

      expect(spyBookings.selectedStayType.value, TenantStayTypeFilter.longStay);

      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: ElevatedButton(
              onPressed: () {
                Get.to(
                  () => Scaffold(
                    body: Builder(
                      builder: (context) {
                        final confirmed = Get.put(_TestConfirmedController());
                        return ElevatedButton(
                          onPressed: confirmed.viewMyBookings,
                          child: const Text('View My Bookings'),
                        );
                      },
                    ),
                  ),
                  arguments: {
                    'bookingId': 'BKG-SHORT-1',
                    'listingId': 'LST-99',
                    'stayType': 'short_stay',
                  },
                );
              },
              child: const Text('Open Confirmed'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Confirmed'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('View My Bookings'));
      await tester.pumpAndSettle();

      expect(spyBookings.selectedStayType.value, TenantStayTypeFilter.shortStay);
      expect(spyBookings.fetchedUrls.last, contains('stayType=short_stay'));
    },
  );
}
