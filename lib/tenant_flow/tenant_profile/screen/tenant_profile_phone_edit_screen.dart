import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_phone_edit_controller.dart';
import 'package:stay_prime/landlord_flow/profile/widgets/profile_sub_app_bar.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';

class TenantProfilePhoneEditScreen extends StatelessWidget {
  TenantProfilePhoneEditScreen({super.key});

  final ProfilePhoneEditController controller = Get.put(ProfilePhoneEditController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      // backgroundColor: const Color(0xffF9FAFB),
      appBar: profileSubAppBar('Phone Number'),
      body: Column(
        children: [
          SizedBox(height: 15,),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Phone Number *',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor ,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]'))],
                  style: GoogleFonts.poppins(fontSize: 14, color:Color(0xff9C9FAF)),
                  decoration: _inputDecoration(hint: '607 123 4321'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: CommonButton(title: 'Save', onTap: controller.save),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: Color(0xff9C9FAF), fontSize: 14),
      filled: true,
      fillColor: AppColor.whiteColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
    );
  }
}
