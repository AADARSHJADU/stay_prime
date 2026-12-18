import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/controller/profile_notification_controller.dart';
import 'package:stay_prime/landlord_flow/profile/widgets/profile_sub_app_bar.dart';
import 'package:stay_prime/utils/app_color.dart';

class TenantProfileNotificationScreen extends StatelessWidget {
  TenantProfileNotificationScreen({super.key});

  final ProfileNotificationController controller = Get.put(ProfileNotificationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: profileSubAppBar('Notification'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          Text(
            'Your bookings',
            style: GoogleFonts.poppins(
              color: AppColor.textColor,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Obx(
            () => _notificationTile(
              title: 'Latest Updates',
              description:
                  'Information on Confirmation, Upcoming and Cancelled booking',
              value: controller.latestUpdates.value,
              onChanged: controller.toggleLatestUpdates,
            ),
          ),
          const SizedBox(height: 20),
          Obx(
            () => _notificationTile(
              title: 'Future Offers',
              description: 'Price Reductions, Special Promotions, Value Deals',
              value: controller.futureOffers.value,
              onChanged: controller.toggleFutureOffers,
            ),
          ),
          const SizedBox(height: 20),
          Obx(
            () => _notificationTile(
              title: 'Reviews',
              description: 'Submit Feedback, Add Images, Share Your Thoughts',
              value: controller.reviews.value,
              onChanged: controller.toggleReviews,
            ),
          ),
        ],
      ),
    );
  }

  Widget _notificationTile({
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black54.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    color: const Color(0xff535669),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 42,
            height: 30,
            child: FittedBox(
              fit: BoxFit.fill,
              child: Switch(
                value: value,
                onChanged: onChanged,

                activeColor: Colors.white,
                activeTrackColor: AppColor.primaryColor,

                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xffC8C8C8),

                trackOutlineColor:
                MaterialStateProperty.all(Colors.transparent),

                trackOutlineWidth:
                MaterialStateProperty.all(0),

                materialTapTargetSize:
                MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          )
          // Switch(
          //   value: value,
          //   onChanged: onChanged,
          //   activeColor: AppColor.primaryColor,
          //   inactiveTrackColor: Color(0xffC8C8C8),
          // ),
        ],
      ),
    );
  }
}
