import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/add_listing/controller/add_listing_submitted_controller.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_app_bar.dart';
import 'package:stay_prime/landlord_flow/add_listing/widgets/add_listing_form_styles.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

class AddListingSubmittedScreen extends StatelessWidget {
  AddListingSubmittedScreen({super.key});

  final AddListingSubmittedController controller = Get.put(AddListingSubmittedController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: addListingAppBar('Listing Submitted'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _successIllustration(),
            const SizedBox(height: 24),
            Text(
              'Your listing has been submitted!',
              textAlign: TextAlign.center,
              style: addListingHeadingStyle(),
            ),
            const SizedBox(height: 10),
            Text(
              'Thank you for listing your property on Stay Prime. Our team is reviewing your submission and will notify you once it goes live.',
              textAlign: TextAlign.center,
              style: addListingSubheadingStyle(),
            ),
            const SizedBox(height: 24),
            _statusCard(controller),
            const SizedBox(height: 35),
            CommonButton(title: 'Go to Dashboard', onTap: controller.goToDashboard),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: controller.addAnotherListing,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColor.primaryColor, width: 1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                child: Text(
                  '+ Add Another Listing',
                  style: GoogleFonts.poppins(
                    color: AppColor.primaryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _successIllustration() {
    return Image.asset(ProjectImages.listingSubmitted, height: 140, fit: BoxFit.contain);
  }

  Widget _statusCard(AddListingSubmittedController c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black54.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: SvgPicture.asset(
              ProjectImages.listingUnderReview,
              width: 28,
              height: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Under Review',
                      style: GoogleFonts.poppins(
                        color: AppColor.blackColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xffEEF4FE),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        'Pending',
                        style: GoogleFonts.poppins(
                          color:AppColor.primaryColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Reference ID: ${c.referenceId}',
                  style: addListingSubheadingStyle().copyWith(
                    color: AppColor.textColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 12
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Submitted on ${c.formattedSubmittedAt}',
                  style: addListingSubheadingStyle().copyWith(
                      color: AppColor.textColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: Container(
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(vertical: 10,horizontal: 10),
              decoration: BoxDecoration(
                color: Color(0xffF5F9FF)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Usually Takes',
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '24-48',
                        style: GoogleFonts.poppins(
                          color: AppColor.blackColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        ' hours',
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
