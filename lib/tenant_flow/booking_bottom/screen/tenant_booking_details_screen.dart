import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/tenant_booking_details_controller.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/widgets/tenant_booking_summary_card.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';

import '../../dashboard/screen/tenant_home_screen.dart';

class TenantBookingDetailsScreen extends StatelessWidget {
  TenantBookingDetailsScreen({super.key});

  final TenantBookingDetailsController controller =
      Get.put(TenantBookingDetailsController());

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
          'Booking Details',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: c.onHelp,
            icon: SvgPicture.asset(
              ProjectImages.help,
              width: 16,
              height: 16,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
            label: Text(
              'Help',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body:
      Obx((){
        return c.isLoading.value?
        Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,)):
        ListView(
          padding: const EdgeInsets.fromLTRB(9, 16, 9, 24),
          children: [
            TenantBookingSummaryCard(booking: b, listingDetail:c.listingDetail.value!,),
            // TenantBookingSummaryCard(booking: b),
            // const SizedBox(height: 16),
            // _sectionTitle('Booking Status'),
            const SizedBox(height: 15),
            _statusStepper(c),
            const SizedBox(height: 16),

            _infoCard([
              _sectionTitle('Move-in Information'),
              const SizedBox(height: 10),
              _infoRow(ProjectImages.shortDay, 'Move-in Date',DateFormat('dd MMMM yyyy').format(
                DateTime.parse(c.listingDetail.value!.availableFrom.toString()),
              )),
              // Divider(color: Color(0xffe5e5e5),),
              // _infoRow(ProjectImages.minimumStay, 'Check In Time', '2:00 Pm - 5:00 Pm'),
              // Divider(color: Color(0xffe5e5e5),),
              // _infoRow(ProjectImages.smallKey, 'Key Handover', 'In-Person Handover'),
              // Divider(color: Color(0xffe5e5e5),),
              // _infoRow(ProjectImages.apartment, 'Building / Unit', 'Unit 12B, 12th Floor'),
              // Divider(color: Color(0xffe5e5e5),),
              // _infoRow(
              //   ProjectImages.info,
              //   'Special Instructions',
              //   'Ring the doorbell at unit 12 B.\nSteve will be there to welcome you',
              //   multiline: true,
              // ),
            ]),
            const SizedBox(height: 16),
            _paymentCard(b),
            const SizedBox(height: 16),

            // _documentsCard(c),
            // const SizedBox(height: 16),

            _landlordCard(c, b),
            const SizedBox(height: 20),
            // _cancelButton(c),
          ],
        );

      }),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColor.textColor,
      ),
    );
  }

  // Widget _statusStepper(TenantBookingDetailsController c) {
  //   return Container(
  //     padding: const EdgeInsets.all(14),
  //     decoration: _cardDecoration(),
  //     child: Column(
  //       children: List.generate(c.statusSteps.length, (index) {
  //         final step = c.statusSteps[index];
  //         final isLast = index == c.statusSteps.length - 1;
  //         return Row(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Column(
  //               children: [
  //                 Icon(
  //                   step.completed
  //                       ? Icons.check_circle
  //                       : Icons.radio_button_off,
  //                   color: AppColor.primaryColor,
  //                   size: 22,
  //                 ),
  //                 if (!isLast)
  //                   Container(
  //                     width: 2,
  //                     height: 36,
  //                     color: AppColor.primaryColor.withOpacity(0.3),
  //                   ),
  //               ],
  //             ),
  //             const SizedBox(width: 12),
  //             Expanded(
  //               child: Padding(
  //                 padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text(
  //                       step.title,
  //                       style: GoogleFonts.poppins(
  //                         fontSize: 12,
  //                         fontWeight: FontWeight.w600,
  //                         color: AppColor.textColor,
  //                       ),
  //                     ),
  //                     Text(
  //                       step.date,
  //                       style: GoogleFonts.poppins(
  //                         fontSize: 10,
  //                         color: const Color(0xff7E7E7E),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ],
  //         );
  //       }),
  //     ),
  //   );
  // }
  Widget _statusStepper(TenantBookingDetailsController c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Booking status",
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColor.textColor,
            ),
          ),

          const SizedBox(height: 20),

          /// Stepper
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              c.statusSteps.length,
                  (index) {
                final step = c.statusSteps[index];
                final isCompleted = step.completed;
                final isLast = index == c.statusSteps.length - 1;

                return Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          /// Left line
                          if (index != 0)
                            Expanded(
                              child: Container(
                                height: 2,
                                color: const Color(0xff2563EB),
                              ),
                            ),

                          /// Circle
                          Container(
                            height: 25,
                            width: 25,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCompleted
                                  ? const Color(0xff2563EB)
                                  : Colors.white,
                              border: Border.all(
                                color: const Color(0xff2563EB),
                                width: 3,
                              ),
                            ),
                            child: isCompleted
                                ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 15,
                            )
                                : null,
                          ),

                          /// Right line
                          if (!isLast)
                            Expanded(
                              child: Container(
                                height: 2,
                                color: const Color(0xff2563EB),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Padding(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          children: [
                            Text(
                              step.title,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textColor,
                              ),
                            ),
                            // const SizedBox(height: 4),
                            //
                            // Text(
                            //   step.date,
                            //   textAlign: TextAlign.center,
                            //   style: GoogleFonts.poppins(
                            //     fontSize: 10,
                            //     fontWeight: FontWeight.w500,
                            //     color: AppColor.textColor,
                            //   ),
                            // ),
                          ],
                        ),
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

  Widget _infoCard(List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows),
    );
  }

  Widget _infoRow(
    String icon,
    String label,
    String value, {
    bool multiline = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(icon, width: 12, height: 12,color: AppColor.blackColor,),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color:AppColor.textColor,
                    fontWeight: FontWeight.w600
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textColor,
                  ),
                  maxLines: multiline ? 4 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
 Widget documentRow(
    String icon,
    String label,
    String value, ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(icon, width: 12, height: 12,color: AppColor.blackColor,),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color:AppColor.textColor,
                    fontWeight: FontWeight.w600
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColor.primaryColor,
                  ),

                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard(dynamic b) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Payment Summary'),
          const SizedBox(height: 10),
          // _payRow('Monthly Rent', '\$${b.monthlyRent}',ProjectImages.monthlyRent),
          // Divider(color: Color(0xffe5e5e5),),
          _payRow('Security Deposit', 'XAF ${formatPrice(controller.listingDetail.value!.securityDeposit.toString())}',ProjectImages.securityDeposit),
          // Divider(color: Color(0xffe5e5e5),),
          // _payRow('One-Time Service Fee', '\$${b.serviceFee}',ProjectImages.oneTimeService),
          Divider(color: Color(0xffe5e5e5),),
          Row(
            children: [
              Text(
                'Total Paid',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textColor,
                ),
              ),
              const Spacer(),
              Text(
                'XAF ${formatPrice(controller.listingDetail.value!.rentPrice.toString())}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _payRow(String label, String value,String icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          SvgPicture.asset(icon,width: 12,height: 12,color: AppColor.blackColor,),
          SizedBox(width: 10,),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 11, color:AppColor.textColor,fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColor.textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _documentsCard(TenantBookingDetailsController c) {
    final docs = ['Rental Agreement', 'House Rules', 'Payment Receipt'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Documents'),
          const SizedBox(height: 10),
          documentRow(ProjectImages.leaseType, "Rental Agreement", "View"),
          Divider(color: Color(0xffe5e5e5),),
          documentRow(ProjectImages.leaseType, "House Rules", "View"),
          Divider(color: Color(0xffe5e5e5),),
          documentRow(ProjectImages.leaseType, "Payment Receipt", "View"),
        ],
        // children: docs.map((doc) {
        //   return ListTile(
        //     contentPadding: EdgeInsets.zero,
        //     title: Text(
        //       doc,
        //       style: GoogleFonts.poppins(
        //         fontSize: 12,
        //         fontWeight: FontWeight.w500,
        //         color: AppColor.textColor,
        //       ),
        //     ),
        //     trailing: GestureDetector(
        //       onTap: () => c.viewDocument(doc),
        //       child: Text(
        //         'View',
        //         style: GoogleFonts.poppins(
        //           fontSize: 12,
        //           fontWeight: FontWeight.w600,
        //           color: AppColor.primaryColor,
        //         ),
        //       ),
        //     ),
        //   );
        // }).toList(),
      ),
    );
  }

  Widget _landlordCard(TenantBookingDetailsController c, dynamic b) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Landlord Contact'),
          const SizedBox(height: 10),
          Row(
            children: [

              ClipOval(
                child: c.listingDetail.value?.owner?.profilePicUrl != null && c.listingDetail.value!.owner!.profilePicUrl!.isNotEmpty
                    ? Image.network(
                AppConstant.imageUrl+ c.listingDetail.value!.owner!.profilePicUrl.toString(),
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;

                    return const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return ClipOval(
                      child: Image.asset(
                        ProjectImages.personImg,
                        fit: BoxFit.cover,
                        width: 40,
                        height: 40,
                      ),
                    );
                  },
                )
                    : Image.asset(
                  ProjectImages.personImg,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),

              // CircleAvatar(
              //   radius: 26,
              //   backgroundImage: AssetImage(b.imageAsset),
              // ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          c.listingDetail.value!.owner!.name.toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColor.textColor,
                          ),
                        ),
                        SizedBox(width: 10,),
                        // Text(
                        //   'Verified Landlord',
                        //   style: GoogleFonts.poppins(
                        //     fontSize: 10,
                        //     color: AppColor.primaryColor,
                        //     fontWeight: FontWeight.w500,
                        //   ),
                        // ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Member since ${DateFormat('MMMM yyyy').format(
                            DateTime.parse(c.listingDetail.value!.owner!.createdAt.toString()),
                          )}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColor.textColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: (){
                                print(c.listingDetail.value!.enquiryId);
                                c.messageLandlord();
                              },
                                // onTap: c.messageLandlord,
                                child: SvgPicture.asset(ProjectImages.landlordContact,width: 20,height: 20,)),
                            SizedBox(width: 15,),
                            InkWell(
                                onTap: (){
                                  c.callNumber(c.listingDetail.value!.owner!.mobile.toString());
                                },
                                child: SvgPicture.asset(ProjectImages.call,width: 20,height: 20,color: AppColor.primaryColor,))
                          ],
                        )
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
              // _circleAction(ProjectImages.msgBottom, c.messageLandlord),
              // const SizedBox(width: 8),
              // _circleAction(ProjectImages.call, c.callLandlord),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circleAction(String icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xffF4F7FF),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: SvgPicture.asset(icon, width: 18, height: 18),
        ),
      ),
    );
  }

  Widget _cancelButton(TenantBookingDetailsController c) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: c.cancelBooking,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xffFF2525)),
          ),
          child: Text(
            'Cancel Booking',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xffFF2525),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}
