import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/landlord_flow/profile/help_support/controller/help_support_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';

import '../controller/customer_services_controller.dart';

class HelpSupportScreen extends StatelessWidget {
  HelpSupportScreen({super.key});

  final HelpSupportController controller = Get.put(HelpSupportController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(controller),
          SizedBox(height: 15,),
          Expanded(
            child: Obx(
              () => controller.selectedTab.value == HelpSupportTab.faq
                  ? _FaqTab(controller: controller)
                  : _ContactTab(controller: controller),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 48, 8, 16),
      color: AppColor.primaryColor,
      child: Row(
        children: [
          InkWell(
            onTap: Get.back,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SvgPicture.asset(ProjectImages.arrowBack, width: 15, height: 15,color: AppColor.whiteColor,),
            ),
          ),
          Expanded(
            child: Text(
              'Help and Support',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildTabBar(HelpSupportController c) {
    return Container(
      color: AppColor.whiteColor,
      child: Obx(
        () => Row(
          children: [
            Expanded(
              child: _tabItem(
                label: 'FAQ',
                selected: c.selectedTab.value == HelpSupportTab.faq,
                onTap: () => c.selectTab(HelpSupportTab.faq),
              ),
            ),
            Expanded(
              child: _tabItem(
                label: 'Contact Us',
                selected: c.selectedTab.value == HelpSupportTab.contactUs,
                onTap: () => c.selectTab(HelpSupportTab.contactUs),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabItem({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: selected ? AppColor.primaryColor : Color(0xff999ba6),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            height: 3,
            width: double.infinity,
            // color: selected ? AppColor.primaryColor : Colors.transparent,
            color: selected ? AppColor.primaryColor : Color(0xffd9d9d9),
          ),
        ],
      ),
    );
  }
}

class _FaqTab extends StatelessWidget {
  const _FaqTab({required this.controller});

  final HelpSupportController controller;

  @override
  Widget build(BuildContext context) {
    return
      Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
          child: Obx(
            () => ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              children: FaqCategory.values.map((cat) {
                final selected = controller.selectedCategory.value == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => controller.selectCategory(cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppColor.primaryColor : const Color(0xffF5F5F5),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        controller.categoryLabel(cat),
                        style: GoogleFonts.poppins(
                          color: selected ? Colors.white : AppColor.textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          child: Obx(() {

            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final list = controller.filteredFaqs;

            if (list.isEmpty) {
              return const Center(
                child: Text("No FAQs Available"),
              );
            }

            final expanded = controller.expandedFaqIndex.value;

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 15),
              itemBuilder: (_, index) {
                final item = list[index];
                final isOpen = expanded == index;

                return Container(
                  decoration: BoxDecoration(
                    color: AppColor.whiteColor,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black54.withOpacity(0.2),
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () => controller.toggleFaq(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.question ?? "",
                                  style: GoogleFonts.poppins(
                                    color: AppColor.textColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Icon(
                                isOpen
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: const Color(0xff143347),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (isOpen)
                        const Divider(
                          color: Color(0xffD1D3DB),
                        ),

                      if (isOpen)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            14,
                            5,
                            14,
                            14,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              item.answer ?? "",
                              style: GoogleFonts.poppins(
                                color: const Color(0xff535669),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          }),
        )
        // Expanded(
        //   child: Obx(() {
        //     final list = controller.filteredFaqs;
        //     final expanded = controller.expandedFaqIndex.value;
        //     return ListView.separated(
        //       padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        //       itemCount: list.length,
        //       separatorBuilder: (_, __) => const SizedBox(height: 15),
        //       itemBuilder: (_, index) {
        //         final item = list[index];
        //         final isOpen = expanded == index;
        //         return Container(
        //           decoration: BoxDecoration(
        //             color: AppColor.whiteColor,
        //             borderRadius: BorderRadius.circular(14),
        //             // border: Border.all(color: const Color(0xffE5E7EB)),
        //             boxShadow: [
        //               BoxShadow(
        //                 color: Colors.black54.withOpacity(0.2),
        //                 blurRadius: 3,
        //                 offset: const Offset(0, 2),
        //               ),
        //             ],
        //
        //           ),
        //           child: Column(
        //             children: [
        //               InkWell(
        //                 onTap: () => controller.toggleFaq(index),
        //                 borderRadius: BorderRadius.vertical(
        //                   top: const Radius.circular(10),
        //                   bottom: Radius.circular(isOpen ? 0 : 10),
        //                 ),
        //                 child: Padding(
        //                   padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        //                   child: Row(
        //                     children: [
        //                       Expanded(
        //                         child: Text(
        //                           item.question,
        //                           style: GoogleFonts.poppins(
        //                             color: AppColor.textColor,
        //                             fontSize: 13,
        //                             fontWeight: FontWeight.w500,
        //                           ),
        //                         ),
        //                       ),
        //                       Icon(
        //                           Icons.keyboard_arrow_down,
        //                         // isOpen ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
        //                         color: Color(0xff143347),
        //                         size: 22,
        //                       ),
        //                     ],
        //                   ),
        //                 ),
        //               ),
        //               if (isOpen)
        //                 Divider(color: Color(0xffD1D3DB),),
        //               if (isOpen)
        //                 Padding(
        //                   padding: const EdgeInsets.fromLTRB(14, 5, 14, 14),
        //                   child: Align(
        //                     alignment: Alignment.centerLeft,
        //                     child: Text(
        //                       item.answer,
        //                       style: GoogleFonts.poppins(
        //                         color: const Color(0xff535669),
        //                         fontSize: 12,
        //                         fontWeight: FontWeight.w400,
        //                         height: 1.4,
        //                       ),
        //                     ),
        //                   ),
        //                 ),
        //             ],
        //           ),
        //         );
        //       },
        //     );
        //   }),
        // ),
      ],
    );
  }
}

class _ContactTab extends StatelessWidget {
  const _ContactTab({required this.controller});

  final HelpSupportController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [

          /// Customer Service Card
          if (!controller.showCustomerService.value)
            Material(
              color: AppColor.whiteColor,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: controller.openCustomerServices,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColor.whiteColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black54.withOpacity(0.2),
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        ProjectImages.customerService,
                        width: 24,
                        height: 24,
                      ),
                      const SizedBox(width: 14),

                      Expanded(
                        child: Text(
                          'Customer Services',
                          style: GoogleFonts.poppins(
                            color: AppColor.textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.chevron_right,
                        color: Color(0xff4B4F63),
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          /// Customer Service Content
          if (controller.showCustomerService.value)
            Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,),
                );
              }

              return CustomerServicesView(
                controller: controller,
              );
            }),
          // if (controller.showCustomerService.value)
          //   CustomerServicesView(controller: controller),
        ],
      );
    });
  }
}

class CustomerServicesView extends StatelessWidget {
  const CustomerServicesView({
    super.key,
    required this.controller,
  });

  final HelpSupportController controller;

  @override
  Widget build(BuildContext context) {
    // final c = Get.put(CustomerServicesController());
    final c = controller;
    return Obx(() {
      final _ = c.supportData.value;
      return Column(
        children: [
          const SizedBox(height: 16),

          _greetingCard(),

          const SizedBox(height: 12),

          _callSupportCard(c),

          const SizedBox(height: 12),

          _emailSupportCard(c),
        ],
      );
    });
  }

  Widget _greetingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello! How can we help you today?',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "We're here to assist\nyou 24/7.",
                  style: GoogleFonts.poppins(
                    color: const Color(0xff535669),
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(ProjectImages.contactUs, width: 140, height: 110),
        ],
      ),
    );
  }

  Widget _callSupportCard(HelpSupportController c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black54.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
        // border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(0xffEEF6FF),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: SvgPicture.asset(
                    ProjectImages.call,
                    colorFilter:  ColorFilter.mode(AppColor.primaryColor, BlendMode.srcIn),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.supportData.value?.phoneHeaderTitle ?? "",
                      // 'Call Support',
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.supportData.value?.phoneHeaderSubtitle ?? "",
                      // 'Talk to our support team.',
                      style: GoogleFonts.poppins(
                        color: const Color(0xff242424),
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xffe9effd),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '24/7 Available',
                  style: GoogleFonts.poppins(
                    color: AppColor.primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...(c.supportData.value?.phones ?? []).map(
          // ...c.phoneLines.map(
                (line) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => c.callNumber(line.number ?? ''),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(0xffEEF6FF),
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(9),
                        child: SvgPicture.asset(
                          ProjectImages.call,
                          colorFilter:  ColorFilter.mode(AppColor.primaryColor, BlendMode.srcIn),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.number ?? "",
                            style: GoogleFonts.poppins(
                              color: AppColor.primaryColor,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColor.primaryColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            line.label ?? "",
                            style: GoogleFonts.poppins(
                              color: AppColor.blackColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emailSupportCard(HelpSupportController c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black54.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(0xffEEF6FF),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: SvgPicture.asset(
                    ProjectImages.call,
                    colorFilter:  ColorFilter.mode(AppColor.primaryColor, BlendMode.srcIn),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.supportData.value?.emailTitle ?? "",
                      // 'Send us an Email',
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      c.supportData.value?.emailSubtitle ?? "",
                      // 'We usually reply within a few hours.',
                      style: GoogleFonts.poppins(
                        color: const Color(0xff242424),
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xffEEF6FF),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    // c.supportEmail,
                    c.supportData.value?.emailAddress ?? "",
                    style: GoogleFonts.poppins(
                      color: Color(0xff242424),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    final email = c.supportData.value?.emailAddress ?? '';
                    if (email.isNotEmpty) {
                      c.copyEmail(email);
                    }
                  },
                  child: SvgPicture.asset(ProjectImages.copyEmail,width: 12,height: 12,)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
