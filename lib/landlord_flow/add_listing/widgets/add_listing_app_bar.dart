import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

PreferredSizeWidget addListingAppBar(String title) {
  return AppBar(
    backgroundColor: AppColor.whiteColor,
    elevation: 0,
    scrolledUnderElevation: 0,
    // leading: Padding(
    //   padding:  EdgeInsets.all(18.0),
    //   child: InkWell(
    //       onTap: (){
    //        Get.back();
    //       },
    //       child: SvgPicture.asset(ProjectImages.arrowBack,color: AppColor.textColor,)),
    // ),
    leading: InkWell(
      onTap: () {
        Get.back();
      },
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: SvgPicture.asset(
          ProjectImages.arrowBack,
          color: AppColor.textColor,
        ),
      ),
    ),
    centerTitle: true,
    title: Text(
      title,
      style: GoogleFonts.poppins(
        color: AppColor.textColor,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
