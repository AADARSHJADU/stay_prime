import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_email_verify_controller.dart';
import 'package:stay_prime/landlord_flow/profile/widgets/profile_sub_app_bar.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';

class ProfileEmailVerifyScreen extends StatelessWidget {
  ProfileEmailVerifyScreen({super.key});

  final ProfileEmailVerifyController controller = Get.put(ProfileEmailVerifyController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: profileSubAppBar('Email Address'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verify your email address',
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Check your email — we've sent you a code. Enter it here to verify.",
                    style: GoogleFonts.poppins(
                      color: const Color(0xff143347),
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      6,
                      (index) => _OtpBox(index: index, controller: controller),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Obx(
                      () => TextButton(
                        onPressed: controller.resendSeconds.value > 0 ? null : controller.resendCode,
                        child: Text(
                          controller.resendSeconds.value > 0
                              ? 'Resend Code (${controller.resendSeconds.value}s)'
                              : 'Resend Code',
                          style: GoogleFonts.poppins(
                            color:Color(0xff111827),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.index, required this.controller});

  final int index;
  final ProfileEmailVerifyController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: TextFormField(
        controller: controller.otpControllers[index],
        focusNode: controller.focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: GoogleFonts.poppins(
          color: AppColor.textColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: AppColor.whiteColor,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide(color: AppColor.blackColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
          ),
        ),
        onChanged: (value) => controller.onOtpChanged(value, index),
      ),
    );
  }
}
