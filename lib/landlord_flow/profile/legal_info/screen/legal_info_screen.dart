import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/controller/legal_info_controller.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/widgets/legal_document_widgets.dart';
import 'package:stay_prime/utils/app_color.dart';

class LegalInfoScreen extends StatelessWidget {
  LegalInfoScreen({super.key});

  final LegalInfoController controller = Get.put(LegalInfoController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      body: Column(
        children: [
          legalBlueHeader('Legal Information'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                _menuCard(
                  label: 'Privacy Policies',
                  onTap: controller.openPrivacyPolicy,
                ),
                const SizedBox(height: 16),
                _menuCard(
                  label: 'Terms & Condition',
                  onTap: controller.openTermsAndCondition,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuCard({required String label, required VoidCallback onTap}) {
    return Material(
      color: AppColor.whiteColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColor.whiteColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black54.withOpacity(0.2),
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
            // border: Border.all(color: const Color(0xffE5E7EB)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: const Color(0xff4B4F63), size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
