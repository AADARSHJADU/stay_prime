import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:stay_prime/landlord_flow/add_listing/screen/add_listing_property_details_screen.dart';

class AddListingLocationController extends GetxController {
  final addressLine1Controller = TextEditingController();
  final addressLine2Controller = TextEditingController();
  final cityController = TextEditingController();
  final pincodeController = TextEditingController();

  final RxString selectedState = 'Madhya Pradesh'.obs;
  final RxString selectedCountry = 'India'.obs;

  final Rx<LatLng> mapPosition = const LatLng(22.7196, 75.8577).obs;

  static const List<String> states = [
    'Madhya Pradesh',
    'Maharashtra',
    'Delhi',
    'Karnataka',
    'Gujarat',
    'Rajasthan',
  ];

  static const List<String> countries = ['India', 'United States', 'United Kingdom'];

  @override
  void onInit() {
    super.onInit();
    _checkEditMode();
  }

  void _checkEditMode() {
    final args = Get.arguments;
    if (args != null && args['isEdit'] == true) {
      final listingData = args['listingData'];
      
      if (listingData != null) {
        // Pre-populate location fields
        addressLine1Controller.text = listingData['address1'] ?? '';
        addressLine2Controller.text = listingData['address2'] ?? '';
        cityController.text = listingData['city'] ?? '';
        pincodeController.text = listingData['pincode'] ?? '';
        selectedState.value = listingData['state'] ?? 'Madhya Pradesh';
        selectedCountry.value = listingData['country'] ?? 'India';
        
        // Set map position if available
        if (listingData['latitude1'] != null && listingData['longitude1'] != null) {
          final lat = double.tryParse(listingData['latitude1'].toString()) ?? 22.7196;
          final lng = double.tryParse(listingData['longitude1'].toString()) ?? 75.8577;
          mapPosition.value = LatLng(lat, lng);
        }
      }
    }
  }

  void onMapTap(LatLng position) async{
    mapPosition.value = position;
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;

        final address =
            '${place.street},'
            '${place.subLocality},'
            '${place.locality}, '
            '${place.subAdministrativeArea}, '
            '${place.administrativeArea}, '
            '${place.country}';

        debugPrint('Address: $address');

        addressLine1Controller.text = address;
        cityController.text = place.locality ?? '';
        pincodeController.text = place.postalCode ?? '';
      }
    } catch (e) {
      debugPrint('Geocoding Error: $e');
    }
  }

  void onNext() {
    if (addressLine1Controller.text.trim().isEmpty) {
      Get.snackbar('Address', 'Please enter address line 1', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (cityController.text.trim().isEmpty) {
      Get.snackbar('City', 'Please enter city', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (pincodeController.text.trim().isEmpty) {
      Get.snackbar('City', 'Please enter pincode', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    
    // Pass edit mode data to next screen
    Get.to(
      () => AddListingPropertyDetailsScreen(),
      arguments: Get.arguments, // Forward the edit arguments
    );
  }

  @override
  void onClose() {
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    cityController.dispose();
    pincodeController.dispose();
    super.onClose();
  }
}
