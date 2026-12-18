import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/dashboard/screen/tenant_home_screen.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';

import '../../booking/model/get_tenant_booking_detail_model.dart';

class TenantBookingSummaryCard extends StatelessWidget {
  const TenantBookingSummaryCard({
    super.key,
    // required this.booking,
    required this.listingDetail,
    this.showBookingId = false,
    this.showMoveIn = false, required this.booking,
  });

  final TenantBookingArgs booking;
  final GetTenantBookingDetailDataModel listingDetail;
  final bool showBookingId;
  final bool showMoveIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ClipRRect(
          //   borderRadius: BorderRadius.circular(8),
          //   child: Image.network(
          //    AppConstant.imageUrl + listingDetail.images![0].imageUrl.toString(),
          //     // booking.imageAsset,
          //     width: 90,
          //     height: 80,
          //     fit: BoxFit.cover,
          //     errorBuilder: (_, __, ___) => Container(
          //       width: 90,
          //       height: 80,
          //       color: Colors.grey[200],
          //       child: const Icon(Icons.image_not_supported),
          //     ),
          //   ),
          // ),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              (listingDetail.images![0].imageUrl?.startsWith('http') ?? false)
                  ? listingDetail.images![0].imageUrl!
                  : AppConstant.imageUrl + listingDetail.images![0].imageUrl.toString(),
              width: 90,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 90,
                height: 80,
                color: Colors.grey[200],
                child: const Icon(Icons.image_not_supported),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  listingDetail.title.toString(),
                  // booking.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor,
                  ),
                ),
                const SizedBox(height: 4),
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
                        listingDetail.address1.toString(),
                        // booking.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColor.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                if (showMoveIn) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      SvgPicture.asset(ProjectImages.shortDay,width: 10,height: 10,),
                      SizedBox(width: 5,),
                      Text(
                        'Move-in: ${DateFormat('dd MMMM yyyy').format(
                          DateTime.parse(listingDetail.availableFrom.toString()),
                        )}',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textColor,
                        ),
                      ),
                    ],
                  ),
                ],
                if (showBookingId && booking.bookingId != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      SvgPicture.asset(ProjectImages.leaseType,width: 10,height: 10,),
                      SizedBox(width: 5,),
                      Text(
                        'Booking ID: ${booking.bookingId}',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textColor,
                        ),
                      ),
                    ],
                  ),
                ],
                if (!showMoveIn && !showBookingId) ...[
                  const SizedBox(height: 6),
                  _featureRow(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _chip(ProjectImages.room, listingDetail.roomDetails.toString()),
            _divider(),
            _chip(ProjectImages.bath, '${listingDetail.bathrooms.toString()} Bath'),
            _divider(),
            _chip(ProjectImages.home, '${formatPrice(listingDetail.propertyArea.toString())} Sqft'),
            // _divider(),

          ],
        ),
        SizedBox(height: 4,),
        _chip(ProjectImages.room, listingDetail.furnishingStatus.toString().capitalizeFirst.toString()),
      ],
    );
  }

  Widget _chip(String icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(icon, width: 11, height: 11, color: AppColor.blackColor),
        const SizedBox(width: 3),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 9,
            fontWeight: FontWeight.w500,
            color: AppColor.textColor,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return  Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: 10,
        child: VerticalDivider(color: AppColor.blackColor, thickness: 1, width: 1),
      ),
    );
  }
}
