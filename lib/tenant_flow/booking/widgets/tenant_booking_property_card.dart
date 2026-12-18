import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/booking/model/tenant_booking_args.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

class TenantBookingPropertyCard extends StatelessWidget {
  const TenantBookingPropertyCard({super.key, required this.booking, this.compact = false});

  final TenantBookingArgs booking;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(10),
        topRight: Radius.circular(10)
        ),
        // border: Border.all(color: const Color(0xffE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (booking.imageAsset.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                booking.imageAsset,
                width: compact ? 70 : 90,
                height: compact ? 64 : 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                      decoration: BoxDecoration(
                        color: AppColor.greyColor
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(11.0),
                        child: Icon(Icons.image_not_supported,size: 50,color: AppColor.whiteColor,),
                      ));
                },
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w700,
                    color: AppColor.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SvgPicture.asset(ProjectImages.location, width: 12, height: 12,color: AppColor.textColor,),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        booking.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 10,color: AppColor.textColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(ProjectImages.room,width: 11,height: 11,color: AppColor.blackColor,),
                        SizedBox(width: 5,),
                        Text(booking.beds, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,color: AppColor.textColor)),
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
                        Text("${booking.baths} Bath", style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,color: AppColor.textColor)),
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
                        Text("${(double.tryParse(booking.sqft.toString()) ?? 0).toInt()} Sqft", style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,color: AppColor.textColor)),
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
                    Text(booking.furnished, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500,color: AppColor.textColor)),
                  ],
                ),
                // Text(
                //   '${booking.beds} | ${booking.baths} | ${booking.sqft} | ${booking.furnished}',
                //   style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w500),
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
