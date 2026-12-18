import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/dashboard/screen/placeholder_tab_screen.dart';
import 'package:stay_prime/landlord_flow/message/screen/message_screen.dart';
import 'package:stay_prime/landlord_flow/profile/screen/profile_screen.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';
import '../../inquiries/screen/inquires_screen.dart';
import '../../listing/screen/listing_screen.dart';
import '../controller/main_shell_controller.dart';
import 'dashboard_screen.dart';

class MainShellScreen extends StatelessWidget {
  MainShellScreen({super.key});

  final MainShellController shellController = Get.put(MainShellController());

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(),
      ListingScreen(),
      InquiresScreen(),
      MessageScreen(),
      ProfileScreen(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: shellController.currentIndex.value,
          children: pages,
        ),
        bottomNavigationBar: _DashboardBottomNav(
          currentIndex: shellController.currentIndex.value,
          onTap: shellController.changeTab,
        ),
      ),
    );
  }
}

class _DashboardBottomNav extends StatelessWidget {
  const _DashboardBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static  final List<_NavItem> _items = [
    _NavItem(img: ProjectImages.home, label: 'Dashboard'),
    _NavItem(img: ProjectImages.listingBottom, label: 'Listing'),
    _NavItem(img: ProjectImages.inquiriesBottom,label: 'Inquiries'),
    _NavItem(img: ProjectImages.msgBottom, label: 'Message'),
    _NavItem(img: ProjectImages.profile, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 7,
            offset: const Offset(5, 3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final active = currentIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          item.img,
                          width: 20,
                          height: 20,
                          color: active
                              ? AppColor.primaryColor
                              : const Color(0xff949494),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: active
                                ? AppColor.primaryColor
                                : const Color(0xff949494),
                            fontSize: 10,
                            fontWeight: active
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.img, required this.label});
  final String img;
  final String label;
}
