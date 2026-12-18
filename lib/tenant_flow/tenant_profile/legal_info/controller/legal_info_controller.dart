import 'package:get/get.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/screen/privacy_policy_screen.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/screen/terms_condition_screen.dart';

class LegalInfoController extends GetxController {
  void openPrivacyPolicy() {
    Get.to(() => PrivacyPolicyScreen(),arguments: {
      'whichCall':'policy'
    });
  }

  void openTermsAndCondition() {
    Get.to(() => TermsConditionScreen(),arguments: {
      'whichCall':'termsCondition'
    });
  }
}
