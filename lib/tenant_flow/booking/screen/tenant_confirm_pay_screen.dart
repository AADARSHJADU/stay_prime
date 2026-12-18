import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/booking/controller/tenant_confirm_pay_controller.dart';
import 'package:stay_prime/tenant_flow/widgets/tenant_design_calendar.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

class TenantConfirmPayScreen extends StatelessWidget {
  TenantConfirmPayScreen({super.key});

  final TenantConfirmPayController controller = Get.put(TenantConfirmPayController());

  @override
  Widget build(BuildContext context) {
    final c = controller;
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
        title: Text('Confirm And Pay', style: GoogleFonts.poppins(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _propertyCard(c),
            const SizedBox(height: 16),
            // Row(
            //   children: [
            //     Expanded(child: _dateField(c, true)),
            //     const SizedBox(width: 10),
            //     Expanded(child: _dateField(c, false)),
            //   ],
            // ),
            // Obx(() {
            //   if (c.showCheckInCalendar.value) {
            //     return Padding(
            //       padding: const EdgeInsets.only(top: 12),
            //       child: TenantDesignCalendar(
            //         focusedMonth: c.checkInMonth.value,
            //         selectedDate: c.checkInDate.value,
            //         onDaySelected: c.selectCheckIn,
            //         onMonthChanged: (m) => c.checkInMonth.value = m,
            //       ),
            //     );
            //   }
            //   if (c.showCheckOutCalendar.value) {
            //     return Padding(
            //       padding: const EdgeInsets.only(top: 12),
            //       child: TenantDesignCalendar(
            //         focusedMonth: c.checkOutMonth.value,
            //         selectedDate: c.checkOutDate.value,
            //         onDaySelected: c.selectCheckOut,
            //         onMonthChanged: (m) => c.checkOutMonth.value = m,
            //       ),
            //     );
            //   }
            //   return const SizedBox.shrink();
            // }),
            // const SizedBox(height: 16),
            _reservationCard(c),

            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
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
                    'What happens next?',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textColor,
                    ),
                  ),

                  const SizedBox(height: 28),

                  _step(
                    icon: ProjectImages.right,
                    iconBg: const Color(0xff2563EB),
                    iconColor: Colors.white,
                    title: 'Your Payment is secured',
                    subtitle: "We’ll hold your payment securely.",
                  ),

                  _step(
                    icon: ProjectImages.msgBottom,
                    iconBg: const Color(0xffE5E7EB),
                    iconColor: const Color(0xff9CA3AF),
                    title: 'Landlord will contact you',
                    subtitle:
                    'The landlord will reach out to you within 24 hours.',
                  ),

                  _step(
                    icon: ProjectImages.smallKey,
                    iconBg: const Color(0xffE5E7EB),
                    iconColor: const Color(0xff9CA3AF),
                    title: 'Move in and enjoy',
                    subtitle:
                    'On the move-in date, you can start living in your new home.',
                    isLast: true,
                  ),
                ],
              ),
            ),
            /* Container(
             padding: EdgeInsets.symmetric(horizontal: 10,vertical: 15),
             decoration: BoxDecoration(
                 color: Colors.white,
                 borderRadius: BorderRadius.circular(10),
                 boxShadow: [
                   BoxShadow(
                       color: AppColor.blackColor.withOpacity(0.1),
                       blurRadius: 4,
                       offset: Offset(5, 3)
                   )
                 ]
             ),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Text('What happens next?', style: GoogleFonts.poppins(fontSize: 12,
                     fontWeight: FontWeight.w600,color: AppColor.textColor)),
                 const SizedBox(height: 12),
                 _step(1, 'Your Payment is secured.'),
                 _step(2, 'Landlord will contact you.'),
                 _step(3, 'Move in and enjoy.'),
               ],
             ),
           ),*/
            const SizedBox(height: 16),
            Obx(
              () => Row(
                // crossAxisAlignment: CrossAxisAlignment.start,
                // mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Checkbox(
                    value: c.agreedToTerms.value,
                    onChanged: (v) => c.agreedToTerms.value = v ?? false,
                    activeColor: AppColor.primaryColor,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'I agree to the ',
                            style: GoogleFonts.poppins(fontSize: 11, height: 1.4,
                                color: AppColor.textColor,fontWeight: FontWeight.w500),
                          ),
                          Text(
                            'Terms of Service',
                            style: GoogleFonts.poppins(fontSize: 11, height: 1.4,
                                color: AppColor.primaryColor,fontWeight: FontWeight.w500),
                          ),
                          Text(
                            ' and ',
                            style: GoogleFonts.poppins(fontSize: 11, height: 1.4,
                                color: AppColor.textColor,fontWeight: FontWeight.w500),
                          ),

                        ],
                      ),
                      Text(
                        ' Privacy Policy',
                        style: GoogleFonts.poppins(fontSize: 11, height: 1.4,
                            color: AppColor.primaryColor,fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Material(
                color: AppColor.primaryColor,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: c.isBookingLoading.value ? null : c.confirmAndPay,
                  borderRadius: BorderRadius.circular(5),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: c.isBookingLoading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              c.isLongStay
                                  ? 'Confirm Booking & Chat'
                                  : 'Confirm & Pay XAF ${(double.tryParse(c.totalDueToday.toString()) ?? 0).toInt()}',
                              style: GoogleFonts.poppins(
                                color: AppColor.whiteColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  c.isLongStay
                      ? Icons.chat_bubble_outline
                      : Icons.lock_outline,
                  size: 14,
                  color: AppColor.textColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    c.isLongStay
                        ? 'No advance payment needed • Connect directly with landlord'
                        : 'Encrypted & 100% Secure Payments',
                    textAlign: TextAlign.start,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColor.textColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _step({
    required String icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Column(
          //   children: [
          //     SvgPicture.asset(icon,width: 15,height: 15,color: isLast?Color(0xffD0D0D0):null,),
          //     if (!isLast)
          //       Expanded(
          //         child: Container(
          //           width: 1.5,
          //           margin: const EdgeInsets.symmetric(vertical: 6),
          //           color: Color(0xffD0D0D0),
          //         ),
          //       ),
          //   ],
          // ),

          // const SizedBox(width: 16),
          Column(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Center(
                  child: SvgPicture.asset(
                    icon,
                    width: 15,
                    height: 15,
                    color: isLast ? const Color(0xffD0D0D0) : null,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    color: const Color(0xffD0D0D0),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColor.textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColor.textColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _propertyCard(TenantConfirmPayController c) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: AppColor.blackColor.withOpacity(0.1),
                blurRadius: 4,
                offset: Offset(5, 3)
            )
          ]
        // border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Row(
        children: [
          if (c.imageAsset.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(c.imageAsset, width: 90, height: 80, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.image_not_supported,size: 50,);
                },
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(color:AppColor.textColor,fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SvgPicture.asset(ProjectImages.location,color:AppColor.textColor,width: 10,height: 15,),
                    SizedBox(width: 8,),
                    Expanded(child: Text(c.address, style: GoogleFonts.poppins(fontSize: 10, color:AppColor.textColor,fontWeight: FontWeight.w500))),
                  ],
                ),
                const SizedBox(height: 6),
               Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Row(
                     children: [
                       SvgPicture.asset(ProjectImages.room,width: 11,height: 11,color: AppColor.blackColor,),
                       SizedBox(width: 5,),
                       Text(c.beds, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,color: AppColor.textColor)),
                     ],
                   ),
                   SizedBox(
                     height: 10,
                     child: VerticalDivider(
                       color: AppColor.blackColor,
                       thickness: 1,
                       width: 1,
                     ),
                   ),
                   Row(
                     children: [
                       SvgPicture.asset(ProjectImages.bath,width: 11,height: 11,color: AppColor.blackColor,),
                       SizedBox(width: 5,),
                       Text("${c.baths} Bath", style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,color: AppColor.textColor)),
                     ],
                   ),
                   SizedBox(
                     height: 10,
                     child: VerticalDivider(
                       color: AppColor.blackColor,
                       thickness: 1,
                       width: 1,
                     ),
                   ),

                   Row(
                     children: [
                       SvgPicture.asset(ProjectImages.home,width: 11,height: 11,color: AppColor.blackColor,),
                       SizedBox(width: 5,),
                       Text("${double.tryParse(c.sqft ?? "0")?.toInt() ?? 0} Sqft", style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,color: AppColor.textColor)),
                     ],
                   ),
                   // SizedBox(
                   //   height: 10,
                   //   child: VerticalDivider(
                   //     color: AppColor.blackColor,
                   //     thickness: 1,
                   //     width: 1,
                   //   ),
                   // ),

                 ],
               ),
                SizedBox(height: 8,),
                Row(
                  children: [
                    SvgPicture.asset(ProjectImages.room,width: 11,height: 11,color: AppColor.blackColor,),
                    SizedBox(width: 5,),
                    Text(c.furnished, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,color: AppColor.textColor)),
                  ],
                ),
                // Text('${c.beds} | ${c.baths} | ${c.sqft} | ${c.furnished}', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField(TenantConfirmPayController c, bool isCheckIn) {
    return Obx(
      () => InkWell(
        onTap: () {
          c.showCheckOutCalendar.value = false;
          c.showCheckInCalendar.value = isCheckIn ? !c.showCheckInCalendar.value : false;
          if (!isCheckIn) {
            c.showCheckInCalendar.value = false;
            c.showCheckOutCalendar.value = !c.showCheckOutCalendar.value;
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isCheckIn ? 'Check In' : 'Check Out',
                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500,color: AppColor.textColor)),
              SizedBox(height: 5,),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              // decoration: BoxDecoration(
              //   color: Colors.white,
              //   borderRadius: BorderRadius.circular(10),
              //   border: Border.all(color: const Color(0xffE5E7EB)),
              // ),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                        color: AppColor.blackColor.withOpacity(0.2),
                        blurRadius: 4,
                        offset: Offset(5, 3)
                    )
                  ]
                // border: Border.all(color: const Color(0xffE5E7EB)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCheckIn ? c.checkInLabel : c.checkOutLabel,
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500,color: AppColor.textColor),
                        ),
                      ],
                    ),
                  ),
                  SvgPicture.asset(ProjectImages.checkIn,width: 12,height: 12,)
                  // Icon(Icons.calendar_today_outlined, color: AppColor.blackColor, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reservationCard(TenantConfirmPayController c) {
    return Container(
      padding: const EdgeInsets.all(14),
      // decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xffE5E7EB))),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
                color: AppColor.blackColor.withOpacity(0.1),
                blurRadius: 4,
                offset: Offset(5, 3)
            )
          ]
        // border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Reservation Details",
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontWeight: FontWeight.w600,
            fontSize: 12
          ),
          ),
          SizedBox(height: 8,),
          _row('Move - In Date',c.moveInDate,ProjectImages.shortDay),
          const Divider(color: Color(0xffe5e5e5),),
          _row('Minimum Stay', c.stayType,ProjectImages.minimumStay),
          const Divider(color: Color(0xffe5e5e5),),
          _row('Lease Type', c.leaseType,ProjectImages.leaseType),
          const Divider(color: Color(0xffe5e5e5),),
          // _row('Monthly Rent', '\$${c.monthlyRent}',ProjectImages.monthlyRent),
          // const Divider(color: Color(0xffe5e5e5),),
          _row('Security Deposit', 'XAF ${double.tryParse(c.securityDeposit ?? "0")?.toInt() ?? 0}',ProjectImages.securityDeposit),
          // const Divider(color: Color(0xffe5e5e5),),
          // _row('One-Time Service Fee', '\$${c.serviceFee}',ProjectImages.oneTimeService),
          const Divider(color: Color(0xffe5e5e5),),
          Row(
            children: [
              Text(
                'Total Due Today',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textColor
                ),
              ),
              const Spacer(),

              Text(
                'XAF ${(double.tryParse(c.totalDueToday.toString()) ?? 0).toInt()}',
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _infoBox(c),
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

  Widget _row(String label, String value,String icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Expanded(child: Row(
            children: [
              SvgPicture.asset(icon,width: 13,height: 13,),
              SizedBox(width: 5,),
              Text(label, style: GoogleFonts.poppins(fontSize: 12, color: AppColor.textColor,fontWeight: FontWeight.w500)),
            ],
          )),
          Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500,color: AppColor.textColor,)),
        ],
      ),
    );
  }

  Widget _infoBox(TenantConfirmPayController c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xffF4F7FF), borderRadius: BorderRadius.circular(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(ProjectImages.charged, width: 22, height: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.isLongStay
                      ? 'No advance charge today.'
                      : 'You will only be charged today.',
                  style: GoogleFonts.poppins(fontSize: 12, color: AppColor.primaryColor, height: 1.4,fontWeight: FontWeight.w500),
                ),
                Text(
                  c.isLongStay
                      ? 'Booking request is sent directly. You can discuss details and arrange payment directly with the landlord in chat.'
                      : 'The monthly rent will be paid directly to the landlord after you move in.',
                  style: GoogleFonts.poppins(fontSize: 9, color: AppColor.textColor, height: 1.4,fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget _step(int n, String text) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 12),
  //     child: Row(
  //       children: [
  //         CircleAvatar(
  //           radius: 14,
  //           backgroundColor: AppColor.primaryColor,
  //           child: Text('$n', style: GoogleFonts.poppins(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
  //         ),
  //         const SizedBox(width: 12),
  //         Expanded(child: Text(text, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500))),
  //       ],
  //     ),
  //   );
  // }
}
