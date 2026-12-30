import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/subscription/controller/tenant_subscription_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/common_button.dart';

import '../model/get_subscriptions_plan_model.dart';


class TenantSubscriptionScreen extends StatelessWidget {
  TenantSubscriptionScreen({super.key});

  final TenantSubscriptionController controller =
  Get.put(TenantSubscriptionController());

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Obx(
          () => Text(
            c.isLandlordBoost ? 'Boost Property' : 'Subscription',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (c.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  c.errorMessage.value,
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.red),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: c.fetchPlans,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (c.getSubscriptionPlans.isEmpty) {
          return Center(
            child: Text(
              'No plans available',
              style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xff7E7E7E)),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              c.isLandlordBoost ? 'Choose a Booster Plan' : 'Choose a plan',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColor.textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              c.isLandlordBoost
                  ? 'Listing properties is free. Boost an approved property to appear first across StayPrime.'
                  : 'Subscribe to message landlords and property sellers directly.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xff7E7E7E),
                height: 1.4,
              ),
            ),
            if (c.isLandlordBoost) ...[
              const SizedBox(height: 16),
              _propertySelector(c),
            ],
            const SizedBox(height: 20),
            ...c.getSubscriptionPlans.map((plan) => _planCard(c, plan)).toList(),
          ],
        );
      }),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Obx(
                () => CommonButton(
              title: c.isProcessing.value
                  ? 'Processing...'
                  : c.selectedPlan == null
                  ? (c.isLandlordBoost ? 'Boost Property' : 'Subscribe')
                  : '${c.isLandlordBoost ? 'Boost Now' : 'Subscribe'} — ${c.priceLabel(c.selectedPlan!.price)}',
              onTap: (c.isProcessing.value || c.selectedPlan == null)
                  ? () {}
                  : (){
                c.subscribe();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _propertySelector(TenantSubscriptionController c) {
    if (c.isLoadingProperties.value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(color: AppColor.primaryColor),
      );
    }
    if (c.targetListingId.value.isNotEmpty && c.eligibleProperties.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColor.primaryColor.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColor.primaryColor.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Icon(Icons.bolt, color: AppColor.primaryColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                c.targetListingTitle.value.isNotEmpty
                    ? '${c.targetListingTitle.value} (${c.targetListingId.value})'
                    : 'Property: ${c.targetListingId.value}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textColor,
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (c.eligibleProperties.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xffE5E7EB)),
        ),
        child: Text(
          'No eligible approved properties available to boost right now.',
          style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xff7E7E7E)),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: c.eligibleProperties.any((e) => e.listingId == c.targetListingId.value)
              ? c.targetListingId.value
              : c.eligibleProperties.first.listingId,
          items: c.eligibleProperties.map((prop) {
            final purposeLabel = prop.purpose == 'sale' ? 'Sale' : 'Rent';
            return DropdownMenuItem<String>(
              value: prop.listingId ?? '',
              child: Text(
                '${prop.title ?? prop.listingId} ($purposeLabel)',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textColor,
                ),
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val == null) return;
            final match = c.eligibleProperties
                .firstWhereOrNull((e) => e.listingId == val);
            if (match != null) c.selectBoostProperty(match);
          },
        ),
      ),
    );
  }

  Widget _planCard(TenantSubscriptionController c, GetSubscriptionsPlanItems plan) {
    return Obx(() {
      final selected = c.selectedPlanId.value == plan.id;
      return GestureDetector(
        onTap: () => c.selectPlan(plan.id ?? 0),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColor.primaryColor : const Color(0xffE5E7EB),
              width: selected ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColor.primaryColor : const Color(0xff9CA3AF),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.name ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.durationLabel(plan.durationDays),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xff7E7E7E),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                c.priceLabel(plan.price),
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColor.primaryColor,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// class TenantSubscriptionScreen extends StatelessWidget {
//   TenantSubscriptionScreen({super.key});
//
//   final TenantSubscriptionController controller =
//       Get.put(TenantSubscriptionController());
//
//   @override
//   Widget build(BuildContext context) {
//     final c = controller;
//     return Scaffold(
//       backgroundColor: const Color(0xffF9FAFB),
//       appBar: AppBar(
//         backgroundColor: AppColor.primaryColor,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
//           onPressed: Get.back,
//         ),
//         centerTitle: true,
//         title: Text(
//           'Subscription',
//           style: GoogleFonts.poppins(
//             color: Colors.white,
//             fontSize: 15,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           Text(
//             'Choose a plan',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.w700,
//               color: AppColor.textColor,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             'Subscribe to message landlords and access landlord mobile contact.',
//             style: GoogleFonts.poppins(
//               fontSize: 12,
//               color: const Color(0xff7E7E7E),
//               height: 1.4,
//             ),
//           ),
//           const SizedBox(height: 20),
//           Obx(
//             () => Column(
//               children: c.plans
//                   .map((plan) => _planCard(c, plan))
//                   .toList(),
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//           child: Obx(
//             () => CommonButton(
//               title: c.isProcessing.value
//                   ? 'Processing...'
//                   : 'Subscribe — ${c.selectedPlan.priceLabel}',
//               onTap: c.isProcessing.value ? () {} : c.subscribe,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _planCard(TenantSubscriptionController c, TenantSubscriptionPlan plan) {
//     final selected = c.selectedPlanId.value == plan.id;
//     return GestureDetector(
//       onTap: () => c.selectPlan(plan.id),
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: selected ? AppColor.primaryColor : const Color(0xffE5E7EB),
//             width: selected ? 1.5 : 1,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Icon(
//               selected ? Icons.radio_button_checked : Icons.radio_button_off,
//               color: selected ? AppColor.primaryColor : const Color(0xff9CA3AF),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Text(
//                         plan.title,
//                         style: GoogleFonts.poppins(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w600,
//                           color: AppColor.textColor,
//                         ),
//                       ),
//                       if (plan.isPopular) ...[
//                         const SizedBox(width: 8),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 2,
//                           ),
//                           decoration: BoxDecoration(
//                             color: const Color(0xffF4F7FF),
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                           child: Text(
//                             'Popular',
//                             style: GoogleFonts.poppins(
//                               fontSize: 9,
//                               fontWeight: FontWeight.w600,
//                               color: AppColor.primaryColor,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     plan.durationLabel,
//                     style: GoogleFonts.poppins(
//                       fontSize: 11,
//                       color: const Color(0xff7E7E7E),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Text(
//               plan.priceLabel,
//               style: GoogleFonts.poppins(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w700,
//                 color: AppColor.primaryColor,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
