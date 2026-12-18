import 'package:get/get.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_address_edit_screen.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_email_edit_screen.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_name_edit_screen.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_phone_edit_screen.dart';

class ProfilePersonalInfoController extends GetxController {
  ProfileController get profile => Get.find<ProfileController>();

  void openNameEdit() {
    Get.to(() => ProfileNameEditScreen());
  }

  void openEmailEdit() {
    Get.to(() => ProfileEmailEditScreen());
  }

  void openPhoneEdit() {
    Get.to(() => ProfilePhoneEditScreen());
  }

  void openAddressEdit() {
    Get.to(() => ProfileAddressEditScreen());
  }
}
