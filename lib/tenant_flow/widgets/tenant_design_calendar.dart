import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/utils/app_color.dart';

/// Calendar grid matching tenant design: Mo–Su headers, month grid with adjacent days.
class TenantDesignCalendar extends StatelessWidget {
  const TenantDesignCalendar({
    super.key,
    required this.focusedMonth,
    this.selectedDate,
    this.rangeStart,
    this.rangeEnd,
     this.onDaySelected,
    this.onMonthChanged,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDate;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final ValueChanged<DateTime>? onDaySelected;
  final ValueChanged<DateTime>? onMonthChanged;

  static const List<String> _weekdays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  @override
  Widget build(BuildContext context) {
    final year = focusedMonth.year;
    final month = focusedMonth.month;
    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    final firstDay = DateTime(year, month, 1);
    final startOffset = firstDay.weekday - 1;

    final cells = <_CalendarCell>[];
    final prevMonthDays = DateTime(year, month, 0).day;
    for (var i = startOffset - 1; i >= 0; i--) {
      final day = prevMonthDays - i;
      cells.add(_CalendarCell(
        date: DateTime(year, month - 1, day),
        isCurrentMonth: false,
      ));
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(_CalendarCell(date: DateTime(year, month, d), isCurrentMonth: true));
    }
    var nextDay = 1;
    while (cells.length % 7 != 0) {
      cells.add(_CalendarCell(
        date: DateTime(year, month + 1, nextDay++),
        isCurrentMonth: false,
      ));
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => onMonthChanged?.call(DateTime(year, month - 1)),
              icon: const Icon(Icons.chevron_left, size: 22),
            ),
            Text(
              '${_monthName(month)} $year',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColor.textColor,
              ),
            ),
            IconButton(
              onPressed: () => onMonthChanged?.call(DateTime(year, month + 1)),
              icon: const Icon(Icons.chevron_right, size: 22),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: _weekdays
              .map(
                (d) => Expanded(
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: const Color(0xff9CA3AF),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 2,
          ),
          itemCount: cells.length,
          itemBuilder: (_, i) => _dayCell(cells[i]),
        ),
      ],
    );
  }

  // Widget _dayCell(_CalendarCell cell) {
  //   final selected = _isSelected(cell.date);
  //   final inRange = _isInRange(cell.date);
  //
  //   Color textColor = cell.isCurrentMonth ? AppColor.textColor : const Color(0xffD1D5DB);
  //   Color? bg;
  //   if (selected || inRange) {
  //     bg = AppColor.primaryColor;
  //     textColor = Colors.white;
  //   }
  //
  //   return GestureDetector(
  //     onTap: () => onDaySelected(cell.date),
  //     child: Container(
  //       alignment: Alignment.center,
  //       decoration: BoxDecoration(
  //         color: bg,
  //         borderRadius: BorderRadius.circular(6),
  //       ),
  //       child: Text(
  //         '${cell.date.day}',
  //         style: GoogleFonts.poppins(
  //           color: textColor,
  //           fontSize: 12,
  //           fontWeight: FontWeight.w600,
  //         ),
  //       ),
  //     ),
  //   );
  // }
  Widget _dayCell(_CalendarCell cell) {
    final today = DateTime.now();
    final cellDate = DateTime(
      cell.date.year,
      cell.date.month,
      cell.date.day,
    );

    final currentDay = DateTime(
      today.year,
      today.month,
      today.day,
    );

    final isFutureDate = cellDate.isAfter(currentDay);

    final selected = _isSelected(cell.date);
    final inRange = _isInRange(cell.date);

    Color textColor =
    cell.isCurrentMonth ? AppColor.textColor : const Color(0xffD1D5DB);

    if (isFutureDate) {
      textColor = Colors.grey.shade400;
    }

    Color? bg;
    if (selected || inRange) {
      bg = AppColor.primaryColor;
      textColor = Colors.white;
    }

    return GestureDetector(
      onTap: isFutureDate
          ? null
          : () => onDaySelected!(cell.date),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '${cell.date.day}',
          style: GoogleFonts.poppins(
            color: textColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
  bool _isSelected(DateTime d) {
    if (selectedDate == null) return false;
    return _sameDay(selectedDate!, d);
  }

  bool _isInRange(DateTime d) {
    if (rangeStart == null || rangeEnd == null) return false;
    final day = DateTime(d.year, d.month, d.day);
    return !day.isBefore(rangeStart!) && !day.isAfter(rangeEnd!);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _monthName(int m) {
    const names = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return names[m - 1];
  }
}

class _CalendarCell {
  _CalendarCell({required this.date, required this.isCurrentMonth});
  final DateTime date;
  final bool isCurrentMonth;
}
