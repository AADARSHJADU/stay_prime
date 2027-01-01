import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/auth/controller/login_controller.dart';
import 'package:stay_prime/auth/screens/login_screen.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

import '../../tenant_flow/bottom_nav/screen/tenant_bottom_nav_screen.dart';
import '../../tenant_flow/core/tenant_session_service.dart';
import '../../tenant_flow/dashboard/controller/tenant_home_controller.dart';
import '../../utils/common_button.dart';
import '../controller/choose_account_controller.dart';

class ChooseContinue extends StatefulWidget {
  const ChooseContinue({super.key});

  @override
  State<ChooseContinue> createState() => _ChooseContinueState();
}

class _ChooseContinueState extends State<ChooseContinue> {
  ChooseAccountController controller = Get.put(ChooseAccountController());
  // LoginController loginController = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 30, right: 20, left: 20),
        child: Obx(() {
          return SafeArea(
            child: CommonButton(
              title: controller.selectLogin.value.isEmpty
                  ? 'Continue'
                  : controller.selectLogin.value == '1'
                  ? 'Continue as Tenant'
                  : 'Continue as Landlord',

              onTap: () async {
                if (controller.selectLogin.value.isEmpty) {
                  Get.snackbar(
                    'Error',
                    'Please select an account type',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                  return;
                }
                if (controller.selectLogin.value == '1') {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  final existingToken = prefs.getString('token') ?? '';
                  final isAlreadyLoggedInTenant =
                      existingToken.isNotEmpty &&
                      (prefs.getBool('isLoggedIn') ?? false) &&
                      TenantSessionService.to.isLoggedIn.value;

                  if (!isAlreadyLoggedInTenant) {
                    await TenantSessionService.to.enterGuestBrowsing();
                    await prefs.remove('token');
                    await prefs.setString('whichLogin', '1');
                  }
                  print('login==${prefs.getString('whichLogin',)}');
                  Get.offAll(() => TenantBottomNavScreen());
                } else {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  final existingToken = prefs.getString('token') ?? '';
                  if (existingToken.isEmpty ||
                      !(prefs.getBool('isLoggedIn') ?? false)) {
                    await prefs.remove('token');
                  }

                  Get.to(
                        () => LoginScreen(),
                    arguments: {
                      "whichLogin": controller.selectLogin.value,
                    },
                  );
                }
              },
            ),
          );
        }),
        // child: Obx(() {
        //   return CommonButton(
        //     title: controller.selectLogin.value == '1'
        //         ? 'Continue as Tenant'
        //         : 'Continue as Landlord',
        //     onTap: () {
        //
        //       Get.to(() => LoginScreen(),arguments: {"whichLogin":controller.selectLogin.value});
        //       // Get.to(LoginScreen(),
        //       // arguments: {"whichLogin":controller.selectLogin.value}
        //       // );
        //     },
        //   );
        // }),
        /*MaterialButton(onPressed:(){},
          color: AppColor.primaryColor,
          minWidth: MediaQuery.of(context).size.width,
          height: 50,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6)
          ),
          child: Text('Continue as Tenant',
            style: GoogleFonts.poppins(
                color: AppColor.whiteColor,
                fontWeight: FontWeight.bold,
                fontSize: 15
            ),
          ),

        ),*/
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 50),
        child: Column(
          children: [
            SizedBox(height: 10),
            Center(
              child: SvgPicture.asset(ProjectImages.logoLogin, height: 60),
            ),
            // SvgPicture.asset(ProjectImages.splash),
            SizedBox(height: 30),
            Text(
              'Welcome to StayPrime',
              style: TextStyle(
                color: AppColor.textColor,
                fontWeight: FontWeight.w600,
                fontSize: 22,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Choose how you want to continue',
              style: TextStyle(
                color: AppColor.textColor,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 30),
            Obx((() {
              return tenantLandlord(
                onTap: () {
                  controller.selectLogin.value = '1';
                },
                isSelected: controller.selectLogin.value == '1',
                img: ProjectImages.tenantLogin,
                title: "Tenant",
                desc: "Find and rent properties that\nfit your needs",
              );
            })),
            SizedBox(height: 20),
            Obx((() {
              return tenantLandlord(
                isSelected: controller.selectLogin.value == '2',
                onTap: () {
                  controller.selectLogin.value = '2';
                },
                img: ProjectImages.landlordLogin,
                title: "Landlord",
                desc: "List and manage your property\nwith ease",
              );
            })),
            SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: Color(0xffF0F6FD),
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    ProjectImages.secureTrust,
                    height: 25,
                    width: 25,
                  ),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Secure & Trusted",
                      style: TextStyle(
                        color: AppColor.blackColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Your data is safe with us. We never\nshare your information",
                      style: TextStyle(
                        color: AppColor.textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 20),

            // tenantLandlord(whichCall:'1',img: ProjectImages.secureTrust,title: "Secure & Trusted",desc: "Your data is safe with us. We never\nshare your information.")
          ],
        ),
      ),
    );
  }

  Widget tenantLandlord({
    required bool isSelected,
    VoidCallback? onTap,
    String? img,
    String? title,
    String? desc,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColor.primaryColor : Colors.white,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              offset: Offset(2, 3),
              blurRadius: 3,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Color(0xffF0F6FD),
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(img!, height: 25, width: 25),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title!,
                    style: TextStyle(
                      color: AppColor.blackColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    desc!,
                    style: TextStyle(
                      color: AppColor.textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              SvgPicture.asset(
                ProjectImages.selectLogin,
                height: 20,
                width: 20,
              ),
          ],
        ),
      ),
    );
  }
}
