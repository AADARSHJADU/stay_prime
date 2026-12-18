import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

PreferredSizeWidget profileSubAppBar(String title) {
  return AppBar(
    backgroundColor: AppColor.primaryColor,
    elevation: 0,
    scrolledUnderElevation: 0,
    automaticallyImplyLeading: false,
    leading: Padding(
      padding: const EdgeInsets.all(20.0),
      child: InkWell(
          onTap: Get.back,
          child: SvgPicture.asset(ProjectImages.arrowBack,color: Colors.white,)),
    ),
    // leading: IconButton(
    //   icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
    //   onPressed: Get.back,
    // ),
    centerTitle: true,
    title: Text(
      title,
      style: GoogleFonts.poppins(
        color: AppColor.whiteColor,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
