import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/listing/model/get_listing_model.dart';
import 'package:stay_prime/landlord_flow/received_bookings/controller/received_bookings_controller.dart';
import 'package:stay_prime/landlord_flow/received_bookings/model/landlord_received_booking_model.dart';
import 'package:stay_prime/landlord_flow/received_bookings/screen/received_bookings_screen.dart';

class _TestReceivedBookingsController extends ReceivedBookingsController {
  @override
  Future<void> refreshBookings() async {}

  @override
  Future<void> fetchSaleEnquiries({bool loadMore = false}) async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  ReceivedBookingItem buildShortStay({
    String bookingId = 'BKG-1',
    String status = 'confirmed',
    String purpose = 'rent',
    String listingStatus = 'approved',
    bool isArchived = false,
    bool isBoosted = false,
  }) {
    return ReceivedBookingItem.fromJson(
      {
        'id': 1,
        'bookingId': bookingId,
        'status': status,
        'createdAt': '2026-12-30T10:00:00.000Z',
        'listing': {
          'listingId': 'LST-1',
          'title': 'Short Stay Studio',
          'address1': '12 Main St',
          'city': 'Douala',
          'purpose': purpose,
          'status': listingStatus,
          'isArchived': isArchived,
          'isActivelyBoosted': isBoosted,
          'rentPrice': 45000,
          'currency': 'XAF',
        },
        'tenant': {
          'id': 10,
          'name': 'Alice Tenant',
          'mobile': '+237600000001',
          'email': 'alice@example.com',
        },
        'payment': {
          'paymentId': 'PAY-123',
          'paymentGateway': 'stripe',
          'status': 'successful',
          'amount': 45000,
        },
      },
      defaultStayType: 'short_stay',
    );
  }

  ReceivedBookingItem buildLongStay({
    String bookingId = 'LSB-1',
    String status = 'pending',
    String purpose = 'rent',
    String listingStatus = 'pending',
    bool isArchived = false,
    bool isBoosted = false,
  }) {
    return ReceivedBookingItem.fromJson(
      {
        'id': 2,
        'bookingId': bookingId,
        'status': status,
        'createdAt': '2026-12-31T10:00:00.000Z',
        'Property': {
          'listingId': 'LST-2',
          'title': 'Long Stay Villa',
          'address1': '88 Ocean Ave',
          'city': 'Yaounde',
          'purpose': purpose,
          'status': listingStatus,
          'isArchived': isArchived,
          'isBoosted': isBoosted,
          'boostExpiresAt': isBoosted ? '2028-01-01T00:00:00.000Z' : null,
          'rentPrice': 150000,
          'currency': 'XAF',
        },
        'User': {
          'id': 20,
          'name': 'Bob Applicant',
          'mobile': '+237600000002',
          'email': 'bob@example.com',
        },
      },
      defaultStayType: 'long_stay',
    );
  }

  test('ReceivedBookingsController filters stayType, purpose, and listing/booking states accurately', () {
    final c = Get.put<_TestReceivedBookingsController>(
      _TestReceivedBookingsController(),
    );

    c.shortStayBookings.assignAll([
      buildShortStay(
        bookingId: 'BKG-ACTIVE-BOOST',
        status: 'confirmed',
        purpose: 'rent',
        listingStatus: 'approved',
        isBoosted: true,
      ),
      buildShortStay(
        bookingId: 'BKG-ARCHIVED',
        status: 'completed',
        purpose: 'rent',
        listingStatus: 'approved',
        isArchived: true,
      ),
    ]);

    c.longStayBookings.assignAll([
      buildLongStay(
        bookingId: 'LSB-PENDING',
        status: 'pending',
        purpose: 'rent',
        listingStatus: 'pending',
      ),
      buildLongStay(
        bookingId: 'LSB-REJECTED-SALE',
        status: 'cancelled',
        purpose: 'sale',
        listingStatus: 'rejected',
      ),
    ]);

    expect(c.filteredBookings.length, 4);
    expect(c.filteredBookings.first.bookingId, 'LSB-PENDING');

    c.selectStayFilter(BookingStayFilter.shortStay);
    expect(c.filteredBookings.map((e) => e.bookingId), ['BKG-ACTIVE-BOOST', 'BKG-ARCHIVED']);

    c.selectStayFilter(BookingStayFilter.longStay);
    expect(c.filteredBookings.map((e) => e.bookingId), ['LSB-PENDING', 'LSB-REJECTED-SALE']);

    c.selectStayFilter(BookingStayFilter.all);

    // Selecting Sale auto-switches booked -> saleEnquiries and updates main dropdown options
    c.selectPurposeFilter(BookingPurposeFilter.sale);
    expect(c.selectedMainFilter.value, ReceivedMainFilter.saleEnquiries);
    expect(
      c.availableMainFilters.map((e) => e.label).toList(),
      ['All Properties', 'Boosted', 'Sale Enquiries', 'Active', 'Pending', 'Rejected', 'Archived'],
    );

    c.selectPurposeFilter(BookingPurposeFilter.all);
    expect(c.selectedMainFilter.value, ReceivedMainFilter.booked);

    c.selectPurposeFilter(BookingPurposeFilter.rent);
    expect(c.filteredBookings.length, 3);
    c.selectPurposeFilter(BookingPurposeFilter.all);

    c.selectStateFilter(BookingStateFilter.active);
    expect(c.filteredBookings.map((e) => e.bookingId), ['BKG-ACTIVE-BOOST']);

    c.selectStateFilter(BookingStateFilter.pending);
    expect(c.filteredBookings.map((e) => e.bookingId), ['LSB-PENDING']);

    c.selectStateFilter(BookingStateFilter.rejected);
    expect(c.filteredBookings.map((e) => e.bookingId), ['LSB-REJECTED-SALE']);

    c.selectStateFilter(BookingStateFilter.archived);
    expect(c.filteredBookings.map((e) => e.bookingId), ['BKG-ARCHIVED']);

    c.selectStateFilter(BookingStateFilter.boosted);
    expect(c.filteredBookings.map((e) => e.bookingId), ['BKG-ACTIVE-BOOST']);

    c.selectStateFilter(BookingStateFilter.all);
    c.markLongStayBookingApprovedLocally('LSB-PENDING');
    expect(
      c.longStayBookings.firstWhere((e) => e.bookingId == 'LSB-PENDING').isApprovedOrCompleted,
      isTrue,
    );
  });

  testWidgets(
    'ReceivedBookingsScreen shows Sale filters, search, sort, sale statuses, card actions, and hides Boost when boosted',
    (WidgetTester tester) async {
      final c = Get.put<ReceivedBookingsController>(
        _TestReceivedBookingsController(),
      );
      c.shortStayBookings.assignAll([buildShortStay(isBoosted: true)]);
      c.longStayBookings.assignAll([buildLongStay(bookingId: 'LSB-99', status: 'pending')]);
      c.propertyListings.assignAll([
        Items(
          id: 101,
          listingId: 'SALE-NOT-BOOSTED',
          title: 'Unboosted Sale Villa',
          city: 'Douala',
          purpose: 'sale',
          salePrice: '250000',
          currency: 'XAF',
          saleStatus: 'for_sale',
          status: 'approved',
          isArchived: false,
          isBooked: false,
          isActivelyBoosted: false,
          isBoosted: false,
          viewsCount: 12,
          favCount: 3,
        ),
        Items(
          id: 102,
          listingId: 'SALE-ALREADY-BOOSTED',
          title: 'Boosted Sale Penthouse',
          city: 'Yaounde',
          purpose: 'sale',
          salePrice: '500000',
          currency: 'XAF',
          saleStatus: 'under_offer',
          status: 'approved',
          isArchived: false,
          isBooked: false,
          isActivelyBoosted: true,
          isBoosted: true,
          viewsCount: 40,
          favCount: 9,
        ),
      ]);

      await tester.pumpWidget(
        GetMaterialApp(
          home: ReceivedBookingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Default Bookings view: Approve Application visible
      expect(find.text('Received Bookings'), findsOneWidget);
      expect(find.text('Approve Application'), findsOneWidget);

      // Tap Sale tab -> defaults to Sale Enquiries
      await tester.tap(find.text('Sale'));
      await tester.pumpAndSettle();
      expect(find.text('Sale Enquiries'), findsOneWidget);

      // Switch main filter to All Properties -> Search, All Sale Statuses, Newest first appear
      c.selectMainFilter(ReceivedMainFilter.all);
      await tester.pumpAndSettle();

      expect(find.text('Search title, city or ID'), findsOneWidget);
      expect(find.text('All Sale Statuses'), findsOneWidget);
      expect(find.text('Newest first'), findsOneWidget);

      // Card buttons: View, Edit, Messages, Archive appear; Boost appears ONLY once (hidden on SALE-ALREADY-BOOSTED)
      expect(find.text('View'), findsNWidgets(2));
      expect(find.text('Edit'), findsNWidgets(2));
      expect(find.text('Messages'), findsNWidgets(2));
      expect(find.text('Archive'), findsNWidgets(2));
      expect(find.text('Boost'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
