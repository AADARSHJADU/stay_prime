import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/property/controller/tenant_property_detail_controller.dart';
import 'package:stay_prime/tenant_flow/property/model/tenant_listing_detail_model.dart';
import 'package:stay_prime/tenant_flow/property/screen/tenant_property_detail_screen.dart';

class _TestTenantPropertyDetailController
    extends TenantPropertyDetailController {
  @override
  // ignore: must_call_super
  void onInit() {
    propertyId = 'LST-1';
    title = 'Sample Property';
    price = 'XAF 85';
    address = 'Indore, India';
    rating = '0';
    reviewCount = 0;
    beds = '2 BHK';
    baths = '3 Bath';
    sqft = '120 Sqft';
    furnished = 'Furnished';
    imageAsset = '';
  }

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

  TenantListingDetailDataModel buildDetail(List<String> urls) {
    return TenantListingDetailDataModel(
      id: 1,
      listingId: 'LST-1',
      title: 'Sample Property',
      address1: '10 Main Road',
      city: 'Indore',
      purpose: 'rent',
      rentPrice: '85',
      rentPriceUnit: 'per_month',
      roomDetails: '2 BHK',
      bathrooms: 3,
      propertyArea: '120',
      propertyUnit: 'sq ft',
      furnishingStatus: 'furnished',
      reviewsCount: 0,
      amenities: const [],
      owner: Owner(
        id: 1,
        name: 'Host',
      ),
      images: urls
          .map((u) => Images(imageUrl: u, isMain: u == urls.first))
          .toList(),
    );
  }

  testWidgets(
    'Single image renders 1 network thumbnail + 2 image_not_supported_outlined slots; 3 images renders 3 thumbnails',
    (WidgetTester tester) async {
      Get.put(TenantSessionService());
      final c = Get.put<TenantPropertyDetailController>(
        _TestTenantPropertyDetailController(),
      );

      final singleDetail = buildDetail(['/uploads/one.jpg']);
      c.listingDetail.value = singleDetail;
      c.imageUrls.assignAll(['/uploads/one.jpg']);

      await tester.pumpWidget(
        GetMaterialApp(home: TenantPropertyDetailScreen()),
      );
      await tester.pump();

      // In thumbnail strip: 1 network thumbnail + 2 image_not_supported_outlined placeholder slots
      final strip = find.byKey(const ValueKey('detail_thumbnail_strip'));
      expect(
        find.byKey(const ValueKey('thumbnail_placeholder_1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('thumbnail_placeholder_2')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('thumbnail_placeholder_1')),
          matching: find.byIcon(Icons.image_not_supported_outlined),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: strip, matching: find.byType(Image)),
        findsOneWidget,
      );

      // Updating to 3 images removes placeholder slots
      final multiUrls = ['/uploads/1.jpg', '/uploads/2.jpg', '/uploads/3.jpg'];
      c.listingDetail.value = buildDetail(multiUrls);
      c.imageUrls.assignAll(multiUrls);
      await tester.pump();

      expect(
        find.byKey(const ValueKey('thumbnail_placeholder_1')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('thumbnail_placeholder_2')),
        findsNothing,
      );
      expect(
        find.descendant(of: strip, matching: find.byType(Image)),
        findsNWidgets(3),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
