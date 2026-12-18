import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';

class ProfilePhoneEditController extends GetxController {
  final phoneController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    phoneController.text = Get.find<ProfileController>().phone.value;
  }

  void save() {
    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      Get.snackbar('Error', 'Please enter phone number', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (phone.length < 8) {
      Get.snackbar('Error', 'Please enter a valid phone number', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    Get.find<ProfileController>().updatePhone(phone);
    Get.back();
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
