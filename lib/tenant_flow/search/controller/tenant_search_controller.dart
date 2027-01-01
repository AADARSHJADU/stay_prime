import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stay_prime/tenant_flow/search/screen/tenant_map_stays_screen.dart';
import 'package:stay_prime/tenant_flow/search/widgets/tenant_trip_calendar_sheet.dart';

class TenantSearchController extends GetxController {
  final destinationController = TextEditingController();

  final RxInt adults = 2.obs;
  final RxInt children = 1.obs;
  final RxInt infants = 0.obs;
  final RxInt pets = 0.obs;

  final Rx<DateTime> focusedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;

  // final Rx<DateTime> focusedMonth = DateTime(2026, 5).obs;
  final Rxn<DateTime> rangeStart = Rxn<DateTime>();
  final Rxn<DateTime> rangeEnd = Rxn<DateTime>();

  static const List<String> nearbySuggestions = [
    'Nearby',
    'San Francisco, CA',
    'Mumbai, Maharashtra',
    'Indore, Madhya Pradesh',
  ];

  final RxString selectedDestination = 'Nearby'.obs;
  final RxString purpose = 'rent'.obs;
  bool _pickedSuggestion = false;

  bool get isSaleMode => purpose.value == 'sale';

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    purpose.value = args['purpose']?.toString() ?? 'rent';
    rangeStart.value = DateTime.now();
    rangeEnd.value = DateTime.now();
  }

  String get dateRangeLabel {
    if (rangeStart.value == null) return 'Select dates';
    if (rangeEnd.value == null) return _formatDay(rangeStart.value!);
    final start = rangeStart.value!;
    final end = rangeEnd.value!;
    return '${_monthName(start.month)} ${start.day}-${end.day}, ${start.year}';
  }

  String get calendarSummaryLabel {
    if (rangeStart.value == null) return 'Select your dates';
    final start = rangeStart.value!;
    if (rangeEnd.value == null) {
      return '${_formatDay(start)} (1 Night)';
    }
    final end = rangeEnd.value!;
    final nights = end.difference(start).inDays;
    return '${_formatDay(start)} - ${_formatDay(end)} (${nights <= 0 ? 1 : nights} Night${nights == 1 ? '' : 's'})';
  }

  int get nightCount {
    if (rangeStart.value == null || rangeEnd.value == null) return 0;
    final n = rangeEnd.value!.difference(rangeStart.value!).inDays;
    return n <= 0 ? 1 : n;
  }

  void selectNearby() {
    _pickedSuggestion = false;
    selectedDestination.value = 'Nearby';
    destinationController.text = '';
  }

  void selectDestination(String value) {
    selectedDestination.value = value;
    if (value != 'Nearby') {
      _pickedSuggestion = true;
      destinationController.text = value;
    } else {
      _pickedSuggestion = false;
    }
  }

  void onDestinationChanged(String value) {
    _pickedSuggestion = false;
    if (value.isNotEmpty) {
      selectedDestination.value = value;
    }
  }

  void incrementGuest(String type) {
    switch (type) {
      case 'adults':
        if (adults.value < 20) adults.value++;
        break;
      case 'children':
        if (children.value < 10) children.value++;
        break;
      case 'infants':
        if (infants.value < 5) infants.value++;
        break;
      case 'pets':
        if (pets.value < 5) pets.value++;
        break;
    }
  }

  void decrementGuest(String type) {
    switch (type) {
      case 'adults':
        if (adults.value > 1) adults.value--;
        break;
      case 'children':
        if (children.value > 0) children.value--;
        break;
      case 'infants':
        if (infants.value > 0) infants.value--;
        break;
      case 'pets':
        if (pets.value > 0) pets.value--;
        break;
    }
  }

  void openCalendarSheet() {
    Get.bottomSheet(
      const TenantTripCalendarSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void clearDates() {
    rangeStart.value = null;
    rangeEnd.value = null;
  }

  void selectDay(DateTime day) {
    final normalized = DateTime(day.year, day.month, day.day);
    if (rangeStart.value == null || (rangeStart.value != null && rangeEnd.value != null)) {
      rangeStart.value = normalized;
      rangeEnd.value = null;
      return;
    }
    final start = rangeStart.value!;
    if (normalized.isBefore(start)) {
      rangeEnd.value = start;
      rangeStart.value = normalized;
    } else if (normalized.isAtSameMomentAs(start)) {
      rangeEnd.value = null;
    } else {
      rangeEnd.value = normalized;
    }
  }

  bool isSameDay(DateTime? a, DateTime b) {
    if (a == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool isInRange(DateTime day) {
    if (rangeStart.value == null || rangeEnd.value == null) return false;
    final d = DateTime(day.year, day.month, day.day);
    return !d.isBefore(rangeStart.value!) && !d.isAfter(rangeEnd.value!);
  }

  void confirmCalendarDates() => Get.back();

  // void searchStays() {
  //
  //   final destination = destinationController.text.trim().isEmpty
  //       ? selectedDestination.value
  //       : destinationController.text.trim();
  //
  //   if (destination.isEmpty) {
  //     Get.snackbar('Destination', 'Please enter a destination', snackPosition: SnackPosition.BOTTOM);
  //     return;
  //   }
  //   if (rangeStart.value == null) {
  //     Get.snackbar('Dates', 'Please select travel dates', snackPosition: SnackPosition.BOTTOM);
  //     return;
  //   }
  //
  //   Get.to(
  //     () => TenantMapStaysScreen(),
  //     arguments: {
  //       'destination': destination,
  //       'dateRange': dateRangeLabel,
  //       'summary': calendarSummaryLabel,
  //       'adults': adults.value,
  //       'children': children.value,
  //       'infants': infants.value,
  //       'pets': pets.value,
  //       'nights': nightCount,
  //     },
  //   );
  // }
  void searchStays() {
    final destination = destinationController.text.trim().isEmpty
        ? selectedDestination.value
        : destinationController.text.trim();

    if (destination.isEmpty || destination == 'Nearby') {
      Get.snackbar(
        'Search',
        'Please enter a property name or destination',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    String city = '';
    String state = '';

    // Parse "City, State" only when picked from destination suggestions so property names aren't split.
    if (_pickedSuggestion) {
      final parts = destination
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length >= 2) {
        city = parts.first;
        state = parts.last;
      }
    }

    Get.to(
          () => TenantMapStaysScreen(),
      arguments: {
        'purpose': purpose.value,
        'destination': destination,
        'search': destination, // always send full search text
        'city': city,          // only when picked from suggestions
        'state': state,        // only when picked from suggestions
        'dateRange': dateRangeLabel,
        'summary': calendarSummaryLabel,
        'adults': adults.value,
        'children': children.value,
        'infants': infants.value,
        'pets': pets.value,
        'nights': nightCount,
      },
    );
  }
  /*void searchStays() {
    final destination = destinationController.text.trim().isEmpty
        ? selectedDestination.value
        : destinationController.text.trim();

    if (destination.isEmpty || destination == 'Nearby') {
      Get.snackbar('Destination', 'Please enter a destination',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (rangeStart.value == null) {
      Get.snackbar('Dates', 'Please select travel dates',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    String search = destination;
    String city = '';
    String state = '';

    // Parse city/state from "City, State" input
    final parts = destination.split(',');
    if (parts.length >= 2) {
      // "Mumbai, Maharashtra" → city=Mumbai, state=Maharashtra
      city = parts[0].trim();
      state = parts[1].trim();
    } else {
      // "Maharashtra" alone → only state, no city
      // Check if it looks like a state (you can expand this list)
      const knownStates = [
        'Maharashtra', 'Madhya Pradesh', 'Karnataka', 'Delhi',
        'Gujarat', 'Rajasthan', 'Tamil Nadu', 'Uttar Pradesh',
      ];
      if (knownStates.any((s) => s.toLowerCase() == destination.toLowerCase())) {
        state = destination;
      } else {
        city = destination;
      }
    }
    // String city = '';
    // String state = '';
    // final parts = destination.split(',');
    // if (parts.length >= 2) {
    //   city = parts[0].trim();
    //   state = parts[1].trim();
    // } else {
    //   city = destination;
    // }

    Get.to(
          () => TenantMapStaysScreen(),
      arguments: {
        'destination': destination,
        'search': destination,   // full keyword search
        'city': city,
        'state': state,
        'dateRange': dateRangeLabel,
        'summary': calendarSummaryLabel,
        'adults': adults.value,
        'children': children.value,
        'infants': infants.value,
        'pets': pets.value,
        'nights': nightCount,
      },
    );
  }*/
  String _formatDay(DateTime d) => '${d.day} ${_monthName(d.month)}';

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month - 1];
  }

  @override
  void onClose() {
    destinationController.dispose();
    super.onClose();
  }
}
