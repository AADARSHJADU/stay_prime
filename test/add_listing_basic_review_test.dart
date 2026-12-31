import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_basic_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_property_details_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_review_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_submitted_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/model/listing_type_model.dart';
import 'package:stay_prime/landlord_flow/add_listing/model/property_type_model.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_property_details_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    Get.reset();
  });

  test('Default auto-selection populates both ID and name for Review screen', () {
    final basic = Get.put(AddListingBasicController());
    final review = Get.put(AddListingReviewController());

    basic.propertyTypes.assignAll([
      PropertyTypeDataModel(id: 1, name: 'Apartment'),
      PropertyTypeDataModel(id: 2, name: 'Villa'),
    ]);
    basic.listingTypes.assignAll([
      ListingTypeDataModel(id: 10, name: 'Entire Place'),
      ListingTypeDataModel(id: 11, name: 'Private Room'),
    ]);

    basic.syncPropertyTypeSelection();
    basic.syncListingTypeSelection();

    expect(basic.selectedPropertyTypeId.value, 1);
    expect(basic.selectedPropertyTypeName.value, 'Apartment');
    expect(review.propertyTypeLabel, 'Apartment');

    expect(basic.selectedListingTypeId.value, 10);
    expect(basic.selectedListingTypeName.value, 'Entire Place');
    expect(review.listingTypeLabel, 'Entire Place');
  });

  test('Manual selection and ID-only fallback both resolve exact type names', () {
    final basic = Get.put(AddListingBasicController());
    final review = Get.put(AddListingReviewController());

    basic.propertyTypes.assignAll([
      PropertyTypeDataModel(id: 1, name: 'Apartment'),
      PropertyTypeDataModel(id: 2, name: 'House'),
    ]);
    basic.listingTypes.assignAll([
      ListingTypeDataModel(id: 10, name: 'Entire Place'),
      ListingTypeDataModel(id: 11, name: 'Shared Room'),
    ]);

    // Case 1: Only IDs set (e.g. async race / edit prefill before list loads)
    basic.selectedPropertyTypeId.value = 2;
    basic.selectedListingTypeId.value = 11;
    expect(review.propertyTypeLabel, 'House');
    expect(review.listingTypeLabel, 'Shared Room');

    // Does not overwrite existing ID when list finishes loading later
    basic.syncPropertyTypeSelection();
    basic.syncListingTypeSelection();
    expect(basic.selectedPropertyTypeId.value, 2);
    expect(basic.selectedPropertyTypeName.value, 'House');
    expect(basic.selectedListingTypeId.value, 11);
    expect(basic.selectedListingTypeName.value, 'Shared Room');

    // Case 2: Manual tap selection (including null-safe name)
    basic.selectPropertyType(1, 'Apartment');
    basic.selectListingType(10, 'Entire Place');
    expect(review.propertyTypeLabel, 'Apartment');
    expect(review.listingTypeLabel, 'Entire Place');
  });

  testWidgets(
    'AddListingPropertyDetailsScreen builds cleanly on 1st and 2nd listing without GetX Obx error',
    (WidgetTester tester) async {
      // Simulate 1st listing with AddListingBasicController missing/cleared
      await tester.pumpWidget(
        GetMaterialApp(home: AddListingPropertyDetailsScreen()),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Clear and simulate 2nd listing with Sale toggled
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      AddListingSubmittedController.clearListingFlowControllers();
      final basic2 = Get.put(AddListingBasicController());
      basic2.selectPurpose('sale');

      await tester.pumpWidget(
        GetMaterialApp(home: AddListingPropertyDetailsScreen()),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Sale Price'), findsOneWidget);

      // Toggle back to Rent
      basic2.selectPurpose('rent');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Rent Price'), findsOneWidget);
      expect(Get.find<AddListingPropertyDetailsController>().isSale, isFalse);
    },
  );
}
