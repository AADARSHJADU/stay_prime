import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/search/controller/tenant_search_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';

class TenantTripCalendarSheet extends StatelessWidget {
  const TenantTripCalendarSheet({super.key});

  TenantSearchController get c => Get.find<TenantSearchController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 48),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.close, size: 22),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18,vertical: 8),
            child: Card(
              color: AppColor.whiteColor,
              // decoration: BoxDecoration(
              //   color: AppColor.whiteColor,
              //   borderRadius: BorderRadius.circular(16),
              //   boxShadow: [
              //     BoxShadow(
              //       color: AppColor.blackColor.withOpacity(0.2),
              //       blurRadius: 4,
              //       offset: Offset(5, 3)
              //     )
              //   ]
              // ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "When's your trip?",
                            style: GoogleFonts.poppins(
                              color: Color(0xff373B51),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                  Obx(() => _buildCalendarGrid(c)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: c.clearDates,
                        child: Text(
                          'Clear',
                          style: GoogleFonts.poppins(
                            color: AppColor.primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              children: [
                Obx(
                  () => Align(
                    alignment: Alignment.center,
                    child: Text(
                      c.calendarSummaryLabel,
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                CommonButton(title: 'Select Dates', onTap: c.confirmCalendarDates),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(TenantSearchController controller) {
    final month = controller.focusedMonth.value;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final firstWeekday = DateTime(month.year, month.month, 1).weekday % 7;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map(
                  (d) => SizedBox(
                    width: 36,
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: const Color(0xff4B4F63),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          Divider(color: Color(0xff9C9FAF),),
          Text(
            '${_monthFull(month.month)} ${month.year}',
            style: GoogleFonts.poppins(
              color: Color(0xff6B6E80),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 4,
            ),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (_, index) {
              if (index < firstWeekday) return const SizedBox.shrink();
              final day = index - firstWeekday + 1;
              final date = DateTime(month.year, month.month, day);
              return Obx(() => _dayCell(controller, date));
            },
          ),
        ],
      ),
    );
  }

  Widget _dayCell(TenantSearchController controller, DateTime date) {
    final isStart = controller.isSameDay(controller.rangeStart.value, date);
    final isEnd = controller.isSameDay(controller.rangeEnd.value, date);
    final inRange = controller.isInRange(date);
    final selected = isStart || isEnd || inRange;

    return GestureDetector(
      onTap: () => controller.selectDay(date),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColor.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '${date.day}',
          style: GoogleFonts.poppins(
            color: selected ? Colors.white : AppColor.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _monthFull(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return months[month - 1];
  }
}
