import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';

class ProfileNameEditController extends GetxController {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final profile = Get.find<ProfileController>();
    firstNameController.text = profile.firstName.value;
    lastNameController.text = profile.lastName.value;
  }

  void save() {
    final first = firstNameController.text.trim();
    final last = lastNameController.text.trim();

    if (first.isEmpty) {
      Get.snackbar('Error', 'Please enter first name', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (last.isEmpty) {
      Get.snackbar('Error', 'Please enter last name', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    Get.find<ProfileController>().updateName(first, last);
    Get.back();
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    super.onClose();
  }
}
