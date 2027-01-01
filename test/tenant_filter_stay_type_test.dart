import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/add_listing/model/property_type_model.dart';
import 'package:stay_prime/tenant_flow/dashboard/controller/tenant_home_controller.dart';
import 'package:stay_prime/tenant_flow/filter/controller/tenant_filter_controller.dart';
import 'package:stay_prime/tenant_flow/filter/screen/tenant_filter_screen.dart';

class _SpyTenantHomeController extends TenantHomeController {
  String? lastAppliedStayType;
  int applyCalls = 0;

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> applyFiltersAndFetch({
    String? search,
    String? furnishingStatus,
    String? roomDetails,
    int? bathrooms,
    String? duration,
    String? stayType,
    String? availableFrom,
    int? listingTypeId,
    int? propertyTypeId,
    double? minPrice,
    double? maxPrice,
    List<int>? amenityIds,
    double? locationLate,
    double? locationLong,
    String? address,
  }) async {
    applyCalls++;
    lastAppliedStayType = stayType;
  }

  @override
  Future<void> fetchHomeData() async {}
}

class _TestTenantFilterController extends TenantFilterController {
  @override
  Future<void> tenantListingTypes() async {}

  @override
  Future<void> tenantPropertyType() async {}

  @override
  Future<void> tenantAmenities() async {}

  @override
  Future<void> fetchSaleFilterOptions() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    TenantFilterController.propertyTypesNew.assignAll([
      PropertyTypeDataModel(id: 1, name: 'Apartment'),
    ]);
  });

  tearDown(() {
    TenantFilterController.propertyTypesNew.clear();
    Get.reset();
  });

  testWidgets(
    'TenantFilterScreen shows Stay Type (All, Short Stay, Long Stay) in rent mode, passes stayType to HomeController, and resets cleanly',
    (WidgetTester tester) async {
      final spyHome = Get.put<TenantHomeController>(_SpyTenantHomeController())
          as _SpyTenantHomeController;
      final filterController =
          Get.put<TenantFilterController>(_TestTenantFilterController());

      await tester.pumpWidget(
        GetMaterialApp(
          home: TenantFilterScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll Stay Type into view and check options
      await tester.scrollUntilVisible(
        find.text('Stay Type'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Stay Type'), findsOneWidget);
      expect(find.text('Short Stay'), findsOneWidget);
      expect(find.text('Long Stay'), findsOneWidget);

      // Select Short Stay & Apply
      await tester.tap(find.text('Short Stay'));
      await tester.pumpAndSettle();
      expect(filterController.selectedStayType.value, 'short_stay');

      filterController.applyFilters();
      expect(spyHome.applyCalls, 1);
      expect(spyHome.lastAppliedStayType, 'short_stay');

      // Select Long Stay & Apply
      await tester.tap(find.text('Long Stay'));
      await tester.pumpAndSettle();
      expect(filterController.selectedStayType.value, 'long_stay');

      filterController.applyFilters();
      expect(spyHome.applyCalls, 2);
      expect(spyHome.lastAppliedStayType, 'long_stay');

      // Reset clears selectedStayType
      filterController.resetFilters();
      expect(filterController.selectedStayType.value, isEmpty);

      // Switching to sale mode hides Stay Type
      filterController.purpose.value = 'sale';
      await tester.pumpAndSettle();
      expect(find.text('Stay Type'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
