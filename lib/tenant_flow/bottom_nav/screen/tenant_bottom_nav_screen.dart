import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/dashboard/screen/placeholder_tab_screen.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/screen/booking_bottom.dart';
import 'package:stay_prime/tenant_flow/saved_booking/screen/save_booking_list.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'package:stay_prime/tenant_flow/tenant_profile/screen/tenant_profile_screen.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';
import '../../bottom_chat/screen/tenant_message_list_screen.dart';
import '../controller/tenant_bottom_controller.dart';
import '../../dashboard/screen/tenant_home_screen.dart';

class TenantBottomNavScreen extends StatelessWidget {
  TenantBottomNavScreen({super.key});

  final TenantBottomController shellController = Get.put(TenantBottomController());

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        final isLoggedIn = TenantSessionService.to.isLoggedIn.value;
        final currentIndex = shellController.currentIndex.value;
        final pages = [
          TenantHomeScreen(),
          BookingBottom(),
          isLoggedIn ? TenantMessageListScreen()  : const SizedBox.shrink(),
          SaveBookingList(),
          isLoggedIn ? TenantProfileScreen() : const SizedBox.shrink(),
        ];

        return PopScope(
          canPop: currentIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && currentIndex != 0) {
              shellController.changeTab(0);
            }
          },
          child: Scaffold(
            body: IndexedStack(
              index: currentIndex,
              children: pages,
            ),
            bottomNavigationBar: _DashboardBottomNav(
              currentIndex: currentIndex,
              onTap: shellController.changeTab,
            ),
          ),
        );
      },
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
    _NavItem(img: ProjectImages.home, label: 'Home'),
    _NavItem(img: ProjectImages.listingBottom, label: 'Bookings'),
    _NavItem(img: ProjectImages.inquiriesBottom,label: 'Chat'),
    _NavItem(img: ProjectImages.savedIconBottom, label: 'Saved'),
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
          height: 65,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final active = currentIndex == index;

                return Expanded(
                  child: InkWell(
                    onTap: () => onTap(index),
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
                        const SizedBox(height: 4),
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
                );
              }),
            ),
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
