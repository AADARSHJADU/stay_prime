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
          _buildFiltersSection(controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.getTenantBooking.isEmpty) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: 3,
                  ),
                );
              }
              final visibleBookings = controller.filteredBookings;
              return RefreshIndicator(
                strokeWidth: 2,
                color: AppColor.primaryColor,
                onRefresh: () => controller.getTenantBookings(forceRefresh: true),
                child: visibleBookings.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.55,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                                child: Text(
                                  controller.selectedStayType.value ==
                                          TenantStayTypeFilter.longStay
                                      ? 'No long stay bookings found'
                                      : 'No short stay bookings found',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppColor.textColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        controller: controller.scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        itemCount: visibleBookings.length +
                            (controller.isLoadingMore.value ? 1 : 0),
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 14),
                        itemBuilder: (_, index) {
                          if (index == visibleBookings.length) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColor.primaryColor,
                                  strokeWidth: 2.5,
                                ),
                              ),
                            );
                          }
                          return _bookingCard(
                            controller,
                            visibleBookings[index],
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

  Widget _buildFiltersSection(BookingBottomController c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Obx(() {
        final activeStay = c.selectedStayType.value;
        final activeStatus = c.selectedStatusFilter.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xffF3F4F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  _stayTypeTab(
                    label: 'Long Stay',
                    selected: activeStay == TenantStayTypeFilter.longStay,
                    onTap: () => c.selectStayType(TenantStayTypeFilter.longStay),
                  ),
                  _stayTypeTab(
                    label: 'Short Stay',
                    selected: activeStay == TenantStayTypeFilter.shortStay,
                    onTap: () =>
                        c.selectStayType(TenantStayTypeFilter.shortStay),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final opt in const [
                    (TenantBookingStatusFilter.all, 'All Status'),
                    (
                      TenantBookingStatusFilter.appliedPending,
                      'Applied / Pending'
                    ),
                    (TenantBookingStatusFilter.confirmed, 'Confirmed'),
                    (TenantBookingStatusFilter.completed, 'Completed'),
                    (TenantBookingStatusFilter.cancelled, 'Cancelled'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _statusFilterPill(
                        label: opt.$2,
                        selected: activeStatus == opt.$1,
                        onTap: () => c.selectStatusFilter(opt.$1),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _stayTypeTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColor.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? AppColor.whiteColor : const Color(0xff6B7280),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusFilterPill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColor.primaryColor : AppColor.whiteColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColor.primaryColor : const Color(0xffE5E7EB),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: selected ? AppColor.whiteColor : AppColor.textColor,
            ),
          ),
        ),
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
    final isLongStay = c.isLongStayItem(item);
    final appliedDate = c.appliedDateLabel(item);
    final statusBg = _statusBgColor(c.normalizedStatus(item));
    final statusFg = _statusFgColor(c.normalizedStatus(item));

    return Container(
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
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
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    c.statusBadgeLabel(item),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: statusFg,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isLongStay
                        ? const Color(0xffEEF2FF)
                        : const Color(0xffECFEFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isLongStay ? 'Long Stay' : 'Short Stay',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isLongStay
                          ? const Color(0xff4338CA)
                          : const Color(0xff0E7490),
                    ),
                  ),
                ),
                const Spacer(),
                if (appliedDate.isNotEmpty)
                  Text(
                    appliedDate,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: const Color(0xff7E7E7E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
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

  Color _statusBgColor(String status) {
    switch (status) {
      case 'confirmed':
        return const Color(0xffECFDF5);
      case 'completed':
        return const Color(0xffEFF6FF);
      case 'cancelled':
        return const Color(0xffFEF2F2);
      default:
        return const Color(0xffFEF3C7);
    }
  }

  Color _statusFgColor(String status) {
    switch (status) {
      case 'confirmed':
        return const Color(0xff15803D);
      case 'completed':
        return const Color(0xff1D4ED8);
      case 'cancelled':
        return const Color(0xffDC2626);
      default:
        return const Color(0xffB45309);
    }
  }

  Widget _actionButtons(BookingBottomController c, Items item) {
    final canReview = c.canReviewItem(item);
    final hasInvoice = (item.invoicePaymentId ?? '').isNotEmpty;

    return Row(
      children: [
        if (canReview) ...[
          Expanded(
            child: _outlinedBtn(
              'Add Review',
              () => c.addReview(item),
            ),
          ),
          const SizedBox(width: 10),
        ],
        if (hasInvoice) ...[
          Expanded(
            child: _filledBtn(
              'Invoice',
              () => c.openInvoice(item),
              bg: const Color(0xff284177),
            ),
          ),
          const SizedBox(width: 10),
        ],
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
