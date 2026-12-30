import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/search/controller/tenant_search_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';
import 'package:stay_prime/utils/images.dart';

class TenantSearchDestinationScreen extends StatelessWidget {
  TenantSearchDestinationScreen({super.key});

  final TenantSearchController controller = Get.put(TenantSearchController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, color: AppColor.textColor, size: 28),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Text(
          controller.isSaleMode ? 'Search Properties' : 'Select Destination',
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.isSaleMode ? 'Where do you want to buy?' : 'Where to?',
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _searchField(controller),
                  const SizedBox(height: 12),
                  _nearbyTile(controller),
                  if (!controller.isSaleMode) ...[
                    const SizedBox(height: 24),
                    _whenRow(controller),
                    const SizedBox(height: 24),
                    _guestCard(controller),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: CommonButton(title: 'Search', onTap: controller.searchStays),
          ),
        ],
      ),
    );
  }

  Widget _searchField(TenantSearchController c) {
    return SizedBox(
      height: 48,
      // decoration: BoxDecoration(
      //   borderRadius: BorderRadius.circular(10),
      //   border: Border.all(color: const Color(0xffE5E7EB)),
      // ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: c.destinationController,
              style:  GoogleFonts.poppins(
                  color: const Color(0xff9C9FAF),
                  fontSize: 13,
                  fontWeight: FontWeight.w500
              ),
              decoration: InputDecoration(
                hintText: 'Enter destination',
                hintStyle: GoogleFonts.poppins(
                  color: const Color(0xff9C9FAF),
                  fontSize: 13,
                  fontWeight: FontWeight.w500
                ),
                prefixIcon: IntrinsicHeight(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(width: 12),
                      SvgPicture.asset(
                        ProjectImages.searchDestination,
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 8),
                      const VerticalDivider(
                        color: Color(0xffD1D3DB),
                        thickness: 1,
                        width: 1,
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(
                    color: Color(0xff9C9FAF),width: 1
                  )
                ),
                errorBorder:  OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Color(0xff9C9FAF),width: 1
                    )
                ),
                disabledBorder:  OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Color(0xff9C9FAF),width: 1
                    )
                ),
                focusedErrorBorder:  OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Color(0xff9C9FAF),width: 1
                    )
                ),
                focusedBorder:  OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Color(0xff9C9FAF),width: 1
                    )
                ),
                enabledBorder:  OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                        color: Color(0xff9C9FAF),width: 1
                    )
                ),
                isDense: true,
              ),
              onChanged: (v) {
                if (v.isNotEmpty) c.selectedDestination.value = v;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _nearbyTile(TenantSearchController c) {
    return Obx(
      () => InkWell(
        // onTap: c.selectNearby,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SvgPicture.asset(ProjectImages.nearbySearch,width: 40,height: 40,),
              const SizedBox(width: 12),
              Text(
                    'Nearby',
                    style: GoogleFonts.poppins(
                      color: c.selectedDestination.value == 'Nearby'
                      ? AppColor.primaryColor
                      : AppColor.textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _whenRow(TenantSearchController c) {
    return InkWell(
      onTap: c.openCalendarSheet,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black54.withOpacity(0.1),
              blurRadius: 3,
              offset: Offset(5,3)
            )
          ]
        ),
        child: Row(
          children: [
            Text(
              'When',
              style: GoogleFonts.poppins(
                color: AppColor.textColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Obx(
              () => Text(
                c.dateRangeLabel,
                style: GoogleFonts.poppins(
                  color: AppColor.textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guestCard(TenantSearchController c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(12),
        // border: Border.all(color: const Color(0xffE5E7EB)),
          boxShadow: [
            BoxShadow(
                color: Colors.black54.withOpacity(0.1),
                blurRadius: 3,
                offset: Offset(5,3)
            )
          ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Who's Coming?",
            style: GoogleFonts.poppins(
              color: AppColor.textColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _guestRow(c, 'Adults', 'Ages 13 or above', 'adults', c.adults),
          const Divider(height: 1),
          _guestRow(c, 'Children', 'Ages 2-12', 'children', c.children),
          const Divider(height: 1),
          _guestRow(c, 'Infants', 'Under 2', 'infants', c.infants),
          const Divider(height: 1),
          _guestRow(c, 'Pets', 'Bringing a pet?', 'pets', c.pets),
        ],
      ),
    );
  }

  Widget _guestRow(
    TenantSearchController c,
    String title,
    String subtitle,
    String type,
    RxInt count,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 10),
        decoration: BoxDecoration(
          color: Color(0xFFFBFBFB),
          borderRadius: BorderRadius.circular(16)
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: const Color(0xff6B6E80),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            _counterBtn(Icons.remove, () => c.decrementGuest(type)),
            Obx(
              () => SizedBox(
                width: 28,
                child: Text(
                  '${count.value}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Color(0xff373B51),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            _counterBtn(Icons.add, () => c.incrementGuest(type)),
          ],
        ),
      ),
    );
  }

  Widget _counterBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColor.whiteColor
          // border: Border.all(color: const Color(0xffD1D5DB)),
        ),
        child: Icon(icon, size: 16, color: Color(0xff4B4F63)),
      ),
    );
  }
}
