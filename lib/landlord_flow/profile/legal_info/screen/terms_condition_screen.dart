import 'package:flutter/material.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/data/legal_document_content.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/widgets/legal_document_widgets.dart';

import '../controller/privacy_policy_controller.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/data/legal_document_content.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/widgets/legal_document_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:stay_prime/utils/app_color.dart';

import '../controller/privacy_policy_controller.dart';

class TermsConditionScreen extends StatelessWidget {
   TermsConditionScreen({super.key});

  final PrivacyPolicyController controller =
  Get.put(PrivacyPolicyController());

  final Map<String, Style> htmlStyles = {
    "body": Style(
      margin: Margins.zero,
      padding: HtmlPaddings.zero,
    ),

    "p": Style(
      fontSize: FontSize(14),
      lineHeight: const LineHeight(1.6),
    ),

    // Dynamic styling for all heading tags h1-h6
    for (int i = 1; i <= 6; i++)
      "h$i": Style(
        fontSize: FontSize(16),
        fontWeight: FontWeight.w600,
        margin: Margins.only(bottom: 8, top: 8),
      ),
  };

  String formatDate(String date) {
    try {
      return DateFormat('MMM dd, yyyy')
          .format(DateTime.parse(date).toLocal());
    } catch (e) {
      return date;
    }
  }
   @override
   Widget build(BuildContext context) {
     return Scaffold(
       backgroundColor: Colors.white,

       body: Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [

           legalBlueHeader('Terms and Condition'),

           Padding(
             padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 15),
             child: Text(
               "Terms and Conditions – Stay Prime",
               style: GoogleFonts.poppins(
                   fontWeight: FontWeight.w600,
                   fontSize: 16, 
                   color: Color(0xff111827)
               ),
             ),
           ),
           Expanded(
             child: Obx(
                   () {
                 if (controller.isLoading.value) {
                   return Center(
                     child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,),
                   );
                 }

                 return SingleChildScrollView(
                   padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 0),
                   // padding: const EdgeInsets.all(16),
                   child: Column(
                     crossAxisAlignment:
                     CrossAxisAlignment.start,
                     children: [

                       if (controller.updatedAt.value.isNotEmpty)
                         Text(
                           "Updated on ${formatDate(controller.updatedAt.value)}",
                           style: GoogleFonts.poppins(
                             fontWeight: FontWeight.w400,
                             fontSize: 13,
                             color: const Color(0xff111827),
                           ),
                         ),

                       const SizedBox(height: 15),

                       Html(
                         data: controller.htmlContent.value,
                         style: htmlStyles,
                       ),
                     ],
                   ),
                 );
               },
             ),
           ),
         ],
       ),
     );
   }
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: Colors.white,
  //     body: Column(
  //       children: [
  //         legalBlueHeader('Terms and Condition'),
  //         Expanded(
  //           child: legalDocumentBody(
  //             mainTitle: 'Terms and Conditions – Stay Prime',
  //             sections: LegalDocumentContent.termsSections,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
