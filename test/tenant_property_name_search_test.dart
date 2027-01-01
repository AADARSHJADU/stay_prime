import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/dashboard/controller/tenant_home_controller.dart';
import 'package:stay_prime/tenant_flow/dashboard/screen/tenant_home_screen.dart';
import 'package:stay_prime/tenant_flow/search/controller/tenant_map_controller.dart';
import 'package:stay_prime/tenant_flow/search/controller/tenant_search_controller.dart';

class _SpyHomeSearchController extends TenantHomeController {
  String? lastRentSearch;
  String? lastBuySearch;
  int homeResetCalls = 0;
  int buyResetCalls = 0;

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> fetchHomeData() async {
    homeResetCalls++;
  }

  @override
  Future<void> fetchBuyHomeData() async {
    buyResetCalls++;
  }

  @override
  Future<void> fetchHomeListings({
    String? search,
    String? furnishingStatus,
    String? roomDetails,
    int? bathrooms,
    String? duration,
    String? stayType,
    String? availableFrom,
    int? listingTypeId,
    int? propertyTypeId,
    bool? isFeatured,
    bool? isTrending,
    double? minPrice,
    double? maxPrice,
    double? locationLate,
    double? locationLong,
    String? address,
  }) async {
    lastRentSearch = search;
  }

  @override
  Future<void> applySaleFiltersAndFetch({
    String? search,
    String? country,
    String? city,
    int? propertyTypeId,
    int? listingTypeId,
    double? minPrice,
    double? maxPrice,
    double? minArea,
    double? maxArea,
    String? bedrooms,
    int? bathrooms,
    String? landUseType,
    String? sort,
  }) async {
    lastBuySearch = search;
  }
}

class _SpyMapSearchController extends TenantMapController {
  int fetchCalls = 0;

  @override
  Future<void> fetchSearchListings() async {
    fetchCalls++;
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
    'TenantHomeController does not search while typing and searches only on submit or clear',
    () async {
      final c = Get.put(_SpyHomeSearchController());

      c.onSearchChanged('O');
      c.onSearchChanged('Oc');
      c.onSearchChanged('Ocean Villa');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(c.lastRentSearch, isNull);
      expect(c.searchKeyword.value, 'Ocean Villa');

      c.submitDashboardSearch('Ocean Villa');
      expect(c.lastRentSearch, 'Ocean Villa');

      c.clearDashboardSearch();
      expect(c.searchController.text, isEmpty);
      expect(c.homeResetCalls, 1);

      c.activeMode.value = 'buy';
      c.onSearchChanged('Palm');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(c.lastBuySearch, isNull);

      c.submitDashboardSearch('Palm Residence');
      expect(c.lastBuySearch, 'Palm Residence');

      c.clearDashboardSearch();
      expect(c.buyResetCalls, 1);
    },
  );

  testWidgets(
    'TenantHomeScreen keeps search bar visible above loader when searching in Rent and Buy modes',
    (WidgetTester tester) async {
      final c = Get.put<TenantHomeController>(
        _SpyHomeSearchController(),
        permanent: true,
      );

      await tester.pumpWidget(GetMaterialApp(home: TenantHomeScreen()));
      await tester.pump();

      c.isLoading.value = true;
      await tester.pump();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Loading properties...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      c.isLoading.value = false;
      c.activeMode.value = 'buy';
      c.isBuyLoading.value = true;
      await tester.pump();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      Get.delete<TenantHomeController>(force: true);
    },
  );

  testWidgets(
    'TenantSearchController preserves property name with comma and TenantMapController preserves & updates search text',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const GetMaterialApp(home: Scaffold(body: SizedBox.shrink())),
      );

      final searchController = Get.put(TenantSearchController());
      searchController.clearDates();
      searchController.destinationController.text = 'Villa, Near Beach';
      searchController.onDestinationChanged('Villa, Near Beach');

      searchController.searchStays();
      await tester.pump();

      expect(Get.arguments['search'], 'Villa, Near Beach');
      expect(Get.arguments['city'], '');
      expect(Get.arguments['state'], '');

      // Now verify TenantMapController preserves searched keyword instead of hardcoded 'Stays'
      final mapController = Get.put(_SpyMapSearchController());
      expect(mapController.searchController.text, 'Villa, Near Beach');
      expect(mapController.fetchCalls, 1);

      mapController.onSearchSubmitted('Balaji Heights');
      expect(mapController.searchKeyword.value, 'Balaji Heights');
      expect(mapController.fetchCalls, 2);

      mapController.clearSearch();
      expect(mapController.searchController.text, isEmpty);
      expect(mapController.fetchCalls, 3);
    },
  );
}
