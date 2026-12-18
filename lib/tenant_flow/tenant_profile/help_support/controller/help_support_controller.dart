import 'package:get/get.dart';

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

  List<FaqItem> get filteredFaqs {
    if (selectedCategory.value == FaqCategory.all) return allFaqs;
    return allFaqs.where((f) => f.category == selectedCategory.value).toList();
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
}
