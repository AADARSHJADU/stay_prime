import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_address_edit_controller.dart';
import 'package:stay_prime/landlord_flow/profile/widgets/profile_sub_app_bar.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';

class ProfileAddressEditScreen extends StatelessWidget {
  ProfileAddressEditScreen({super.key});

  final ProfileAddressEditController controller = Get.put(ProfileAddressEditController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      // backgroundColor: const Color(0xffF9FAFB),
      appBar: profileSubAppBar('Address'),
      body: Column(
        children: [
          SizedBox(height: 15,),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _labeledField(
                  label: 'Address *',
                  child: TextField(
                    controller: controller.addressController,
                    style: _fieldStyle(),
                    decoration: _inputDecoration(
                      hint: 'Your street name and house apartment',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _labeledField(
                  label: 'Town/city *',
                  child: TextField(
                    controller: controller.townCityController,
                    style: _fieldStyle(),
                    decoration: _inputDecoration(hint: ''),
                  ),
                ),
                const SizedBox(height: 16),
                _labeledField(
                  label: 'Postcode *',
                  child: TextField(
                    controller: controller.postcodeController,
                    style: _fieldStyle(),
                    decoration: _inputDecoration(hint: ''),
                  ),
                ),
                const SizedBox(height: 16),
                _labeledField(
                  label: 'Country/Region *',
                  child:
                  Obx(
                        () => DropdownButtonFormField<String>(
                      value: ProfileAddressEditController.countries.contains(
                          controller.selectedCountry.value)
                          ? controller.selectedCountry.value
                          : null,
                      isExpanded: true,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColor.greyColor,
                      ),
                      style: _fieldStyle(),
                      decoration: _inputDecoration(hint: ''),
                      items: ProfileAddressEditController.countries
                          .map(
                            (country) => DropdownMenuItem<String>(
                          value: country,
                          child: Text(
                            country,
                            style: _fieldStyle(),
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.selectedCountry.value = value;
                        }
                      },
                    ),
                  )
                  /*Obx(
                    () => DropdownButtonFormField<String>(
                      value: controller.selectedCountry.value,
                      isExpanded: true,
                      icon: Icon(Icons.keyboard_arrow_down, color: AppColor.greyColor),
                      style: _fieldStyle(),
                      decoration: _inputDecoration(hint: ''),
                      items: ProfileAddressEditController.countries
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, style: _fieldStyle()),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) controller.selectedCountry.value = v;
                      },
                    ),
                  ),*/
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
            color: Color(0xff373B51),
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
        color: Color(0xff9C9FAF),
        fontSize: 14,
        fontWeight: FontWeight.w400,
      );

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint.isEmpty ? null : hint,
      hintStyle: GoogleFonts.poppins(color: Color(0xff9C9FAF), fontSize: 14),
      filled: true,
      fillColor: AppColor.whiteColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Color(0xffd4d6dd)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Color(0xffd4d6dd)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColor.primaryColor, width: 1.2),
      ),
    );
  }
}
