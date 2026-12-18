import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/controller/booking_bottom_controller.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/model/get_tenant_booking_model.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

class BookingBottom extends StatelessWidget {
  BookingBottom({super.key});

  // final BookingBottomController controller = Get.put(BookingBottomController());
  final BookingBottomController controller =
      Get.isRegistered<BookingBottomController>()
      ? Get.find<BookingBottomController>()
      : Get.put(BookingBottomController() /* permanent: true*/);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      body: Column(
        children: [
          _buildHeader(context, controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: 3,
                  ),
                );
              }
              // if (controller.getTenantBooking.isEmpty) {
              //   return Center(
              //     child: Text(
              //       'No bookings found',
              //       style: GoogleFonts.poppins(
              //         fontSize: 13,
              //         color: AppColor.textColor,
              //       ),
              //     ),
              //   );
              // }
              return RefreshIndicator(
                strokeWidth: 2,
                color: AppColor.primaryColor,
                onRefresh: () => controller.getTenantBookings(),
                child: controller.getTenantBooking.isEmpty
                    ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: Center(
                        child: Text(
                          "No bookings found",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColor.textColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
                    : ListView.separated(
                  // controller: controller.scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  // itemCount: controller.getTenantBooking.length + 1,
                  itemCount: controller.getTenantBooking.length +
                      (controller.isLoadingMore.value ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, index) {
                    if (index == controller.getTenantBooking.length) {
                      if (controller.isLoadingMore.value) {
                        return  Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: SizedBox.shrink()),
                        );
                      }
                    }
                    return _bookingCard(
                      controller,
                      controller.getTenantBooking[index],
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, BookingBottomController c) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 12,
        16,
        16,
      ),
      color: AppColor.primaryColor,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'Bookings',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          Positioned(
            right: 0,
            child: GestureDetector(
              onTap: c.onNotifications,
              child: SvgPicture.asset(
                ProjectImages.notificationIconTenant,
                width: 22,
                height: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookingCard(BookingBottomController c, Items item) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    c.imageUrlFor(item),
                    width: 100,
                    height: 65,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Image.asset(
                      ProjectImages.propertyImg,
                      width: 100,
                      height: 65,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        c.titleLabel(item),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textColor,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          SvgPicture.asset(
                            ProjectImages.location,
                            width: 12,
                            height: 12,
                            color: AppColor.textColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              c.addressLabel(item),
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: AppColor.textColor,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: _infoColumn(
                    ProjectImages.shortDay,
                    'Available From',
                    c.availableFromLabel(item),
                  ),
                ),
                Expanded(
                  child: _infoColumn(
                    ProjectImages.minimumStay,
                    'Stay Type',
                    c.stayTypeLabel(item),
                  ),
                ),
                Expanded(
                  child: _infoColumn(
                    ProjectImages.dollor,
                    'Rent',
                    c.rentLabel(item),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _actionButtons(c, item),
          ),
        ],
      ),
    );
  }

  Widget _infoColumn(String icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              icon,
              width: 14,
              height: 14,
              color: const Color(0xff7E7E7E),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: const Color(0xff7E7E7E),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColor.textColor,
          ),
        ),
      ],
    );
  }

  Widget _actionButtons(BookingBottomController c, Items item) {
    return Row(
      children: [
        Expanded(
          child: _outlinedBtn(
            'Add Review',
            () => c.addReview(item),
          ),
        ),
        const SizedBox(width: 10),
        item.invoicePaymentId == null ? SizedBox():
        Expanded(child: _filledBtn('Invoice', () => c.openInvoice(item),bg: Color(0xff284177))),
        const SizedBox(width: 10),
        Expanded(child: _filledBtn('View Details', () => c.viewDetails(item))),
      ],
    );
  }

  Widget _outlinedBtn(String label, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(3),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: AppColor.primaryColor),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: AppColor.primaryColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _filledBtn(String label, VoidCallback onTap, {Color? bg}) {
    return Material(
      color: bg ?? AppColor.primaryColor,
      borderRadius: BorderRadius.circular(3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(3),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// class BookingBottom extends StatelessWidget {
//   BookingBottom({super.key});
//
//   final BookingBottomController controller =
//       /*Get.isRegistered<BookingBottomController>()
//           ? Get.find<BookingBottomController>()
//           : */Get.put(BookingBottomController(),/* permanent: true*/);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xffF9FAFB),
//       body: Column(
//         children: [
//           _buildHeader(context, controller),
//           _buildTabBar(controller),
//           Expanded(
//             child: Obx(
//               () => ListView.separated(
//                 padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
//                 itemCount: controller.filteredBookings.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 14),
//                 itemBuilder: (_, index) => _bookingCard(
//                   controller,
//                   controller.filteredBookings[index],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildHeader(BuildContext context, BookingBottomController c) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.fromLTRB(
//         16,
//         MediaQuery.of(context).padding.top + 12,
//         16,
//         16,
//       ),
//       color: AppColor.primaryColor,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           Text(
//             'Bookings',
//             style: GoogleFonts.poppins(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           Positioned(
//             right: 0,
//             child: GestureDetector(
//               onTap: c.onNotifications,
//               child: SvgPicture.asset(
//                 ProjectImages.notificationIconTenant,
//                 width: 22,
//                 height: 22,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTabBar(BookingBottomController c) {
//     return Container(
//       color: AppColor.whiteColor,
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
//       child: Obx(
//         () => Container(
//           decoration: BoxDecoration(
//             color: const Color(0xffF6F7F8),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           padding: const EdgeInsets.all(4),
//           child: Row(
//             children: List.generate(BookingTab.values.length, (index) {
//               final selected = c.selectedTabIndex.value == index;
//               return Expanded(
//                 child: GestureDetector(
//                   onTap: () => c.selectTab(index),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     padding: const EdgeInsets.symmetric(vertical: 10),
//                     decoration: BoxDecoration(
//                       color: selected ? AppColor.primaryColor : Colors.transparent,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Text(
//                       c.tabLabel(BookingTab.values[index]),
//                       textAlign: TextAlign.center,
//                       style: GoogleFonts.poppins(
//                         color: selected ? AppColor.whiteColor : AppColor.textColor,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             }),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _bookingCard(BookingBottomController c, TenantBookingItem item) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColor.whiteColor,
//         borderRadius: BorderRadius.circular(10),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.06),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Stack(
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.asset(
//                         item.imageAsset,
//                         width: 100,
//                         height: 65,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           SizedBox(height: 8,),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   item.title,
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColor.textColor,
//                                     height: 1.3,
//                                   ),
//                                 ),
//                               ),
//
//                             ],
//                           ),
//                           const SizedBox(height: 6),
//                           Row(
//                             children: [
//                               SvgPicture.asset(
//                                 ProjectImages.location,
//                                 width: 12,
//                                 height: 12,
//                                 color: AppColor.textColor,
//                               ),
//                               const SizedBox(width: 4),
//                               Expanded(
//                                 child: Text(
//                                   item.address,
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 10,
//                                     color: AppColor.textColor,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: _infoColumn(
//                         ProjectImages.shortDay,
//                         'Move-in Date',
//                         item.moveInDate,
//                       ),
//                     ),
//                     Expanded(
//                       child: _infoColumn(
//                         ProjectImages.minimumStay,
//                         'Duration',
//                         item.duration,
//                       ),
//                     ),
//                     Expanded(
//                       child: _infoColumn(
//                         ProjectImages.dollor,
//                         'Rent',
//                         item.rent,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: _actionButtons(c, item),
//               ),
//             ],
//           ),
//           Positioned(
//             right: 0,
//             top: 0,
//             child: _statusBadge(item.status, c),)
//         ],
//       ),
//     );
//   }
//
//   Widget _statusBadge(BookingTab status, BookingBottomController c) {
//     Color bg;
//     Color textColor;
//     switch (status) {
//       case BookingTab.upcoming:
//         bg = const Color(0xffF4F7FF);
//         textColor = AppColor.primaryColor;
//         break;
//       case BookingTab.ongoing:
//         bg = const Color(0xffFFFCF4);
//         textColor = const Color(0xffFFAD22);
//         break;
//       case BookingTab.completed:
//         bg = const Color(0xffF7FFF4);
//         textColor = const Color(0xff159660);
//         break;
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.only(topRight: Radius.circular(10)),
//       ),
//       child: Text(
//         c.statusLabel(status),
//         style: GoogleFonts.poppins(
//           fontSize: 9,
//           fontWeight: FontWeight.w600,
//           color: textColor,
//         ),
//       ),
//     );
//   }
//
//   Widget _infoColumn(String icon, String label, String value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             SvgPicture.asset(icon, width: 14, height: 14,color: const Color(0xff7E7E7E),),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 9,
//                 color: const Color(0xff7E7E7E),
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ],
//         ),
//
//         const SizedBox(height: 2),
//         Text(
//           value,
//           textAlign: TextAlign.center,
//           maxLines: 2,
//           overflow: TextOverflow.ellipsis,
//           style: GoogleFonts.poppins(
//             fontSize: 10,
//             fontWeight: FontWeight.w600,
//             color: AppColor.textColor,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _actionButtons(BookingBottomController c, TenantBookingItem item) {
//     if (item.status == BookingTab.completed) {
//       return Row(
//         children: [
//           Expanded(
//             child: _outlinedBtn('Add Review', () => c.addReview(item)),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: _filledBtn(
//               'Invoice',
//               () => c.openInvoice(item),
//               bg: const Color(0xff284177),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: _filledBtn('Book Again', () => c.bookAgain(item)),
//           ),
//         ],
//       );
//     }
//
//     return Row(
//       children: [
//         Expanded(
//           child: _outlinedBtn('Message Landlord', () => c.messageLandlord(item)),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _filledBtn('View Details', () => c.viewDetails(item)),
//         ),
//       ],
//     );
//   }
//
//   Widget _outlinedBtn(String label, VoidCallback onTap) {
//     return Material(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(3),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(3),
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 10),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(3),
//             border: Border.all(color: AppColor.primaryColor),
//           ),
//           child: Text(
//             label,
//             textAlign: TextAlign.center,
//             style: GoogleFonts.poppins(
//               color: AppColor.primaryColor,
//               fontSize: 10,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _filledBtn(String label, VoidCallback onTap, {Color? bg}) {
//     return Material(
//       color: bg ?? AppColor.primaryColor,
//       borderRadius: BorderRadius.circular(3),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(3),
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 10),
//           alignment: Alignment.center,
//           child: Text(
//             label,
//             textAlign: TextAlign.center,
//             style: GoogleFonts.poppins(
//               color: Colors.white,
//               fontSize: 10,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
