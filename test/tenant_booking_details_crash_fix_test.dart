import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/booking/model/get_tenant_booking_detail_model.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/tenant_booking_details_controller.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/model/get_tenant_booking_model.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/screen/tenant_booking_details_screen.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/widgets/tenant_booking_summary_card.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';

class _TestBookingBottomController extends BookingBottomController {
  @override
  Future<void> getTenantBookings({
    bool loadMore = false,
    bool forceRefresh = false,
  }) async {}
}

class _TestBookingDetailsController extends TenantBookingDetailsController {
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

  test(
    'BookingBottomController stayTypeLabel and availableFromLabel fall back cleanly when listing fields are missing',
    () {
      final session = Get.put(TenantSessionService());
      session.isLoggedIn.value = true;
      final c = Get.put(_TestBookingBottomController());

      // Active tab = longStay, listing.stayType & listing.availableFrom missing
      final longItem = Items.fromJson({
        'id': 1,
        'bookingId': 'LSB-101',
        'status': 'pending',
        'createdAt': '2026-12-30T10:00:00.000Z',
        'listing': {
          'listingId': 'LST-101',
          'title': 'Apt 1',
          'rentPrice': 50000,
        },
      });
      expect(c.stayTypeLabel(longItem), 'Long Stay');
      expect(c.availableFromLabel(longItem), '30 Dec 2026');

      // Switch to shortStay
      c.selectStayType(TenantStayTypeFilter.shortStay);
      final shortItem = Items.fromJson({
        'id': 2,
        'bookingId': 'BKG-102',
        'status': 'confirmed',
        'createdAt': '2026-12-31T10:00:00.000Z',
        'listing': {
          'listingId': 'LST-102',
          'title': 'Studio 2',
          'rentPrice': 25000,
        },
      });
      expect(c.stayTypeLabel(shortItem), 'Short Stay');
      expect(c.availableFromLabel(shortItem), '31 Dec 2026');
    },
  );

  testWidgets(
    'TenantBookingSummaryCard and TenantBookingDetailsScreen render without RangeError when images empty and fields null',
    (WidgetTester tester) async {
      final detail = GetTenantBookingDetailDataModel(
        listingId: 'LST-EMPTY',
        title: 'No Image Studio',
        address1: '10 Beach Road',
        images: const [],
        availableFrom: null,
        owner: null,
        securityDeposit: null,
        rentPrice: null,
      );

      final booking = TenantBookingArgs.fromMap({
        'listingId': 'LST-EMPTY',
        'bookingId': 'BKG-EMPTY',
        'title': 'No Image Studio',
        'address': '10 Beach Road',
        'moveInDate': '',
      });

      final detailsController = Get.put<TenantBookingDetailsController>(
        _TestBookingDetailsController(),
      );
      detailsController.listingDetail.value = detail;

      await tester.pumpWidget(
        GetMaterialApp(
          home: Column(
            children: [
              TenantBookingSummaryCard(
                booking: booking,
                listingDetail: detail,
                showMoveIn: true,
                showBookingId: true,
              ),
              Expanded(child: TenantBookingDetailsScreen()),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.image_not_supported), findsNWidgets(2));
      expect(find.text('No Image Studio'), findsNWidgets(2));
      expect(find.text('Move-in: Immediate'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Steve Austin'), 200);
      expect(find.text('Steve Austin'), findsOneWidget);
    },
  );
}
