import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:gif_view/gif_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stay_prime/landlord_flow/profile/help_support/screen/help_support_screen.dart';
import 'package:stay_prime/tenant_flow/booking/controller/tenant_booking_confirmed_controller.dart';
import 'package:stay_prime/tenant_flow/booking/widgets/tenant_booking_property_card.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/screen/booking_bottom.dart';
import 'package:stay_prime/tenant_flow/dashboard/screen/tenant_home_screen.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';

class TenantBookingConfirmedScreen extends StatelessWidget {
  TenantBookingConfirmedScreen({super.key});

  final TenantBookingConfirmedController controller = Get.put(
    TenantBookingConfirmedController(),
  );

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: AppColor.textColor,
            size: 18,
          ),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Text(
          'Booking Confirmed',
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: InkWell(
              onTap: () {
                Get.to(() => HelpSupportScreen());
              },
              child: Row(
                children: [
                  SvgPicture.asset(ProjectImages.help),
                  SizedBox(width: 5),
                  Text(
                    'Help',
                    style: GoogleFonts.poppins(
                      color: AppColor.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {

        if (c.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              color: AppColor.primaryColor,
              strokeWidth: 3,
            ),
          );
        }

        // if (c.listingDetail.value == null || c.listingDetail.value!.owner == null) {
        //   return Center(
        //     child: Text(
        //       'Unable to load booking details',
        //       style: GoogleFonts.poppins(fontSize: 13, color: AppColor.textColor),
        //     ),
        //   );
        // }
          // c.isLoading.value
          //   ? Center(
          //       child: CircularProgressIndicator(
          //         color: AppColor.primaryColor,
          //         strokeWidth: 3,
          //       ),
          //     )
          //   :
         return  SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    GifView.asset(
                      'assets/images/bookingConfirnGif.gif',
                      height: 130,
                      width: 180,
                      frameRate: 30,
                    ),
                    // Container(
                    //   width: 72,
                    //   height: 72,
                    //   decoration: BoxDecoration(
                    //     color: AppColor.primaryColor,
                    //     borderRadius: BorderRadius.circular(16),
                    //   ),
                    //   child: const Icon(Icons.check, color: Colors.white, size: 40),
                    // ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffF4F7FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            ProjectImages.leaseType,
                            width: 25,
                            height: 25,
                            color: AppColor.primaryColor,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Booking ID ',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.textColor,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      c.bookingIdDisplay,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: AppColor.textColor,
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    SvgPicture.asset(
                                      ProjectImages.copyEmail,
                                      width: 10,
                                      height: 10,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.whiteColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Confirmed',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TenantBookingPropertyCard(
                      booking: c.booking,
                      compact: true,
                    ),
                    const SizedBox(height: 16),
                    _summaryCard(c),
                    const SizedBox(height: 16),
                    _nextStepsBox(),
                    const SizedBox(height: 16),
                    _landlordSection(c),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Get.to(() => BookingBottom());
                              // Get.offAll(() => BookingBottom());
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppColor.primaryColor,
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'View My Bookings',
                                  style: GoogleFonts.poppins(
                                    color: AppColor.primaryColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: c.goToMessage,
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: AppColor.primaryColor,
                              ),
                              child: Center(
                                child: Text(
                                  'Go to Message',
                                  style: GoogleFonts.poppins(
                                    color: AppColor.whiteColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Material(
                          //   color: AppColor.primaryColor,
                          //   borderRadius: BorderRadius.circular(8),
                          //   child: InkWell(
                          //     onTap: c.goToMessage,
                          //     borderRadius: BorderRadius.circular(8),
                          //     child: Padding(
                          //       padding: const EdgeInsets.symmetric(vertical: 14),
                          //       child: Text(
                          //         'Go to Message',
                          //         textAlign: TextAlign.center,
                          //         style: GoogleFonts.poppins(
                          //           color: Colors.white,
                          //           fontWeight: FontWeight.w600,
                          //           fontSize: 12,
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          // ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
      }),
    );
  }

  // Widget _summaryCard(TenantBookingConfirmedController c) {
  //   final b = c.booking;
  //   return Container(
  //     width: double.infinity,
  //     padding: const EdgeInsets.all(14),
  //     decoration: BoxDecoration(
  //       border: Border.all(color: const Color(0xffE5E7EB)),
  //       borderRadius: BorderRadius.circular(10),
  //     ),
  //     child: Column(
  //       children: [
  //         _row('Move-in Date', b.moveInDate),
  //         _row('Minimum Stay', b.minimumStay),
  //         _row('Lease Type', b.leaseType),
  //         _row('Monthly Rent', '\$${b.monthlyRent}'),
  //         _row('Security Deposit', '\$${b.securityDeposit}'),
  //         _row('One-Time Service Fee', '\$${b.serviceFee}'),
  //         const Divider(),
  //         Row(
  //           children: [
  //             Text('Total Paid', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
  //             const Spacer(),
  //             Text('\$${b.totalAmount}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColor.primaryColor)),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget _summaryCard(TenantBookingConfirmedController c) {
    final b = c.booking;
    return Container(
      padding: const EdgeInsets.all(14),
      // decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xffE5E7EB))),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(5, 3),
          ),
        ],
        // border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Booking Summary",
            style: GoogleFonts.poppins(
              color: AppColor.textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 8),
          _row(
            'Move - In Date',
              "N/A",
            ProjectImages.shortDay,
          ),
          const Divider(color: Color(0xffe5e5e5)),
          _row(
            'Minimum Stay',
            c.listingDetail.value?.stayType == "long_stay"
                ? "Long Stay"
                : "Short Stay",
            ProjectImages.minimumStay,
          ),
          const Divider(color: Color(0xffe5e5e5)),
          _row(
            'Lease Type',
            formatRentUnit(c.listingDetail.value?.rentPriceUnit.toString()),
            ProjectImages.leaseType,
          ),
          const Divider(color: Color(0xffe5e5e5)),
          // _row('Monthly Rent', '\$${b.monthlyRent}', ProjectImages.monthlyRent),
          // const Divider(color: Color(0xffe5e5e5)),
          _row(
            'Security Deposit',
            'XAF ${formatPrice(c.listingDetail.value?.securityDeposit.toString())}',
            ProjectImages.securityDeposit,
          ),
          // const Divider(color: Color(0xffe5e5e5)),
          // _row(
          //   'One-Time Service Fee',
          //   '\$${b.serviceFee}',
          //   ProjectImages.oneTimeService,
          // ),
          const Divider(color: Color(0xffe5e5e5)),
          Row(
            children: [
              Text(
                'Total Paid',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textColor,
                ),
              ),
              const Spacer(),

              Text(
                'XAF ${formatPrice(b.totalAmount)}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // _infoBox(),
          // Row(
          //   children: [
          //     Text('Total Due Today', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
          //     const Spacer(),
          //     Obx(() => Text('\$${c.totalDueToday}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColor.primaryColor))),
          //   ],
          // ),
        ],
      ),
    );
  }

  String formatRentUnit(String? unit) {
    if (unit == null || unit.isEmpty) return 'Month';

    return unit
        .replaceFirst('per_', '')
        .split('_')
        .map((e) => e[0].toUpperCase() + e.substring(1).toLowerCase())
        .join(' ');
  }

  Widget _row(String label, String value, String icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                SvgPicture.asset(icon, width: 13, height: 13),
                SizedBox(width: 5),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColor.textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColor.textColor,
            ),
          ),
        ],
      ),
    );
  }

  // Widget _row(String label, String value) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 10),
  //     child: Row(
  //       children: [
  //         Expanded(child: Text(label, style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xff6B7280)))),
  //         Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
  //       ],
  //     ),
  //   );
  // }

  Widget _nextStepsBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffF4F7FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            ProjectImages.msgBottom,
            width: 22,
            height: 22,
            color: AppColor.primaryColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What happens next?',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'The landlord will contact you within 24 hours. You can message the landlord and discuss the move-in details.',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    height: 1.4,
                    color: AppColor.textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _landlordSection(TenantBookingConfirmedController c) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.2),
            blurRadius: 4,
            offset: Offset(5, 3),
          ),
        ],
        // border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Landlord Contact",
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColor.textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child:
                c.listingDetail.value?.owner?.profilePicUrl==null?
                Container(
                  decoration: BoxDecoration(color: AppColor.greyColor),
                  child: Padding(
                    padding: const EdgeInsets.all(13.0),
                    child: Icon(
                      Icons.image_not_supported,
                      size: 45,
                      color: AppColor.whiteColor,
                    ),
                  ),
                ):
                Image.network(
                  AppConstant.imageUrl +
                      c.listingDetail.value!.owner!.profilePicUrl.toString(),
                  width: 65,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: BoxDecoration(color: AppColor.greyColor),
                      child: Padding(
                        padding: const EdgeInsets.all(13.0),
                        child: Icon(
                          Icons.image_not_supported,
                          size: 45,
                          color: AppColor.whiteColor,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // CircleAvatar(
              //   radius: 28,
              //   backgroundImage: AssetImage(ProjectImages.chatPerson),
              // ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                c.listingDetail.value?.owner?.name==null?
                    "N/A":
                          c.listingDetail.value!.owner!.name.toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        // const SizedBox(width: 6),
                        // Text(
                        //   'Verified Landlord',
                        //   style: GoogleFonts.poppins(
                        //     fontSize: 10,
                        //     color: AppColor.primaryColor,
                        //   ),
                        // ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Text(
                        //   'Member since April 2026',
                        //   style: GoogleFonts.poppins(
                        //     fontSize: 10,
                        //     color: AppColor.textColor,
                        //     fontWeight: FontWeight.w500,
                        //   ),
                        // ),
                        Text(
                          'Member since ${ c.listingDetail.value?.owner?.createdAt==null?"N/A":DateFormat('MMMM yyyy').format(DateTime.parse(c.listingDetail.value!.owner!.createdAt.toString()))}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColor.textColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 5,),
                        Row(
                          children: [
                            InkWell(
                              onTap: c.goToMessage,
                              child: SvgPicture.asset(
                                ProjectImages.landlordContact,
                                width: 20,
                                height: 20,
                              ),
                            ),
                            SizedBox(width: 15),
                            InkWell(
                              onTap: () {
                                c.callNumber(
                                  c.listingDetail.value!.owner!.mobile
                                      .toString(),
                                );
                              },
                              child: SvgPicture.asset(
                                ProjectImages.call,
                                width: 20,
                                height: 20,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Row(
                    //   children: [
                    //     const Icon(
                    //       Icons.star,
                    //       color: Color(0xffFBBF24),
                    //       size: 14,
                    //     ),
                    //     Text(
                    //       ' 4.9 ',
                    //       style: GoogleFonts.poppins(
                    //         fontSize: 12,
                    //         fontWeight: FontWeight.w600,
                    //         color: AppColor.textColor,
                    //       ),
                    //     ),
                    //     Text(
                    //       '(18 reviews)',
                    //       style: GoogleFonts.poppins(
                    //         fontSize: 10,
                    //         fontWeight: FontWeight.w500,
                    //         color: AppColor.textColor,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                  ],
                ),
              ),
              // _iconCircle(Icons.chat_bubble_outline, c.goToMessage),
              // const SizedBox(width: 8),
              // _iconCircle(Icons.phone_outlined, () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconCircle(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColor.primaryColor,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}
