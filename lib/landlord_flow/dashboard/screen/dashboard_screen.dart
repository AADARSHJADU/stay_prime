import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/dashboard/controller/dashboard_controller.dart';
import 'package:stay_prime/landlord_flow/inquiries/screen/inquires_screen.dart';
import 'package:stay_prime/landlord_flow/listing/screen/listing_screen.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_screen.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

import '../../listing/model/get_listing_model.dart';
import '../../profile/controller/profile_controller.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  // final DashboardController controller = Get.isRegistered<DashboardController>()
  //     ? Get.find<DashboardController>()
  //     : Get.put(DashboardController(), permanent: true);
  final ProfileController profileController = Get.put(ProfileController());
  final DashboardController controller = Get.put(DashboardController());

  static const Color _headerBg = Color(0xffF0F6FD);
  static const Color _statusBannerBg = Color(0xffEEF4FE);
  static const Color _listingsCardBg = Color(0xffEEF4FE);
  static const Color _inquiriesCardBg = Color(0xffECFDF5);
  static const Color _viewsCardBg = Color(0xffF5F3FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      body: SafeArea(
        child: Obx(() {
          return controller.isLoading.value
              ? Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: 3,
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(controller),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 16),
                            Obx(() {
                              final bool isPending =
                                  profileController.isVerified.toLowerCase() ==
                                  "pending";
                              return isPending
                                  ? _buildStatusBanner(controller)
                                  : SizedBox();
                            }),
                            const SizedBox(height: 16),
                            Obx(() {
                              if (controller.getListingList.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return controller.getListingList.first.status ==
                                      'pending'
                                  ? _buildListingStatusBanner()
                                  : const SizedBox.shrink();
                            }),
                            // Obx(() {
                            //   return controller.getListingList[0].status == 'pending'
                            //       ? _buildListingStatusBanner()
                            //       : SizedBox();
                            // }),
                            const SizedBox(height: 16),
                            Obx(() {
                              if (controller.getListingList.isNotEmpty)
                                return const SizedBox.shrink();
                              return Column(
                                children: [
                                  _buildPromoBanner(controller),
                                  const SizedBox(height: 24),
                                ],
                              );
                            }),
                            Text(
                              'OverView',
                              style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildOverviewRow(
                              controller,
                              controller.hasListings,
                            ),
                            Obx(() {
                              return controller.getListingList.isNotEmpty
                                  ? SizedBox()
                                  : const SizedBox(height: 24);
                            }),
                            Obx(() {
                              return controller.getListingList.isNotEmpty
                                  ? SizedBox()
                                  : Text(
                                      'Quick Actions',
                                      style: GoogleFonts.poppins(
                                        color: AppColor.blackColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    );
                            }),
                            const SizedBox(height: 12),
                            Obx(() {
                              return controller.getListingList.isNotEmpty
                                  ? SizedBox()
                                  : _buildQuickActions(controller);
                            }),
                            Obx(() {
                              return controller.getListingList.isNotEmpty
                                  ? SizedBox()
                                  : const SizedBox(height: 24);
                            }),
                            Obx(() {
                              if (controller.getListingList.isNotEmpty) {
                                // if (controller.hasListings) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'My Listings',
                                      style: GoogleFonts.poppins(
                                        color: AppColor.blackColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    // ...controller.myListings
                                    //     .map((item) => Padding(
                                    //           padding: const EdgeInsets.only(bottom: 12),
                                    //           child: _buildListingCard(item),
                                    //         )),
                                    // ...controller.getListingList
                                    //     .map((item) =>
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _buildListingCard(
                                        controller.getListingList.first,
                                      ),
                                    ),
                                    // ),
                                    const SizedBox(height: 12),
                                    _buildListAnotherPropertyCard(controller),
                                    const SizedBox(height: 16),
                                  ],
                                );
                              }
                              return Column(
                                children: [
                                  _buildNoListingCard(controller),
                                  const SizedBox(height: 16),
                                ],
                              );
                            }),
                            _buildSupportCard(controller),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
        }),
      ),
    );
  }

  Widget _buildHeader(DashboardController c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        // color: _headerBg,
        image: DecorationImage(
          image: AssetImage(ProjectImages.dashboardHeaderBg),
          fit: BoxFit.fill,
        ),
        // borderRadius: BorderRadius.only(
        //   bottomLeft: Radius.circular(24),
        //   bottomRight: Radius.circular(24),
        // ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CircleAvatar(
              //   radius: 26,
              //   backgroundColor: AppColor.primaryColor.withOpacity(0.15),
              //   child: Icon(Icons.person, color: AppColor.primaryColor, size: 28),
              // ),
              Obx(() {
                return ClipOval(
                  child: Image.network(
                    profileController.profilePicUrl.value,
                    width: 54,
                    height: 54,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        ProjectImages.profileImg,
                        width: 54,
                        height: 54,
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                );
              }),
              // Image.asset(ProjectImages.landLordProfile,width: 54,height: 54,),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back',
                      style: GoogleFonts.poppins(
                        color: AppColor.blackColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      children: [
                        Obx(() {
                          return Text(
                            '${profileController.fullNameForInfo} ',
                            // '${c.userName} ',
                            style: GoogleFonts.poppins(
                              color: AppColor.blackColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        }),
                        Image.asset(
                          ProjectImages.goodBye,
                          height: 18,
                          width: 18,
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),
                    Text(
                      "Here's what's happening today",
                      style: GoogleFonts.poppins(
                        color: AppColor.blackColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: c.onNotifications,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      child: SvgPicture.asset(
                        ProjectImages.notificationIcon,
                        width: 20,
                        height: 20,
                        color: AppColor.primaryColor,
                      ),
                      // child: Icon(Icons.notifications, color: AppColor.primaryColor, size: 25),
                    ),
                    // Obx(() {
                    //   if (c.notificationCount.value <= 0)
                    //     return const SizedBox.shrink();
                    //   return Positioned(
                    //     right: 1,
                    //     top: 5,
                    //     child: Container(
                    //       padding: const EdgeInsets.all(1),
                    //       decoration: const BoxDecoration(
                    //         color: Colors.red,
                    //         shape: BoxShape.circle,
                    //       ),
                    //       constraints: const BoxConstraints(
                    //         minWidth: 14,
                    //         minHeight: 14,
                    //       ),
                    //       child: Text(
                    //         '${c.notificationCount.value}',
                    //         textAlign: TextAlign.center,
                    //         style: GoogleFonts.poppins(
                    //           color: Colors.white,
                    //           fontSize: 8,
                    //           fontWeight: FontWeight.w700,
                    //         ),
                    //       ),
                    //     ),
                    //   );
                    // }),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(DashboardController c) {
    final hasListing = c.hasListings;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffF7F9FE),
        borderRadius: BorderRadius.circular(7),
        // border: Border.all(color: AppColor.primaryColor.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: const BoxDecoration(
              color: Color(0xffEDF6FC),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: SvgPicture.asset(
                ProjectImages.underReview,
                width: 20,
                height: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text(
                     'Your account is under review',
                    style: GoogleFonts.poppins(
                      color: AppColor.primaryColor
                          ,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                // Text(
                //        hasListing
                //            ? 'Your Listing is under review':
                //        'Your account is under review',
                //        style: GoogleFonts.poppins(
                //          color: AppColor.primaryColor,
                //          fontSize: 11,
                //          fontWeight: FontWeight.w600,
                //        ),
                //      ),
                const SizedBox(height: 4),
                Text(
                     "We're verifying your documents. You'll be notified once your account is verified."
                        ,
                    style: GoogleFonts.poppins(
                      color: AppColor.blackColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                // Text(
                //   "We're verifying your documents. You'll be notified once your account is verified.",
                //   style: GoogleFonts.poppins(
                //     color: AppColor.blackColor,
                //     fontSize: 9,
                //     fontWeight: FontWeight.w400,
                //   ),
                // ),
              ],
            ),
          ),

          // if (hasListing)
          //   Image.asset(
          //     ProjectImages.listingUnderReviewDashboard,
          //     width: 90,
          //     height: 56,
          //     fit: BoxFit.contain,
          //   )
          // else
          Container(
            height: 25,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color:  AppColor.whiteColor
              ,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              'Under Review',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color:  AppColor.primaryColor,
                fontSize: 8,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListingStatusBanner(/*Items item*/) {
    // final hasListing = c.hasListings;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffF7F9FE),
        borderRadius: BorderRadius.circular(7),
        // border: Border.all(color: AppColor.primaryColor.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: const BoxDecoration(
              color: Color(0xffEDF6FC),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: SvgPicture.asset(
                ProjectImages.underReview,
                width: 20,
                height: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Listing is under review',
                  style: GoogleFonts.poppins(
                    color: AppColor.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "We're verifying your documents. You'll be notified once your account is verified.",
                  style: GoogleFonts.poppins(
                    color: AppColor.blackColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Image.asset(
            ProjectImages.listingUnderReviewDashboard,
            width: 90,
            height: 56,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner(DashboardController c) {
    return Stack(
      children: [
        Container(
          // padding: const EdgeInsets.all(18),
          padding: EdgeInsets.only(left: 10, top: 10, bottom: 10),
          decoration: BoxDecoration(
            color: AppColor.primaryColor,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'List your property and find the\nright tenant',
                    style: GoogleFonts.poppins(
                      color: AppColor.whiteColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add your first property\nlisting and start\nreceiving inquires',
                            maxLines: 3,
                            style: GoogleFonts.poppins(
                              color: AppColor.whiteColor.withOpacity(0.9),
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: c.onAddNewListing,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.whiteColor,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                'Add New Listing',
                                style: GoogleFonts.poppins(
                                  color: AppColor.primaryColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              // Expanded(child: Image.asset(ProjectImages.landlordBanner,height: 100,width: 200,fit: BoxFit.contain,))
              // Icon(Icons.home_work_outlined, color: AppColor.whiteColor.withOpacity(0.9), size: 72),
            ],
          ),
        ),
        Positioned(
          right: 0,
          // left: 0,
          bottom: 0,
          child: Image.asset(ProjectImages.landlordBanner),
        ),
      ],
    );
  }

  Widget _buildOverviewRow(DashboardController c, bool hasListings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _overviewCard(
                bg: Color(0xffEDF6FC),
                // bg: _listingsCardBg,
                icon: ProjectImages.totalListing,
                iconColor: AppColor.primaryColor,
                label: 'Total Listings',
                count: '${c.totalListings}',
                onTap: (){
                  Get.to(()=> ListingScreen(showBackButton: true));
                }
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _overviewCard(
                bg: Color(0xffEDF5F2),
                // bg: _inquiriesCardBg,
                icon: ProjectImages.inquires,
                iconColor: const Color(0xff16A34A),
                label: 'Inquires',
                count: '${c.inquiriesCount.value}',
                onTap: (){
                  Get.to(()=> InquiresScreen(showBackButton: true));
                }
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _overviewCard(
                bg: Color(0xffF4F1F9),
                // bg: _viewsCardBg,
                icon: ProjectImages.profileViews,
                iconColor: const Color(0xff7C3AED),
                label: 'Profile Views',
                count: '${c.profileViews.value}',
                onTap: (){
                  Get.to(()=> ProfileScreen(showBackButton: true));
                }
              ),
            ),
          ],
        ),
        if (c.rentListings.value > 0 || c.saleListings.value > 0) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xffEEF4FE),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'Rent Listings: ${c.rentListings.value}',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(width: 1, height: 14, color: const Color(0xffCBD5E1)),
                Text(
                  'Sale Listings: ${c.saleListings.value}',
                  style: GoogleFonts.poppins(
                    color: AppColor.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _overviewCard({
    required Color bg,
    required String icon,
    required Color iconColor,
    required String label,
    required String count,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(icon, width: 20, height: 20),
            const SizedBox(height: 10),
            Text(
              count,
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'View All ',
                  style: GoogleFonts.poppins(
                    color: AppColor.primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 5),
                SvgPicture.asset(ProjectImages.viewAll, width: 10, height: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(DashboardController c) {
    return Row(
      children: [
        Expanded(
          child: _quickActionTile(
            icon: ProjectImages.addNewListing,
            label: 'Add New Listing',
            color: AppColor.primaryColor,
            onTap: c.onAddNewListing,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _quickActionTile(
            icon: ProjectImages.myListingLandlordHome,
            label: 'My Listings',
            color: const Color(0xff7C3AED),
            onTap: () {},
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _quickActionTile(
            icon: ProjectImages.inquires,
            label: 'Inquiries',
            color: const Color(0xff16A34A),
            onTap: () {},
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _quickActionTile(
            icon: ProjectImages.subscriptions,
            label: 'Subscription',
            color: const Color(0xffCA8A04),
            onTap: () {},
          ),
        ),
      ],
    );
  }

  Widget _quickActionTile({
    required String icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColor.whiteColor,
      borderRadius: BorderRadius.circular(3),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(3),
        child: Container(
          height: 80,
          width: 90,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            // border: Border.all(color: AppColor.greyColor.withOpacity(0.25)),
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.04),
            //     blurRadius: 6,
            //     offset: const Offset(0, 2),
            //   ),
            // ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(icon, width: 20, height: 20),
              // Icon(icon, color: color, size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: AppColor.blackColor,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  // height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListingCard(Items item) {
    // Widget _buildListingCard(DashboardListingItem item) {
    final imageUrl = item.images!.first.imageUrl;

    final imageUrlNew = imageUrl!.contains('http')
        ? imageUrl
        : '${AppConstant.imageUrl}$imageUrl';
    return Container(
      // padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 120,
                        height: 180,
                        child: item.images != null
                            ? Image.network(
                            imageUrlNew,
                          //"${AppConstant.imageUrl}${item.images!.first.imageUrl}",
                                fit: BoxFit.cover,
                              )
                            // ? Image.file(File(item.imagePath!), fit: BoxFit.cover)
                            : Image.asset(
                                ProjectImages.listing_img1,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.status!.toLowerCase() == 'pending'
                              ? "Under Review"
                              : item.status.toString(),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title.toString(),
                        style: GoogleFonts.poppins(
                          color: AppColor.blackColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          SvgPicture.asset(
                            ProjectImages.location,
                            width: 15,
                            height: 15,
                            color: AppColor.textColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.address1.toString(),
                              style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Divider(color: Color(0xffcccccc)),
                      const SizedBox(height: 8),
                      _listingDetailRow(
                        'Property Type',
                        item.propertyType?.name?.toString() ??
                            (item.purpose == 'sale' ? 'For Sale' : 'For Rent'),
                      ),
                      _listingDetailRow(
                        'Area',
                        '${double.tryParse(item.propertyArea?.toString() ?? '')?.toInt() ?? item.propertyArea ?? 'N/A'} ${item.propertyUnit ?? ''}',
                      ),
                      _listingDetailRow(
                        item.purpose == 'sale' ? 'Sale Price' : 'Rent',
                        item.purpose == 'sale'
                            ? ListingUtils.formatPriceNumber(
                                item.salePrice ?? 0,
                                currency: item.currency ?? 'USD',
                              )
                            : 'XAF ${(double.tryParse(item.rentPrice?.toString() ?? '')?.toInt().toString()) ?? item.rentPrice ?? 'N/A'}',
                      ),
                      _listingDetailRow(
                        item.purpose == 'sale' ? 'Sale Status' : 'Submitted on',
                        item.purpose == 'sale'
                            ? ListingUtils.formatSaleStatus(item.saleStatus)
                            : item.availableFrom.toString(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // const Divider(height: 1, color: Color(0xffE5E7EB)),
          // const SizedBox(height: 10),
          Container(
            // padding: EdgeInsets.symmetric(horizontal: 10,),
            height: 40,
            decoration: BoxDecoration(
              // color: Colors.red,
              color: Color(0xFFF4F7FE),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(7),
                bottomRight: Radius.circular(7),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  SvgPicture.asset(
                    ProjectImages.listingUnderReview,
                    width: 15,
                    height: 15,
                  ),
                  // Icon(Icons.access_time, color: AppColor.primaryColor, size: 16),
                  const SizedBox(width: 6),
                  // Text(
                  //   'Status : ${item.status!.toLowerCase() == 'pending' ? "Under Review" : item.status.toString()}',
                  //   style: GoogleFonts.poppins(
                  //     color: AppColor.textColor,
                  //     fontSize: 11,
                  //     fontWeight: FontWeight.w600,
                  //   ),
                  // ),
                  Text(
                    'Status : ${item.status!.toLowerCase() == 'pending' ? "Under Review" : item.status!.toLowerCase().replaceFirst(
                      item.status![0].toLowerCase(),
                      item.status![0].toUpperCase(),
                    )}',
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Not visible to tenants yet',
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listingDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              '$label:',
              style: GoogleFonts.poppins(
                color: AppColor.textColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: AppColor.textColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListAnotherPropertyCard(DashboardController c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.04),
        //     blurRadius: 6,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
        // border: Border.all(color: AppColor.greyColor.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image.asset(ProjectImages.listAnotherProperty, width: 100, height: 120, fit: BoxFit.contain),
          Image.asset(
            ProjectImages.noListingYet,
            width: 90,
            height: 120,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'List Another Property',
                  style: GoogleFonts.poppins(
                    color: AppColor.blackColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Add more properties and reach more potential tenants.',
                  style: GoogleFonts.poppins(
                    color: const Color(0xff707070),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Material(
                  color: AppColor.primaryColor,
                  borderRadius: BorderRadius.circular(5),
                  child: InkWell(
                    onTap: c.onAddNewListing,
                    borderRadius: BorderRadius.circular(5),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Text(
                        'Add New Listing',
                        style: GoogleFonts.poppins(
                          color: AppColor.whiteColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoListingCard(DashboardController c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.04),
        //     blurRadius: 6,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
        // border: Border.all(color: AppColor.greyColor.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Container(
          //   width: 80,
          //   height: 80,
          //   decoration: BoxDecoration(
          //     color: const Color(0xffF3F4F6),
          //     borderRadius: BorderRadius.circular(10),
          //   ),
          //   child: Icon(Icons.inventory_2_outlined, color: AppColor.greyColor, size: 40),
          // ),
          Image.asset(ProjectImages.noListingYet, width: 130, height: 120),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No Listing Yet',
                  style: GoogleFonts.poppins(
                    color: AppColor.blackColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "You don't have any property listings. Add your first property to start receiving inquiries from tenants.",
                  style: GoogleFonts.poppins(
                    color: Color(0xff707070),
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Material(
                  color: AppColor.primaryColor,
                  borderRadius: BorderRadius.circular(3),
                  child: InkWell(
                    onTap: c.onAddNewListing,
                    borderRadius: BorderRadius.circular(3),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      child: Text(
                        'Add New Listing',
                        style: GoogleFonts.poppins(
                          color: AppColor.whiteColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard(DashboardController c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        // border: Border.all(color: AppColor.greyColor.withOpacity(0.25)),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.04),
        //     blurRadius: 6,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
      ),
      child: Row(
        children: [
          // Container(
          //   padding: const EdgeInsets.all(10),
          //   decoration: BoxDecoration(
          //     color: _statusBannerBg,
          //     shape: BoxShape.circle,
          //   ),
          //   child: Icon(Icons.headset_mic_outlined, color: AppColor.primaryColor, size: 24),
          // ),
          SvgPicture.asset(ProjectImages.needHelp),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need help?',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Our support team is here to help you with any questions',
                  style: GoogleFonts.poppins(
                    color: Color(0xff707070),
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColor.primaryColor,
            borderRadius: BorderRadius.circular(3),
            child: InkWell(
              onTap: c.onContactSupport,
              borderRadius: BorderRadius.circular(3),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                child: Text(
                  'Contact Support',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: AppColor.whiteColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
