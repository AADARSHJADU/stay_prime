import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/utils/app_color.dart';

TextStyle addListingFieldStyle() => GoogleFonts.poppins(
      color: Color(0xff808080),
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );

TextStyle addListingLabelStyle() => GoogleFonts.poppins(
      color: AppColor.blackColor,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );

TextStyle addListingSectionTitleStyle() => GoogleFonts.poppins(
      color: AppColor.blackColor,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

TextStyle addListingHeadingStyle() => GoogleFonts.poppins(
      color: AppColor.textColor,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    );

TextStyle addListingSubheadingStyle() => GoogleFonts.poppins(
      color: AppColor.textColor,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      // height: 1.4,
    );

InputDecoration addListingInputDecoration({
  String? hint,
  Widget? prefix,
  Widget? suffix,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.poppins(
      color: Color(0xff808080),
      fontSize: 13,
      fontWeight: FontWeight.w500,
    ),
    prefixIcon: prefix != null
        ? Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: prefix,
          )
        : null,
    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
    suffixIcon: suffix,
    filled: true,
    fillColor: AppColor.whiteColor,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(5),
      borderSide: const BorderSide(color: Color(0xffcccccc)),
    ),
    border:  OutlineInputBorder(
      borderRadius: BorderRadius.circular(5),
      borderSide: const BorderSide(color: Color(0xffcccccc)),
    ),
    focusedErrorBorder:  OutlineInputBorder(
      borderRadius: BorderRadius.circular(5),
      borderSide: const BorderSide(color: Color(0xffcccccc)),
    ),
    disabledBorder:  OutlineInputBorder(
      borderRadius: BorderRadius.circular(5),
      borderSide: const BorderSide(color: Color(0xffcccccc)),
    ),
    errorBorder:  OutlineInputBorder(
      borderRadius: BorderRadius.circular(5),
      borderSide: const BorderSide(color: Color(0xffcccccc)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(5),
      borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
    ),
  );
}

Widget addListingLabeledField({
  required String label,
  required Widget child,
  String? optionalTag,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(label, style: addListingLabelStyle()),
          if (optionalTag != null) ...[
            const SizedBox(width: 4),
            Text(
              optionalTag,
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}
