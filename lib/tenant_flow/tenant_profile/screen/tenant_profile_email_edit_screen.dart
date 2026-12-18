import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_email_edit_controller.dart';
import 'package:stay_prime/landlord_flow/profile/widgets/profile_sub_app_bar.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

import '../controller/tenant_profile_email_edit_controller.dart';

class TenantProfileEmailEditScreen extends StatelessWidget {
  TenantProfileEmailEditScreen({super.key});

  final TenantProfileEmailEditController controller = Get.put(TenantProfileEmailEditController());
  // final ProfileEmailEditController controller = Get.put(ProfileEmailEditController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      // backgroundColor: const Color(0xffF9FAFB),
      appBar: profileSubAppBar('Email Address'),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Email *',
                  style: GoogleFonts.poppins(
                    color: Color(0xff373B51),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColor.textColor),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColor.whiteColor,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: SvgPicture.asset(ProjectImages.Email,width: 20,height: 20,),
                    ),
                    // prefixIcon: Icon(Icons.email_outlined, color: AppColor.greyColor, size: 22),
                    hintText: 'ana@gmail.com',
                    hintStyle: GoogleFonts.poppins(color: AppColor.greyColor, fontSize: 14),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: Color(0xffd4d6dd)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: Color(0xffd4d6dd)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: AppColor.primaryColor, width: 1.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: CommonButton(title: 'Continue', onTap: controller.onContinue),
          ),
        ],
      ),
    );
  }
}
