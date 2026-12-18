import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stay_prime/auth/controller/reset_password_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';

class ResetPasswordScreen extends StatelessWidget {
  ResetPasswordScreen({super.key});

  final ResetPasswordController controller = Get.put(ResetPasswordController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppColor.textColor, size: 20),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Text(
          'Reset Password',
          style: TextStyle(
            color: AppColor.textColor,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Create New Password',
                  style: TextStyle(
                    color: AppColor.textColorEmail,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your new password must be different from previous used passwords',
                  style: TextStyle(
                    color: AppColor.greyColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 40),
                
                // New Password
                Text(
                  'New Password',
                  style: TextStyle(
                    color: AppColor.textColorEmail,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() => TextFormField(
                  controller: controller.newPasswordController,
                  style: TextStyle(
                    color: AppColor.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: AppColor.primaryColor,
                  obscureText: !controller.isNewPasswordVisible.value,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'Enter New Password',
                    hintStyle: TextStyle(
                      color: AppColor.greyColor.withOpacity(0.5),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isNewPasswordVisible.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColor.greyColor,
                        size: 20,
                      ),
                      onPressed: controller.toggleNewPasswordVisibility,
                    ),
                    border: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColor.greyColor.withOpacity(0.3), width: 1),
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColor.greyColor.withOpacity(0.3), width: 1),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
                    ),
                  ),
                )),
                const SizedBox(height: 30),
                
                // Confirm Password
                Text(
                  'Confirm Password',
                  style: TextStyle(
                    color: AppColor.textColorEmail,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() => TextFormField(
                  controller: controller.confirmPasswordController,
                  style: TextStyle(
                    color: AppColor.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: AppColor.primaryColor,
                  obscureText: !controller.isConfirmPasswordVisible.value,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: 'Confirm New Password',
                    hintStyle: TextStyle(
                      color: AppColor.greyColor.withOpacity(0.5),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isConfirmPasswordVisible.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColor.greyColor,
                        size: 20,
                      ),
                      onPressed: controller.toggleConfirmPasswordVisibility,
                    ),
                    border: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColor.greyColor.withOpacity(0.3), width: 1),
                    ),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColor.greyColor.withOpacity(0.3), width: 1),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
                    ),
                  ),
                )),
                const SizedBox(height: 50),
                
                // Reset Button
                Obx(
                  () => controller.isLoading.value
                      ? Center(
                          child: CircularProgressIndicator(
                            color: AppColor.primaryColor,
                            strokeWidth: 3,
                          ),
                        )
                      : CommonButton(
                          title: 'Reset Password',
                          onTap: controller.resetPassword,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
