import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/app_color.dart';
import '../../../utils/common_button.dart';
import '../../booking_bottom/controller/tenant_booking_details_controller.dart';
import '../../booking_bottom/widgets/tenant_booking_summary_card.dart';
import '../controller/review_controller.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {

  final TenantBookingDetailsController controller =
  Get.put(TenantBookingDetailsController());
  final ReviewController reviewController = Get.put(ReviewController());

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final b = c.booking;
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Text(
          'Add Review',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        // padding: const EdgeInsets.fromLTRB(9, 16, 9, 24),
        child:
            Obx((){
              return
                c.isLoading.value?
                    Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,)):
                Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(9, 16, 9, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Booking summary
                          TenantBookingSummaryCard(booking: b,listingDetail:c.listingDetail.value! ,),
                          const SizedBox(height: 16),

                          // Rating
                          _buildCard(
                            child: Column(
                              children: [
                                Text(
                                  'How was your stay?',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.blackColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tap a star to rate',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColor.textColor,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Obx(
                                      () => Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(5, (index) {
                                      return GestureDetector(
                                        onTap: () => reviewController.setRating(index + 1),
                                        child: Padding(
                                          padding:
                                          const EdgeInsets.symmetric(horizontal: 4),
                                          child: Icon(
                                            index < reviewController.rating.value
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: index < reviewController.rating.value
                                                ? const Color(0xffFBBF24)
                                                : const Color(0xffD1D5DB),
                                            size: 36,
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Obx(
                                      () => reviewController.ratingLabel.isNotEmpty
                                      ? Text(
                                    reviewController.ratingLabel,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColor.primaryColor,
                                    ),
                                  )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Write review


                          _buildCard(
                            padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                            child: Column(
                              children: [
                                _buildSectionLabel('Write a short review', optional: true),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
                                  child: TextField(
                                    controller: reviewController.commentController,
                                    maxLines: 5,
                                    maxLength: ReviewController.maxChars,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: AppColor.blackColor,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Share your experience...',
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 13,
                                        color: const Color(0xff9CA3AF),
                                      ),
                                      border:OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                              color: Color(0xffcccccc),width: 1
                                          )
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                              color: Color(0xffcccccc),width: 1
                                          )
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                              color: Color(0xffcccccc),width: 1
                                          )
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                              color: Color(0xffcccccc),width: 1
                                          )
                                      ),
                                      errorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                              color: Color(0xffcccccc),width: 1
                                          )
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                              color: Color(0xffcccccc),width: 1
                                          )
                                      ),
                                      contentPadding: const EdgeInsets.all(14),
                                      counterStyle: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AppColor.textColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Add photo


                          _buildCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionLabel('Add a photo', optional: true),
                                const SizedBox(height: 8),
                                Obx(
                                      () => Row(
                                    children: [
                                      // Add button
                                      if (reviewController.selectedPhotos.length < ReviewController.maxPhotos)
                                        GestureDetector(
                                          onTap: reviewController.pickPhoto,
                                          child: DottedBorder(
                                            color: Color(0xffc6c6c5),
                                            strokeWidth: 1.5,
                                            dashPattern: const [6, 4],
                                            borderType: BorderType.RRect,
                                            radius: const Radius.circular(4),
                                            child: SizedBox(
                                              width: 72,
                                              height: 72,
                                              // decoration: BoxDecoration(
                                              //   color: const Color(0xffF3F4F6),
                                              //   borderRadius: BorderRadius.circular(6),
                                              //   border: Border.all(
                                              //       color: const Color(0xffE5E7EB)),
                                              // ),
                                              child: Column(
                                                mainAxisAlignment:
                                                MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.camera_alt_rounded,
                                                      color: AppColor.textColor,
                                                      size: 22),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Add Photo',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 10,
                                                      color: AppColor.textColor,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      const SizedBox(width: 10),
                                      // Selected photos
                                      ...reviewController.selectedPhotos.map(
                                            (file) => Padding(
                                          padding: const EdgeInsets.only(right: 10),
                                          child: Stack(
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                BorderRadius.circular(6),
                                                child: Image.file(
                                                  file,
                                                  width: 72,
                                                  height: 72,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              Positioned(
                                                top: 4,
                                                right: 4,
                                                child: GestureDetector(
                                                  onTap: () => reviewController.removePhoto(file),
                                                  child: Container(
                                                    width: 18,
                                                    height: 18,
                                                    decoration: const BoxDecoration(
                                                      color: Colors.black54,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(Icons.close,
                                                        color: Colors.white, size: 12),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Upload up to ${ReviewController.maxPhotos} photos',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xff686A6E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    color: const Color(0xffF9FAFB),
                    child: Column(
                      children: [
                        Obx((){
                          return CommonButton(
                            title:  reviewController.isSubmitting.value ? 'Submitting...' : 'Submit Review',
                            onTap: (){
                              reviewController.isSubmitting.value ? null :  reviewController.submitReview();
                            },
                          );
                        }),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.lock_outline,
                                size: 12, color: AppColor.textColor),
                            const SizedBox(width: 4),
                            Text(
                              'Your review will be public and help other renters.',
                              style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  color: AppColor.textColor,
                                  fontWeight: FontWeight.w500
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            })

        ,
      ),
    );
  }

  Widget _buildCard({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionLabel(String label, {bool optional = false}) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColor.blackColor,
          ),
        ),
        if (optional) ...[
          const SizedBox(width: 4),
          Text(
            '(Optional)',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColor.textColor,
            ),
          ),
        ],
      ],
    );
  }
}
