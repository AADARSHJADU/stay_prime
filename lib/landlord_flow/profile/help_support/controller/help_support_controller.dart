import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/landlord_flow/profile/help_support/model/support_contact_model.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../utils/app_constant.dart';
import '../model/landlord_faqs_model.dart';

enum HelpSupportTab { faq, contactUs }

enum FaqCategory { all, account, payment, service, booking }

class FaqItem {
  FaqItem({
    required this.question,
    required this.answer,
    required this.category,
  });

  final String question;
  final String answer;
  final FaqCategory category;
}

class HelpSupportController extends GetxController {
  final Rx<HelpSupportTab> selectedTab = HelpSupportTab.faq.obs;
  final Rx<FaqCategory> selectedCategory = FaqCategory.all.obs;
  final RxnInt expandedFaqIndex = RxnInt(0);
  final RxBool isLoading = false.obs;

  final Rx<SupportContactData?> supportData = Rx<SupportContactData?>(null);
  final Rx<LandlordFaqsDataModel?> faqsData = Rx<LandlordFaqsDataModel?>(null);

  final String supportEmail = 'Contact@stayprime.com';

  final List<FaqItem> allFaqs = [
    FaqItem(
      question: 'How do I manage my notifications?',
      answer:
          'Go to Profile > Notification to turn booking updates, offers, and review alerts on or off. Changes apply immediately.',
      category: FaqCategory.account,
    ),
    FaqItem(
      question: 'What payment methods are accepted?',
      answer:
          'We accept major credit and debit cards. Additional payment options may vary by region.',
      category: FaqCategory.payment,
    ),
    FaqItem(
      question: 'How do I contact customer support?',
      answer:
          'Open Help & Support > Contact Us > Customer Services to call our team or email us anytime.',
      category: FaqCategory.service,
    ),
    FaqItem(
      question:
          "I was charged but my booking didn't go through. What should I do?",
      answer:
          'Please contact support with your payment reference. Our team will verify the transaction and assist within 24 hours.',
      category: FaqCategory.payment,
    ),
    FaqItem(
      question: 'Can I cancel my booking?',
      answer:
          'Yes. Open your booking details and select Cancel. Cancellation policies depend on the listing terms.',
      category: FaqCategory.booking,
    ),
    FaqItem(
      question: 'How do I check my cancelled bookings?',
      answer:
          'Go to your bookings list and filter by Cancelled to view all cancelled reservations.',
      category: FaqCategory.booking,
    ),
  ];

  Future<void> copyEmail(String mail) async {
    await Clipboard.setData(ClipboardData(text: mail));
    Get.snackbar(
      'Copied',
      'Email copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }


  String categoryLabel(FaqCategory cat) {
    switch (cat) {
      case FaqCategory.all:
        return 'All';
      case FaqCategory.account:
        return 'Account';
      case FaqCategory.payment:
        return 'Payment';
      case FaqCategory.service:
        return 'Service';
      case FaqCategory.booking:
        return 'Booking';
    }
  }

  // List<FaqItem> get filteredFaqs {
  //   if (selectedCategory.value == FaqCategory.all) return allFaqs;
  //   return allFaqs.where((f) => f.category == selectedCategory.value).toList();
  // }
  List<dynamic> get filteredFaqs {
    final data = faqsData.value;

    if (data == null) return [];

    List<dynamic> allItems = [
      ...(data.account ?? []),
      ...(data.payment ?? []),
    ];

    if (selectedCategory.value == FaqCategory.all) {
      return allItems;
    }

    return allItems.where((item) {
      return item.category?.toLowerCase() ==
          categoryLabel(selectedCategory.value).toLowerCase();
    }).toList();
  }

  void selectTab(HelpSupportTab tab) {
    selectedTab.value = tab;
  }

  void selectCategory(FaqCategory category) {
    selectedCategory.value = category;
    expandedFaqIndex.value = null;
  }

  void toggleFaq(int index) {
    if (expandedFaqIndex.value == index) {
      expandedFaqIndex.value = null;
    } else {
      expandedFaqIndex.value = index;
    }
  }

  final RxBool showCustomerService = false.obs;

  void openCustomerServices() {
    showCustomerService.value = true;
  }

  void closeCustomerServices() {
    showCustomerService.value = false;
  }
  // void openCustomerServices() {
  //   Get.to(() => CustomerServicesScreen());
  // }

  @override
  void onInit() {
    super.onInit();
    getSupportContact();
    landlordFaqs();
  }

  Future<void> callNumber(String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    print('cleanedNumber == $cleanedNumber');

    final Uri uri = Uri.parse('tel:$cleanedNumber');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      print('Error');
      // Get.snackbar(
      //   'Error',
      //   'Could not launch dialer',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
    }
  }

  Future<void> getSupportContact() async {
    debugPrint("getSupportContact");
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();

      String token = prefs.getString("token") ?? "";

      String url =
          AppConstant.baseUrl + AppConstant.commonSupportContact;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      debugPrint("url===$url");
      debugPrint(response.body);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        SupportContactModel model =
        SupportContactModel.fromJson(jsonData);

        supportData.value = model.data;
      } else {
        Get.snackbar("Error", "Failed to load support details");
      }
    } catch (e) {
      debugPrint("Support Contact Error => $e");
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> landlordFaqs() async {
    debugPrint("landlordFaqs");
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String url = "";
      String token = prefs.getString("token") ?? "";
      String whichLogin = prefs.getString("whichLogin") ?? "";

      if(whichLogin=='1'){
        url = AppConstant.baseUrl + AppConstant.tenantFaqs;
      }else{
        url = AppConstant.baseUrl + AppConstant.landlordFaqs;
      }


      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      debugPrint("url===$url");
      debugPrint(response.body);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        LandlordFaqsModel model =
        LandlordFaqsModel.fromJson(jsonData);

        faqsData.value = model.data;
      } else {
        Get.snackbar("Error", "Failed to load support details");
      }
    } catch (e) {
      debugPrint("Support Contact Error => $e");
    } finally {
      isLoading.value = false;
    }
  }
}
