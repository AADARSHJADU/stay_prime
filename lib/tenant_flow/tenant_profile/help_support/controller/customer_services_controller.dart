import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class SupportPhoneLine {
  SupportPhoneLine({required this.number, required this.label});

  final String number;
  final String label;
}

class CustomerServicesController extends GetxController {
  final String supportEmail = 'Contact@stayprime.com';

  final List<SupportPhoneLine> phoneLines = [
    SupportPhoneLine(
      number: '+1 (415) 987 - 6543',
      label: 'General Support',
    ),
    SupportPhoneLine(
      number: '+1 (415) 987 - 6543',
      label: 'Booking Payment',
    ),
    SupportPhoneLine(
      number: '+1 (415) 987 - 6543',
      label: 'Property & Move - in Support',
    ),
  ];

  Future<void> copyEmail() async {
    await Clipboard.setData(ClipboardData(text: supportEmail));
    // Get.snackbar(
    //   'Copied',
    //   'Email copied to clipboard',
    //   snackPosition: SnackPosition.BOTTOM,
    //   backgroundColor: Colors.green,
    //   colorText: Colors.white,
    // );
  }

  void callNumber(String number) {
    Get.snackbar('Call', 'Calling $number', snackPosition: SnackPosition.BOTTOM);
  }
}
