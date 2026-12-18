import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_controller.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_personal_info_controller.dart';
import 'package:stay_prime/landlord_flow/profile/widgets/profile_sub_app_bar.dart';
import 'package:stay_prime/tenant_flow/tenant_profile/screen/tenant_profile_email_edit_screen.dart';
import 'package:stay_prime/utils/app_color.dart';

import '../../../landlord_flow/profile/screen/profile_email_edit_screen.dart';

class TenantProfilePersonalInfoScreen extends StatelessWidget {
  TenantProfilePersonalInfoScreen({super.key});

  final ProfilePersonalInfoController controller = Get.put(ProfilePersonalInfoController());

  @override
  Widget build(BuildContext context) {
    final profile = Get.find<ProfileController>();
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: profileSubAppBar('Personal Info'),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _infoCard(
              label: 'Name',
              value: profile.fullNameForInfo,
              onTap: controller.openNameEdit,
            ),
            const SizedBox(height: 12),
            _infoCard(
              label: 'Email address',
              value: profile.email.value,
              onTap:  (){
                Get.to(() => TenantProfileEmailEditScreen());
              },
              // onTap: controller.openEmailEdit,
            ),
            const SizedBox(height: 12),
            _infoCard(
              label: 'Phone Number',
              value: profile.phone.value,
              onTap: controller.openPhoneEdit,
            ),
            const SizedBox(height: 12),
            _infoCard(
              label: 'Address',
              value: profile.displayAddress,
              onTap: controller.openAddressEdit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColor.whiteColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.circular(8),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        color: const Color(0xff535669),
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Color(0xff4B4F63), size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
