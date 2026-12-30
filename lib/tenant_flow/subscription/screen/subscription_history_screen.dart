import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stay_prime/utils/images.dart';

import 'package:stay_prime/tenant_flow/subscription/screen/tenant_subscription_screen.dart';
import '../../../utils/app_color.dart';
import '../controller/tenant_subscription_status_controller.dart';
import '../model/active_boost_model.dart';
import '../model/subscription_history_modek.dart' as history;

class TenantSubscriptionStatusScreen extends StatelessWidget {
  TenantSubscriptionStatusScreen({super.key});

  final TenantSubscriptionStatusController controller =
  Get.put(TenantSubscriptionStatusController());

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
            c.isLandlordMode.value ? 'My Property Boosts' : 'My Subscription',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: c.refresh,
        strokeWidth: 3,
        color: AppColor.primaryColor,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    c.isLandlordMode.value ? 'Active Boosts' : 'Active Plan',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColor.textColor,
                    ),
                  ),
                  if (c.isLandlordMode.value)
                    TextButton.icon(
                      onPressed: () => Get.to(
                        () => TenantSubscriptionScreen(),
                        arguments: {'whichCall': 'landlord'},
                      ),
                      icon: Icon(Icons.bolt, color: AppColor.primaryColor, size: 18),
                      label: Text(
                        'Boost Property',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (c.isLoading.value) {
                return  Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,)),
                );
              }

              if (c.isLandlordMode.value) {
                if (c.activeBoosts.isEmpty) {
                  return _emptyBoostCard();
                }
                return Column(
                  children: c.activeBoosts.map(_activeBoostCard).toList(),
                );
              }

              if (!c.hasActiveSubscription.value) {
                return _emptyActiveCard();
              }

              return _activePlanCard(c);
            }),
            const SizedBox(height: 24),
            Text(
              'Subscription History',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColor.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (c.isHistoryLoading.value) {
                return  Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,)),
                );
              }

              if (c.historyItems.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No subscription history yet',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xff7E7E7E),
                      ),
                    ),
                  ),
                );
              }

              return Column(
                children: c.historyItems
                    .map((item) => _historyCard(item))
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _cardShell({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _emptyActiveCard() {
    return _cardShell(
      child: Text(
        'You don\'t have an active subscription right now.',
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: const Color(0xff7E7E7E),
        ),
      ),
    );
  }

  Widget _emptyBoostCard() {
    return _cardShell(
      child: Text(
        'No active property boosts. Listing properties is free — boost any approved property to appear first.',
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: const Color(0xff7E7E7E),
        ),
      ),
    );
  }

  Widget _activeBoostCard(ActiveBoostModel boost) {
    final prop = boost.listing;
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  prop?.title ?? prop?.listingId ?? 'Boosted Property',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColor.textColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColor.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${boost.daysRemaining}d left',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColor.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _row('Boost Plan', boost.plan?.name ?? '—'),
          _row('Property ID', prop?.listingId ?? '—'),
          _row('Expires On', formatDate(boost.endDate ?? '')),
        ],
      ),
    );
  }

  Widget _activePlanCard(TenantSubscriptionStatusController c) {
    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset(ProjectImages.activePlan,width: 20,height: 20,),
                  SizedBox(width: 10,),
                  Text(
                    c.planName,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColor.textColor,
                    ),
                  ),
                ],
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: c.planStatus.toLowerCase() == 'active'
                      ? const Color(0xffE8F8EE)
                      : const Color(0xffFCEEEE),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  c.planStatus.isEmpty ? '—' : c.planStatus,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: c.planStatus.toLowerCase() == 'active'
                        ? const Color(0xff1C9A56)
                        : const Color(0xffD64545),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            c.planDesc,
            style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xff7E7E7E)),
          ),
          const SizedBox(height: 12),
          _row('Price', 'XAF ${c.planPrice}'),
          _row('Duration', '${c.planDuration} days'),
          _row('Start Date', formatDate(c.startDate.toString())),
          _row('End Date',formatDate(c.endDate.toString())),
        ],
      ),
    );
  }

  Widget _historyCard(history.GetSubscriptionHistoryDataModel item) {
    final plan = item.plan;
    final txn = item.transaction;
    final status = item.status ?? '';

    return _cardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  plan?.name ?? '—',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: status.toLowerCase() == 'active'
                      ? const Color(0xffE8F8EE)
                      : const Color(0xffF3F4F6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status.isEmpty ? '—' : status,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: status.toLowerCase() == 'active'
                        ? const Color(0xff1C9A56)
                        : const Color(0xff6B7280),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (item.listing != null)
            _row('Property', '${item.listing?.title ?? ''} (${item.listing?.listingId ?? ''})'),
          _row('Duration', '${formatDate(item.startDate.toString()) ?? '—'} to ${formatDate(item.endDate.toString()) ?? '—'}'),
          _row('Amount', '${txn?.currency ?? ''} ${txn?.amount ?? '—'}'),
          _row('Payment Method', txn?.paymentMethod ?? '—'),
          _row('Transaction ID', txn?.transactionId ?? '—'),
          _row('Payment Status', txn?.paymentStatus ?? '—'),
        ],
      ),
    );
  }

  String formatDate(String date) {
    try {
      return DateFormat('MMM dd, yyyy')
          .format(DateTime.parse(date).toLocal());
    } catch (e) {
      return date;
    }
  }

  Widget _row(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              key,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xff7E7E7E),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColor.textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}