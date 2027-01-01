import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/tenant_flow/dashboard/screen/tenant_home_screen.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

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
    final images = listingDetail.images;
    final resolvedImage = (images != null && images.isNotEmpty)
        ? ListingUtils.resolveImageUrl(images.first.imageUrl)
        : '';
    final parsedAvailableFrom =
        DateTime.tryParse((listingDetail.availableFrom ?? '').trim());
    final moveInLabel = parsedAvailableFrom != null
        ? DateFormat('dd MMMM yyyy').format(parsedAvailableFrom)
        : ((booking.moveInDate.trim().isNotEmpty &&
                booking.moveInDate.trim() != '—')
            ? booking.moveInDate
            : 'Immediate');
    final displayTitle = (listingDetail.title ?? '').trim().isNotEmpty
        ? listingDetail.title!.trim()
        : booking.title;
    final displayAddress = (listingDetail.address1 ?? '').trim().isNotEmpty
        ? listingDetail.address1!.trim()
        : booking.address;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: resolvedImage.isNotEmpty
                ? Image.network(
                    resolvedImage,
                    width: 90,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _imageFallback(),
                  )
                : _imageFallback(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayTitle.isNotEmpty ? displayTitle : '—',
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
                        displayAddress.isNotEmpty ? displayAddress : '—',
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
                      SvgPicture.asset(
                        ProjectImages.shortDay,
                        width: 10,
                        height: 10,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Move-in: $moveInLabel',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (showBookingId && booking.bookingId != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      SvgPicture.asset(
                        ProjectImages.leaseType,
                        width: 10,
                        height: 10,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Booking ID: ${booking.bookingId}',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textColor,
                          ),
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

  Widget _imageFallback() {
    return Container(
      width: 90,
      height: 80,
      color: Colors.grey[200],
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }

  Widget _featureRow() {
    final roomLabel = (listingDetail.roomDetails ?? '').trim().isNotEmpty
        ? listingDetail.roomDetails!.trim()
        : '—';
    final bathLabel =
        listingDetail.bathrooms != null ? '${listingDetail.bathrooms} Bath' : '—';
    final rawArea = (listingDetail.propertyArea ?? '').trim();
    final areaLabel = rawArea.isNotEmpty ? '${formatPrice(rawArea)} Sqft' : '—';
    final rawFurnishing = (listingDetail.furnishingStatus ?? '').trim();
    final furnishingLabel = rawFurnishing.isNotEmpty
        ? (rawFurnishing.capitalizeFirst ?? rawFurnishing)
        : '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _chip(ProjectImages.room, roomLabel),
            _divider(),
            _chip(ProjectImages.bath, bathLabel),
            _divider(),
            _chip(ProjectImages.home, areaLabel),
          ],
        ),
        const SizedBox(height: 4),
        _chip(ProjectImages.room, furnishingLabel),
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
