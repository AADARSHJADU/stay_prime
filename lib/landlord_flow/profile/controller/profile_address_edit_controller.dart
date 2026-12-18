import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';

class ProfileAddressEditController extends GetxController {
  final addressController = TextEditingController();
  final townCityController = TextEditingController();
  final postcodeController = TextEditingController();
  final RxString selectedCountry = 'Egypt'.obs;

  static const List<String> countries = [
    'Egypt',
    'United States',
    'United Kingdom',
    'India',
    'United Arab Emirates',
    'Canada',
    'Australia',
    'Germany',
    'France',
    'Other',
  ];

  @override
  void onInit() {
    super.onInit();
    final profile = Get.find<ProfileController>();
    addressController.text = profile.addressLine.value;
    townCityController.text = profile.townCity.value;
    postcodeController.text = profile.postcode.value;
    selectedCountry.value = profile.country.value;
  }

  void save() {
    final line = addressController.text.trim();
    final town = townCityController.text.trim();
    final postcode = postcodeController.text.trim();
    final country = selectedCountry.value;

    if (line.isEmpty) {
      Get.snackbar('Error', 'Please enter address', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (town.isEmpty) {
      Get.snackbar('Error', 'Please enter town/city', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (postcode.isEmpty) {
      Get.snackbar('Error', 'Please enter postcode', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    Get.find<ProfileController>().updateAddress(
      line: line,
      town: town,
      postcodeValue: postcode,
      countryValue: country,
    );
    Get.back();
  }

  @override
  void onClose() {
    addressController.dispose();
    townCityController.dispose();
    postcodeController.dispose();
    super.onClose();
  }
}
