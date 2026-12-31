import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/bottom_nav/controller/tenant_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/saved_booking/controller/save_booking_list_controller.dart';
import 'package:stay_prime/tenant_flow/saved_booking/model/get_tenant_wishlist_model.dart';
import 'package:stay_prime/tenant_flow/saved_booking/screen/save_booking_list.dart';

class _SpySaveBookingListController extends SaveBookingListController {
  int fetchCount = 0;

  @override
  Future<void> getWishListApi({bool loadMore = false}) async {
    if (Get.isRegistered<TenantSessionService>() &&
        !TenantSessionService.to.isLoggedIn.value) {
      wishlistItemsApi.clear();
      hasNextPage.value = false;
      return;
    }
    fetchCount++;
  }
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
    'SaveBookingListController auto-fetches wishlist on login and bottom4 tab switch, clears on logout',
    () {
      final session = Get.put(TenantSessionService());
      session.isLoggedIn.value = false;

      final spyController = Get.put<SaveBookingListController>(
        _SpySaveBookingListController(),
      ) as _SpySaveBookingListController;
      final bottomController = Get.put(TenantBottomController());

      expect(spyController.fetchCount, 0);

      // Simulate login after guest startup
      session.isLoggedIn.value = true;
      expect(spyController.fetchCount, 1);

      // Simulate switching to Saved tab (bottom4)
      bottomController.changeTab(TenantAccessGuard.savedTabIndex);
      expect(bottomController.currentIndex.value, 3);
      expect(spyController.fetchCount, 2);

      // Simulate logout clears items
      spyController.wishlistItemsApi.add(
        GetTenantWishlist(listingId: 'LST-1', title: 'Test Villa'),
      );
      session.isLoggedIn.value = false;
      expect(spyController.wishlistItemsApi, isEmpty);
    },
  );

  testWidgets(
    'SaveBookingList RefreshIndicator triggers refresh in both empty and short populated states',
    (WidgetTester tester) async {
      final session = Get.put(TenantSessionService());
      session.isLoggedIn.value = true;

      final spyController = Get.put<SaveBookingListController>(
        _SpySaveBookingListController(),
      ) as _SpySaveBookingListController;

      final initialFetches = spyController.fetchCount;

      await tester.pumpWidget(
        GetMaterialApp(
          home: SaveBookingList(),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state pull-to-refresh
      expect(find.text('No saved properties yet'), findsOneWidget);
      await tester.fling(
        find.text('No saved properties yet'),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();
      expect(spyController.fetchCount, initialFetches + 1);

      // Short list (1 item) pull-to-refresh
      spyController.wishlistItemsApi.add(
        GetTenantWishlist(
          listingId: 'LST-2',
          title: 'Modern Studio',
          address1: 'Douala',
          rentPrice: '500',
          rentPriceUnit: 'month',
          bedrooms: 1,
          bathrooms: 1,
        ),
      );
      await tester.pumpAndSettle();

      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();
      expect(spyController.fetchCount, initialFetches + 2);
      expect(tester.takeException(), isNull);
    },
  );
}
