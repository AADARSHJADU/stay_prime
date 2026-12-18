import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/stripe_connect_controller.dart';

class StripeConnectScreen extends StatelessWidget {
  StripeConnectScreen({super.key});
  final StripeConnectController c =
  Get.put(StripeConnectController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment Setup")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Obx(() {
          if (c.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (c.detailsSubmitted.value && c.payoutsEnabled.value) {
            return const Center(
              child: Text("✅ You're connected with Stripe and ready to receive payouts."),
            );
          }

          return Center(
            child: ElevatedButton(
              onPressed: c.startStripeOnboarding,
              child: const Text("Connect with Stripe"),
            ),
          );
        }),
      ),
    );
  }
}