// import 'dart:io';
//
// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:stay_prime/tenant_flow/booking_bottom/controller/tenant_add_review_controller.dart';
// import 'package:stay_prime/tenant_flow/booking_bottom/widgets/tenant_booking_summary_card.dart';
// import 'package:stay_prime/utils/app_color.dart';
// import 'package:stay_prime/utils/common_button.dart';
// import 'package:stay_prime/utils/images.dart';
//
// class TenantAddReviewScreen extends StatelessWidget {
//   TenantAddReviewScreen({super.key});
//
//   final TenantAddReviewController controller = Get.put(
//     TenantAddReviewController(),
//   );
//
//   @override
//   Widget build(BuildContext context) {
//     final c = controller;
//     return Scaffold(
//       backgroundColor: const Color(0xffF9FAFB),
//       appBar: AppBar(
//         backgroundColor: AppColor.primaryColor,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back_ios_new,
//             color: Colors.white,
//             size: 18,
//           ),
//           onPressed: Get.back,
//         ),
//         centerTitle: true,
//         title: Text(
//           'Add Review',
//           style: GoogleFonts.poppins(
//             color: Colors.white,
//             fontSize: 15,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 TenantBookingSummaryCard(
//                   booking: c.booking,
//                   showMoveIn: true,
//                   showBookingId: true,
//                 ),
//                 const SizedBox(height: 20),
//
//                 Obx(
//                   () => Container(
//                     padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
//                     decoration: BoxDecoration(
//                       color: AppColor.whiteColor,
//                       borderRadius: BorderRadius.circular(10),
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppColor.blackColor.withOpacity(0.1),
//                           blurRadius: 4,
//                           offset: Offset(5, 3),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       children: [
//                         Center(
//                           child: Text(
//                             'How was your stay?',
//                             style: GoogleFonts.poppins(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: AppColor.textColor,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: List.generate(5, (index) {
//                             final filled = index < c.rating.value;
//                             return GestureDetector(
//                               onTap: () => c.setRating(index + 1),
//                               child: Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 4,
//                                 ),
//                                 child: filled
//                                     ? SvgPicture.asset(
//                                         ProjectImages.ratingStar,
//                                         width: 33,
//                                         height: 33,
//                                       )
//                                     : SvgPicture.asset(
//                                         ProjectImages.ratingStar,
//                                         width: 33,
//                                         height: 33,
//                                         color: Color(0xffD9D9D9),
//                                       ),
//                                 /*Icon(
//                                   filled ? Icons.star : Icons.star_border,
//                                   color: const Color(0xffFFAD22),
//                                   size: 36,
//                                 ),*/
//                               ),
//                             );
//                           }),
//                         ),
//                         if (c.ratingLabel.isNotEmpty) ...[
//                           const SizedBox(height: 8),
//                           Text(
//                             c.ratingLabel,
//                             style: GoogleFonts.poppins(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: AppColor.primaryColor,
//                             ),
//                           ),
//                         ],
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
//                   decoration: BoxDecoration(
//                     color: AppColor.whiteColor,
//                     borderRadius: BorderRadius.circular(10),
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColor.blackColor.withOpacity(0.1),
//                         blurRadius: 4,
//                         offset: Offset(5, 3),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Text(
//                             'Write a short review',
//                             style: GoogleFonts.poppins(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: AppColor.blackColor,
//                             ),
//                           ),
//                           Text(
//                             ' (Optional)',
//                             style: GoogleFonts.poppins(
//                               fontSize: 10,
//                               fontWeight: FontWeight.w500,
//                               color: Color(0xff696a6e),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 10),
//                       Container(
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(color: const Color(0xffE5E7EB)),
//                         ),
//                         child: Column(
//                           children: [
//                             TextField(
//                               controller: c.reviewController,
//                               maxLines: 5,
//                               style: GoogleFonts.poppins(
//                                 fontSize: 12,
//                                 color: const Color(0xff686A6E),
//                                 fontWeight: FontWeight.w500,
//                               ),
//                               decoration: InputDecoration(
//                                 hintText: 'Share your experience..',
//                                 hintStyle: GoogleFonts.poppins(
//                                   fontSize: 12,
//                                   color: const Color(0xff686A6E),
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                                 border: InputBorder.none,
//                                 contentPadding: const EdgeInsets.all(12),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       Obx(
//                         () => Align(
//                           alignment: Alignment.centerRight,
//                           child: Text(
//                             '${c.charCount.value}/${TenantAddReviewController.maxChars}',
//                             style: GoogleFonts.poppins(
//                               fontSize: 10,
//                               fontWeight: FontWeight.w500,
//                               color: const Color(0xff686A6E),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 20),
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
//                   decoration: BoxDecoration(
//                     color: AppColor.whiteColor,
//                     borderRadius: BorderRadius.circular(10),
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColor.blackColor.withOpacity(0.1),
//                         blurRadius: 4,
//                         offset: Offset(5, 3),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Text(
//                             'Add a photo',
//                             style: GoogleFonts.poppins(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: AppColor.textColor,
//                             ),
//                           ),
//                           Text(
//                             ' (Optional)',
//                             style: GoogleFonts.poppins(
//                               fontSize: 10,
//                               fontWeight: FontWeight.w500,
//                               color: AppColor.textColor,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 10),
//                       Obx(() => _photoSection(c)),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Upload up to 3 photos',
//                         style: GoogleFonts.poppins(
//                           fontSize: 10,
//                           color: const Color(0xff686A6E),
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
//             child: Column(
//               children: [
//                 SizedBox(height: 10),
//                 CommonButton(title: 'Submit Review', onTap: c.submitReview),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Your review will be public and help other renters.',
//                   textAlign: TextAlign.center,
//                   style: GoogleFonts.poppins(
//                     fontSize: 10,
//                     color: const Color(0xff7E7E7E),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _photoSection(TenantAddReviewController c) {
//     return Wrap(
//       spacing: 10,
//       runSpacing: 10,
//       children: [
//         ...List.generate(c.photoPaths.length, (index) {
//           return Stack(
//             children: [
//               Container(
//                 width: 90,
//                 height: 90,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(10),
//                   image: DecorationImage(
//                     image: FileImage(File(c.photoPaths[index])),
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//
//               Positioned(
//                 top: 6,
//                 right: 6,
//                 child: GestureDetector(
//                   onTap: () => c.removePhoto(index),
//                   child: Container(
//                     padding: const EdgeInsets.all(4),
//                     decoration: const BoxDecoration(
//                       color: Colors.black54,
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(
//                       Icons.close,
//                       size: 14,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         }),
//
//         if (c.photoPaths.length < TenantAddReviewController.maxPhotos)
//           GestureDetector(
//             onTap: c.addPhoto,
//             child: DottedBorder(
//               color: const Color(0xffD1D5DB),
//               strokeWidth: 1.5,
//               dashPattern: const [6, 4],
//               borderType: BorderType.RRect,
//               radius: const Radius.circular(10),
//               child: Container(
//                 width: 90,
//                 height: 90,
//                 alignment: Alignment.center,
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.camera_alt_rounded,
//                       color: AppColor.blackColor,
//                       size: 26,
//                     ),
//
//                     const SizedBox(height: 6),
//
//                     Text(
//                       'Add Photo',
//                       style: GoogleFonts.poppins(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w500,
//                         color: AppColor.textColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
//
//   // Widget _photoSection(TenantAddReviewController c) {
//   //   return Wrap(
//   //     spacing: 10,
//   //     runSpacing: 10,
//   //     children: [
//   //       ...List.generate(c.photoPaths.length, (index) {
//   //         return Stack(
//   //           children: [
//   //             Container(
//   //               width: 90,
//   //               height: 90,
//   //               decoration: BoxDecoration(
//   //                 color: const Color(0xfff7f7f6),
//   //                 borderRadius: BorderRadius.circular(8),
//   //               ),
//   //               child: const Icon(Icons.image, color: Color(0xffc6c6c5)),
//   //             ),
//   //             Positioned(
//   //               top: 0,
//   //               right: 0,
//   //               child: GestureDetector(
//   //                 onTap: () => c.removePhoto(index),
//   //                 child: Container(
//   //                   padding: const EdgeInsets.all(2),
//   //                   decoration: const BoxDecoration(
//   //                     color: Colors.black54,
//   //                     shape: BoxShape.circle,
//   //                   ),
//   //                   child: const Icon(
//   //                     Icons.close,
//   //                     size: 14,
//   //                     color: Colors.white,
//   //                   ),
//   //                 ),
//   //               ),
//   //             ),
//   //           ],
//   //         );
//   //       }),
//   //       if (c.photoPaths.length < TenantAddReviewController.maxPhotos)
//   //         GestureDetector(
//   //           onTap: c.addPhoto,
//   //           child: DottedBorder(
//   //             color: const Color(0xffD1D5DB),
//   //             strokeWidth: 1.5,
//   //             dashPattern: const [6, 4],
//   //             borderType: BorderType.RRect,
//   //             radius: const Radius.circular(8),
//   //             child: Container(
//   //               width: 90,
//   //               height: 90,
//   //               alignment: Alignment.center,
//   //               child: Column(
//   //                 mainAxisAlignment: MainAxisAlignment.center,
//   //                 children: [
//   //                   // SvgPicture.asset(
//   //                   //   ProjectImages.camera,
//   //                   //   width: 22,
//   //                   //   height: 22,
//   //                   // ),
//   //                   Icon(Icons.camera_alt_rounded,color: AppColor.blackColor,size: 25,),
//   //                   const SizedBox(height: 4),
//   //                   Text(
//   //                     'Add Photo',
//   //                     style: GoogleFonts.poppins(
//   //                       fontSize: 10,
//   //                       fontWeight: FontWeight.w500,
//   //                       color: AppColor.textColor,
//   //                     ),
//   //                   ),
//   //                 ],
//   //               ),
//   //             ),
//   //           ),
//   //         ),
//   //     ],
//   //   );
//   // }
// }
