import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_name_edit_controller.dart';
import 'package:stay_prime/landlord_flow/profile/widgets/profile_sub_app_bar.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';

class TenantProfileNameEditScreen extends StatelessWidget {
  TenantProfileNameEditScreen({super.key});

  final ProfileNameEditController controller = Get.put(ProfileNameEditController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: profileSubAppBar('Name'),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _labeledField(
                  label: 'First name *',
                  child: TextField(
                    controller: controller.firstNameController,
                    style: _fieldStyle(),
                    decoration: _inputDecoration(),
                  ),
                ),
                const SizedBox(height: 16),
                _labeledField(
                  label: 'Last name *',
                  child: TextField(
                    controller: controller.lastNameController,
                    style: _fieldStyle(),
                    decoration: _inputDecoration(),
                  ),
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

  Widget _labeledField({required String label, required Widget child}) {
    return Column(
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
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  TextStyle _fieldStyle() => GoogleFonts.poppins(
        color: Color(0xff373B51),
        fontSize: 14,
        fontWeight: FontWeight.w400,
      );

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppColor.whiteColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: Color(0xffd4d6dd)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color:Color(0xffd4d6dd)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: AppColor.primaryColor, width: 1.2),
      ),
    );
  }
}
