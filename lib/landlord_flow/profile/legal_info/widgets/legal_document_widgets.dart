import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/data/legal_document_content.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

Widget legalBlueHeader(String title) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(8, 48, 8, 16),
    color: AppColor.primaryColor,
    child: Row(
      children: [
        InkWell(
          onTap: Get.back,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SvgPicture.asset(
              ProjectImages.arrowBack,
              width: 15,
              height: 15,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: AppColor.whiteColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 44),
      ],
    ),
  );
}

Widget legalDocumentBody({
  required String mainTitle,
  required List<LegalSection> sections,
}) {
  return SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          mainTitle,
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          LegalDocumentContent.updatedDate,
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 15),
        Text("Welcome to Stay Prime. By using our app\nand services, you agree to these Terms\nand Conditions. Please read them carefully.",
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 20),
        ...sections.map(_buildSection),
      ],
    ),
  );
}

Widget _buildSection(LegalSection section) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.title,
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (section.paragraph != null) ...[
          const SizedBox(height: 8),
          Text(
            section.paragraph!,
            style: GoogleFonts.poppins(
              color: AppColor.textColor,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ],
        if (section.bullets != null) ...[
          const SizedBox(height: 8),
          ...section.bullets!.map(_bulletItem),
        ],
      ],
    ),
  );
}

Widget _bulletItem(String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6, left: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '•  ',
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color:AppColor.textColor,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}
