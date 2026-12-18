import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/auth/controller/signup_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import '../../utils/images.dart';

class SignupScreen extends StatelessWidget {
  SignupScreen({super.key});

  // final SignupController controller = Get.put(SignupController());
  final SignupController controller =
  Get.isRegistered<SignupController>()
      ? Get.find<SignupController>()
      : Get.put(SignupController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: SvgPicture.asset(ProjectImages.logoLogin, height: 60)),
                const SizedBox(height: 40),
                Center(
                  child: Text(
                    'Sign up',
                    style: TextStyle(
                      color: AppColor.textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Enter your details',
                    style: TextStyle(
                      color: AppColor.textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Text('Name', style: _labelStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: controller.nameController,
                  inputFormatters: [LengthLimitingTextInputFormatter(25)],
                  style: _fieldStyle,
                  cursorColor: AppColor.primaryColor,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(hintText: 'Enter Your Name'),
                ),
                const SizedBox(height: 30),
                Text('Email Address', style: _labelStyle),
                const SizedBox(height: 8),
                TextFormField(
                  inputFormatters: [LengthLimitingTextInputFormatter(30)],
                  controller: controller.emailController,
                  style: _fieldStyle,
                  cursorColor: AppColor.primaryColor,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(hintText: 'Enter Your Email'),
                ),
                const SizedBox(height: 30),
                Text('Phone Number', style: _labelStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: controller.phoneController,
                  style: _fieldStyle,
                  inputFormatters: [LengthLimitingTextInputFormatter(12)],
                  cursorColor: AppColor.primaryColor,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(hintText: 'Enter Your Phone Number'),
                ),
                const SizedBox(height: 30),
                Text('Password', style: _labelStyle),
                const SizedBox(height: 8),
                Obx(
                  () => TextFormField(
                    controller: controller.passwordController,
                    inputFormatters: [LengthLimitingTextInputFormatter(20)],
                    style: _fieldStyle,
                    cursorColor: AppColor.primaryColor,
                    obscureText: !controller.isPasswordVisible.value,
                    textInputAction: TextInputAction.done,
                    decoration: _inputDecoration(
                      hintText: 'Enter Your Password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isPasswordVisible.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: const Color(0xff0D0B4E),
                          size: 20,
                        ),
                        onPressed: controller.togglePasswordVisibility,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Obx(
                  () => controller.isLoading.value
                      ? Center(
                          child: CircularProgressIndicator(
                            color: AppColor.primaryColor,
                            strokeWidth: 3,
                          ),
                        )
                      : CommonButton(
                          title: 'Register',
                          onTap: controller.register,
                        ),
                ),
                //const SizedBox(height: 30),
                /*Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: AppColor.greyColor.withOpacity(0.3),
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Or sign in with',
                        style: TextStyle(
                          color: AppColor.greyColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: AppColor.greyColor.withOpacity(0.3),
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      child: Image.asset(
                        ProjectImages.googleLogin,
                        width: 70,
                        height: 60,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.g_mobiledata, size: 32, color: Colors.red);
                        },
                      ),
                    ),
                    const SizedBox(width: 30),
                    InkWell(
                      child: Image.asset(
                        ProjectImages.appleLogin,
                        width: 70,
                        height: 60,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.apple, size: 32, color: Colors.black);
                        },
                      ),
                    ),
                    const SizedBox(width: 30),
                    InkWell(
                      child: Image.asset(
                        ProjectImages.fbLogin,
                        width: 70,
                        height: 60,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.facebook, size: 32, color: Colors.blue);
                        },
                      ),
                    ),
                  ],
                ),*/
                const SizedBox(height: 30),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(
                          color: AppColor.greyColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton(
                        onPressed: controller.goToLogin,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Login',
                          style: GoogleFonts.poppins(
                            color: AppColor.primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
//flutter_launcher_icons: ^0.14.4

  InputDecoration _inputDecoration({required String hintText, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: AppColor.greyColor,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      suffixIcon: suffixIcon,
      border: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColor.greyColor.withOpacity(0.3), width: 1),
      ),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColor.greyColor.withOpacity(0.3), width: 1),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
      ),
    );
  }

  TextStyle get _labelStyle => TextStyle(
    color: AppColor.textColor,
    fontWeight: FontWeight.w600,
    fontSize: 14,
  );

  TextStyle get _fieldStyle => TextStyle(
    color: AppColor.textColor,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );
}
