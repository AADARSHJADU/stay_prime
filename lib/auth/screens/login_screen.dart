import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/auth/controller/login_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import '../../utils/images.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginController controller;

  @override
  void initState() {
    super.initState();
    // Delete existing controller if it exists to avoid disposed controller issue
    if (Get.isRegistered<LoginController>()) {
      Get.delete<LoginController>(force: true);
    }
    // Create a fresh controller
    controller = Get.put(LoginController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SizedBox(height: 20),
                // Logo
                Center(child: SvgPicture.asset(ProjectImages.logoLogin, height: 60)),
                SizedBox(height: 40),
                
                // Login Title
                Center(
                  child: Text(
                    "Login",
                    style: TextStyle(
                      color: AppColor.textColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 8),
                
                // Welcome Text
                Center(
                  child: Text(
                    "Hi! Welcome",
                    style: TextStyle(
                      color: AppColor.textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 40),
                
                // Email Address Label
                Text(
                  "Email Address",
                  style: TextStyle(
                    color: AppColor.textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 8),
                
                // Email Input Field
                TextFormField(
                  controller: controller.emailController,
                  style: TextStyle(
                    color: AppColor.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  cursorColor: AppColor.primaryColor,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'Enter Your Email',
                    hintStyle: TextStyle(
                      color: AppColor.greyColor.withOpacity(0.5),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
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
                ),
                SizedBox(height: 30),
                
                // Password Label
                Text(
                  "Password",
                  style: TextStyle(
                    color: AppColor.textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 8),
                
                // Password Input Field
                Obx(() => TextFormField(
                  controller: controller.passwordController,
                  style: TextStyle(
                    color: AppColor.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  cursorColor: AppColor.primaryColor,
                  obscureText: !controller.isPasswordVisible.value,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: 'Enter Your Password',
                    hintStyle: TextStyle(
                      color: AppColor.greyColor.withOpacity(0.5),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isPasswordVisible.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Color(0xff0D0B4E),
                        size: 20,
                      ),
                      onPressed: controller.togglePasswordVisibility,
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
                SizedBox(height: 12),
                
                // Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: controller.forgotPassword,
                    child: Text(
                      "Forgot password ?",
                      style: TextStyle(
                        color: AppColor.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                
                // Login Button
                Obx(() => controller.isLoading.value
                    ? Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primaryColor,strokeWidth: 3,
                        ),
                      )
                    : CommonButton(
                        title: "Login",
                        onTap: controller.login,
                      )),
                SizedBox(height: 30),
                
               /* // Divider with "Or sign in with"
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: AppColor.greyColor.withOpacity(0.3),
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "Or sign in with",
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
                SizedBox(height: 30),*/
                
                // Social Login Buttons
                /*Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Google
                    InkWell(
                      // onTap: controller.loginWithGoogle,
                      child: Center(
                        child: Image.asset(
                          ProjectImages.googleLogin,
                          width: 65,
                          height: 50,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.g_mobiledata, size: 32, color: Colors.red);
                          },
                        ),
                      ),
                    ),
                    SizedBox(width: 30),
                    
                    // Apple
                    InkWell(
                      // onTap: controller.loginWithApple,
                      child: Center(
                        child: Image.asset(
                          ProjectImages.appleLogin,
                          width: 65,
                          height: 50,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.apple, size: 32, color: Colors.red);
                          },
                        ),
                      ),
                    ),
                    SizedBox(width: 30),
                    
                    // Facebook
                    InkWell(
                      // onTap: controller.loginWithFacebook,
                      child: Center(
                        child:  Image.asset(
                          ProjectImages.fbLogin,
                          width: 65,
                          height: 50,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.facebook, size: 32, color: Colors.red);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),*/
                
                // Create Account
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account ? ",
                        style: TextStyle(
                          color: AppColor.greyColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton(
                        onPressed: controller.createAccount,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          "Create an Account",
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
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
