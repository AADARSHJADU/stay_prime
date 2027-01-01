import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stay_prime/landlord_flow/listing/model/get_listing_model.dart';
import 'package:stay_prime/landlord_flow/received_bookings/controller/received_bookings_controller.dart';
import 'package:stay_prime/landlord_flow/received_bookings/model/landlord_received_booking_model.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

class ReceivedBookingsScreen extends StatelessWidget {
  ReceivedBookingsScreen({super.key});

  final ReceivedBookingsController controller = Get.put(
    ReceivedBookingsController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: InkWell(
          onTap: () => Get.back(),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: SvgPicture.asset(
              ProjectImages.arrowBack,
              width: 15,
              height: 15,
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          'Received Bookings',
          style: GoogleFonts.poppins(
            color: AppColor.textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildFiltersSection(context),
          Expanded(
            child: Obx(() {
              if (controller.isSaleEnquiriesView) {
                if (controller.isLoading.value &&
                    controller.saleEnquiries.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                      strokeWidth: 3,
                    ),
                  );
                }
                final enquiries = controller.filteredSaleEnquiries;
                return RefreshIndicator(
                  strokeWidth: 2,
                  color: AppColor.primaryColor,
                  onRefresh: controller.refreshBookings,
                  child: enquiries.isEmpty
                      ? _emptyList(
                          title: 'No Sale Enquiries Yet',
                          subtitle:
                              'Buyer enquiries for your sale properties will appear here.',
                        )
                      : ListView.separated(
                          controller: controller.scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: enquiries.length +
                              (controller.isLoadingMore.value ? 1 : 0),
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 14),
                          itemBuilder: (_, index) {
                            if (index == enquiries.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            return _saleEnquiryCard(enquiries[index]);
                          },
                        ),
                );
              }

              if (controller.isPropertyListingsView) {
                if (controller.isLoading.value &&
                    controller.propertyListings.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                      strokeWidth: 3,
                    ),
                  );
                }
                final listings = controller.propertyListings;
                return RefreshIndicator(
                  strokeWidth: 2,
                  color: AppColor.primaryColor,
                  onRefresh: controller.refreshBookings,
                  child: listings.isEmpty
                      ? _emptyList(
                          title: 'No Properties Found',
                          subtitle:
                              'Properties matching your selected filters will appear here.',
                        )
                      : ListView.separated(
                          controller: controller.scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: listings.length +
                              (controller.isLoadingMore.value ? 1 : 0),
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 14),
                          itemBuilder: (_, index) {
                            if (index == listings.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            return _propertyListingCard(listings[index]);
                          },
                        ),
                );
              }

              if (controller.isLoading.value &&
                  controller.shortStayBookings.isEmpty &&
                  controller.longStayBookings.isEmpty) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: 3,
                  ),
                );
              }

              final bookings = controller.filteredBookings;
              return RefreshIndicator(
                strokeWidth: 2,
                color: AppColor.primaryColor,
                onRefresh: controller.refreshBookings,
                child: bookings.isEmpty
                    ? _emptyList(
                        title: controller.selectedStayFilter.value ==
                                BookingStayFilter.shortStay
                            ? 'No Short Stay Bookings Yet'
                            : controller.selectedStayFilter.value ==
                                    BookingStayFilter.longStay
                                ? 'No Long Stay Applications Yet'
                                : 'No Received Bookings Found',
                        subtitle:
                            'Received tenant bookings and applications matching your filters will appear here.',
                      )
                    : ListView.separated(
                        controller: controller.scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: bookings.length +
                            (controller.isLoadingMore.value ? 1 : 0),
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 14),
                        itemBuilder: (_, index) {
                          if (index == bookings.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          return _bookingCard(bookings[index]);
                        },
                      ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Obx(() {
        final activePurpose = controller.selectedPurposeFilter.value;
        final activeMainFilter = controller.selectedMainFilter.value;
        final filterOptions = controller.availableMainFilters;
        final selectedFilterValue = filterOptions.contains(activeMainFilter)
            ? activeMainFilter
            : filterOptions.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Purpose Tabs: All | Rent | Sale
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xffF3F4F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  _segmentTab(
                    label: 'All',
                    selected: activePurpose == BookingPurposeFilter.all,
                    onTap: () =>
                        controller.selectPurposeFilter(BookingPurposeFilter.all),
                  ),
                  _segmentTab(
                    label: 'Rent',
                    selected: activePurpose == BookingPurposeFilter.rent,
                    onTap: () => controller
                        .selectPurposeFilter(BookingPurposeFilter.rent),
                  ),
                  _segmentTab(
                    label: 'Sale',
                    selected: activePurpose == BookingPurposeFilter.sale,
                    onTap: () => controller
                        .selectPurposeFilter(BookingPurposeFilter.sale),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 2. Main Filter Dropdown (All Properties, Boosted, Bookings / Sale Enquiries, Active, Pending, Rejected, Archived)
            _styledDropdown<ReceivedMainFilter>(
              value: selectedFilterValue,
              items: filterOptions
                  .map(
                    (f) => DropdownMenuItem<ReceivedMainFilter>(
                      value: f,
                      child: Text(
                        f.label,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) controller.selectMainFilter(val);
              },
            ),

            // 3. When Property Listings filter is active (not Bookings & not Sale Enquiries):
            // Show Search bar + Sale Status dropdown (on Sale) + Sort dropdown (Newest/Oldest first)
            if (controller.isPropertyListingsView) ...[
              const SizedBox(height: 10),
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xffF9FAFB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xffE5E7EB)),
                ),
                child: TextField(
                  controller: controller.searchController,
                  onChanged: controller.onSearchChanged,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColor.textColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search title, city or ID',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColor.greyColor,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                      color: AppColor.greyColor,
                    ),
                    suffixIcon: controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            onPressed: controller.clearSearch,
                            icon: Icon(
                              Icons.close,
                              size: 16,
                              color: AppColor.greyColor,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (activePurpose == BookingPurposeFilter.sale) ...[
                    Expanded(
                      child: _styledDropdown<String>(
                        value: controller.selectedSaleStatusFilter.value,
                        items: [
                          for (final opt in const [
                            ('all', 'All Sale Statuses'),
                            ('for_sale', 'For Sale'),
                            ('under_offer', 'Under Offer'),
                            ('sold', 'Sold'),
                          ])
                            DropdownMenuItem<String>(
                              value: opt.$1,
                              child: Text(
                                opt.$2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColor.textColor,
                                ),
                              ),
                            ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.selectSaleStatusFilter(val);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _styledDropdown<String>(
                      value: controller.selectedSort.value,
                      items: [
                        DropdownMenuItem<String>(
                          value: 'newest',
                          child: Text(
                            'Newest first',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColor.textColor,
                            ),
                          ),
                        ),
                        DropdownMenuItem<String>(
                          value: 'oldest',
                          child: Text(
                            'Oldest first',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColor.textColor,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) controller.selectSortOrder(val);
                      },
                    ),
                  ),
                ],
              ),
            ],

            // 4. Inside Bookings view: Short Stay / Long Stay tabs + Booking State Chips
            if (controller.isBookingsView) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xffF3F4F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    _segmentTab(
                      label: 'All',
                      selected:
                          controller.selectedStayFilter.value == BookingStayFilter.all,
                      onTap: () =>
                          controller.selectStayFilter(BookingStayFilter.all),
                    ),
                    _segmentTab(
                      label: 'Short Stay',
                      selected: controller.selectedStayFilter.value ==
                          BookingStayFilter.shortStay,
                      onTap: () => controller
                          .selectStayFilter(BookingStayFilter.shortStay),
                    ),
                    _segmentTab(
                      label: 'Long Stay',
                      selected: controller.selectedStayFilter.value ==
                          BookingStayFilter.longStay,
                      onTap: () => controller
                          .selectStayFilter(BookingStayFilter.longStay),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final opt in const [
                      (BookingStateFilter.all, 'All'),
                      (BookingStateFilter.active, 'Active'),
                      (BookingStateFilter.pending, 'Pending'),
                      (BookingStateFilter.rejected, 'Rejected'),
                      (BookingStateFilter.archived, 'Archived'),
                      (BookingStateFilter.boosted, 'Boosted'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _chipButton(
                          label: opt.$2,
                          selected: controller.selectedStateFilter.value == opt.$1,
                          dotColor: _stateDotColor(opt.$1),
                          onTap: () => controller.selectStateFilter(opt.$1),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _styledDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 20,
            color: AppColor.textColor,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _segmentTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColor.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? AppColor.whiteColor : const Color(0xff6B7280),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chipButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? dotColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColor.primaryColor : AppColor.whiteColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColor.primaryColor : const Color(0xffE5E7EB),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null && !selected) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: selected ? AppColor.whiteColor : AppColor.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color? _stateDotColor(BookingStateFilter state) {
    switch (state) {
      case BookingStateFilter.all:
        return null;
      case BookingStateFilter.active:
        return const Color(0xff16A34A);
      case BookingStateFilter.pending:
        return const Color(0xffF59E0B);
      case BookingStateFilter.rejected:
        return const Color(0xffDC2626);
      case BookingStateFilter.archived:
        return const Color(0xff6B7280);
      case BookingStateFilter.boosted:
        return AppColor.primaryColor;
    }
  }

  Widget _emptyList({required String title, required String subtitle}) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 80),
        Icon(Icons.calendar_today_outlined,
            size: 48, color: Colors.grey.shade400),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColor.textColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColor.greyColor,
          ),
        ),
      ],
    );
  }

  Widget _propertyListingCard(Items item) {
    final targetId = (item.listingId ?? item.id?.toString() ?? '').trim();
    final isSale = item.purpose?.toLowerCase() == 'sale';
    final isArchived = item.isArchived == true;
    final isBooked = item.isBooked == true;
    final status = (item.status ?? 'pending').toLowerCase();
    final isBoostedActive = ListingUtils.isListingBoostActive(
      isActivelyBoosted: item.isActivelyBoosted,
      isBoosted: item.isBoosted,
      boostExpiresAt: item.boostExpiresAt,
    );
    final boostDaysLeft = ListingUtils.boostDaysRemaining(item.boostExpiresAt);
    final canBoost = ListingUtils.canBoostListing(
      status: item.status,
      isArchived: item.isArchived,
      purpose: item.purpose,
      isBooked: item.isBooked,
      saleStatus: item.saleStatus,
      isActivelyBoosted: item.isActivelyBoosted,
      isBoosted: item.isBoosted,
      boostExpiresAt: item.boostExpiresAt,
    );

    String? rawImage;
    final images = item.images ?? [];
    if (images.isNotEmpty) {
      final mainImg = images.firstWhere(
        (img) => img.isMain == true,
        orElse: () => images.first,
      );
      rawImage = mainImg.imageUrl;
    }
    final imageUrl = ListingUtils.resolveImageUrl(rawImage);
    final location = [item.address1, item.city, item.state]
        .where((e) => e != null && e.trim().isNotEmpty)
        .join(', ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xffE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 78,
                        height: 78,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _propertyStatusBadge(
                          status: status,
                          isArchived: isArchived,
                          isBooked: isBooked,
                        ),
                        if (isBoostedActive)
                          _pill(
                            label: boostDaysLeft > 0
                                ? 'Boosted • ${boostDaysLeft}d left'
                                : 'Boosted',
                            bg: const Color(0xffFEF3C7),
                            fg: const Color(0xffB45309),
                          ),
                        _pill(
                          label: isSale ? 'For Sale' : 'For Rent',
                          bg: const Color(0xffEFF6FF),
                          fg: AppColor.primaryColor,
                        ),
                        if ((item.stayType ?? '').isNotEmpty)
                          _pill(
                            label: item.stayType!.replaceAll('_', ' '),
                            bg: const Color(0xffEEF2FF),
                            fg: const Color(0xff4338CA),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title ?? 'Untitled Property',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),
                    if (location.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColor.greyColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isSale
                    ? ListingUtils.formatPriceNumber(
                        item.salePrice ?? 0,
                        currency: item.currency ?? 'XAF',
                      )
                    : '${ListingUtils.formatPriceNumber(item.rentPrice ?? 0, currency: item.currency ?? 'XAF')}/${_formatRentUnit(item.rentPriceUnit)}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.primaryColor,
                ),
              ),
              Row(
                children: [
                  Icon(Icons.remove_red_eye_outlined,
                      size: 13, color: AppColor.primaryColor),
                  const SizedBox(width: 4),
                  Text(
                    '${item.viewsCount ?? 0}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.favorite,
                      size: 13, color: Color(0xffEF4444)),
                  const SizedBox(width: 4),
                  Text(
                    '${item.favCount ?? 0}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (status == 'rejected' &&
              (item.rejectionReason ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Reason: ${item.rejectionReason}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xffDC2626),
              ),
            ),
          ],
          if (isSale) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Sale status:',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColor.greyColor,
                  ),
                ),
                const SizedBox(width: 8),
                if (status == 'approved')
                  PopupMenuButton<String>(
                    onSelected: (val) => controller.onUpdateSaleStatus(
                      listingId: targetId,
                      saleStatus: val,
                    ),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'for_sale', child: Text('For Sale')),
                      PopupMenuItem(
                        value: 'under_offer',
                        child: Text('Under Offer'),
                      ),
                      PopupMenuItem(value: 'sold', child: Text('Sold')),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffEFF6FF),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColor.primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ListingUtils.formatSaleStatus(item.saleStatus),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColor.primaryColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: AppColor.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Text(
                    '${ListingUtils.formatSaleStatus(item.saleStatus)} (Pending approval)',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColor.greyColor,
                    ),
                  ),
              ],
            ),
          ],
          const Divider(height: 20, color: Color(0xffF1F5F9)),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _cardActionBtn(
                icon: Icons.visibility_outlined,
                label: 'View',
                onTap: () => controller.openListingDetails(targetId),
                outlined: true,
              ),
              _cardActionBtn(
                icon: Icons.edit_outlined,
                label: 'Edit',
                onTap: () => controller.onEditListing(targetId),
              ),
              if (canBoost)
                _cardActionBtn(
                  icon: Icons.bolt,
                  label: 'Boost',
                  backgroundColor: const Color(0xffF59E0B),
                  onTap: () => controller.onBoostListing(targetId),
                ),
              if (isSale)
                _cardActionBtn(
                  icon: Icons.chat_bubble_outline,
                  label: 'Messages',
                  outlined: true,
                  onTap: () =>
                      controller.openMessagesForListing(purpose: item.purpose),
                ),
              _cardActionBtn(
                icon: isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
                label: isArchived ? 'Unarchive' : 'Archive',
                outlined: true,
                onTap: () =>
                    controller.onToggleArchiveListing(targetId, !isArchived),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardActionBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool outlined = false,
    Color? backgroundColor,
  }) {
    final bg = outlined
        ? AppColor.whiteColor
        : (backgroundColor ?? AppColor.primaryColor);
    final fg = outlined ? AppColor.textColor : AppColor.whiteColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: outlined
              ? Border.all(color: const Color(0xffE5E7EB))
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _propertyStatusBadge({
    required String status,
    required bool isArchived,
    required bool isBooked,
  }) {
    if (isBooked) {
      return _pill(
        label: 'Booked',
        bg: const Color(0xffF3E8FF),
        fg: const Color(0xff6B21A8),
      );
    }
    if (isArchived) {
      return _pill(
        label: 'Archived',
        bg: const Color(0xffF3F4F6),
        fg: const Color(0xff4B5563),
      );
    }
    if (status == 'approved' || status == 'available') {
      return _pill(
        label: 'Active',
        bg: const Color(0xffECFDF5),
        fg: const Color(0xff15803D),
      );
    }
    if (status == 'pending') {
      return _pill(
        label: 'Pending',
        bg: const Color(0xffFEF3C7),
        fg: const Color(0xffB45309),
      );
    }
    return _pill(
      label: status.toUpperCase(),
      bg: const Color(0xffFEF2F2),
      fg: const Color(0xffDC2626),
    );
  }

  String _formatRentUnit(String? unit) {
    switch ((unit ?? '').toLowerCase()) {
      case 'per_day':
        return 'day';
      case 'per_week':
        return 'week';
      case 'per_year':
        return 'year';
      case 'per_month':
      default:
        return 'month';
    }
  }

  Widget _bookingCard(ReceivedBookingItem bk) {
    final listing = bk.listing;
    final tenant = bk.tenant;
    final payment = bk.payment;
    final imageUrl = ListingUtils.resolveImageUrl(listing.imageUrl);
    final isLongStay = bk.isLongStay;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xffE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _pill(
                          label: isLongStay ? 'Long Stay' : 'Short Stay',
                          bg: isLongStay
                              ? const Color(0xffEEF2FF)
                              : const Color(0xffECFEFF),
                          fg: isLongStay
                              ? const Color(0xff4338CA)
                              : const Color(0xff0E7490),
                        ),
                        _bookingStatusPill(bk.status),
                        if (listing.hasActiveBoost)
                          _pill(
                            label: 'Boosted',
                            bg: const Color(0xffFEF3C7),
                            fg: const Color(0xffB45309),
                          ),
                        if (listing.isArchived)
                          _pill(
                            label: 'Archived',
                            bg: const Color(0xffF3F4F6),
                            fg: const Color(0xff4B5563),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      listing.displayAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColor.greyColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ListingUtils.formatPriceNumber(
                  payment?.amount ?? listing.displayPrice,
                  currency: listing.currency,
                ),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.primaryColor,
                ),
              ),
              Row(
                children: [
                  Text(
                    'Ref: ${bk.bookingId}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColor.greyColor,
                    ),
                  ),
                  if (bk.listingId.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => controller.openListingDetails(bk.listing.listingId),
                      child: Text(
                        'View Details',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColor.primaryColor,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xffF1F5F9)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xffF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xffE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLongStay ? 'Tenant Applicant Profile' : 'Guest Information',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColor.greyColor,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.person_outline,
                        size: 15, color: AppColor.primaryColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tenant.name,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textColor,
                        ),
                      ),
                    ),
                    if (tenant.id != null)
                      Text(
                        '#${tenant.id}',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColor.greyColor,
                        ),
                      ),
                  ],
                ),
                if (tenant.mobile.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () => controller.callTenant(tenant.mobile),
                    child: Row(
                      children: [
                        const Icon(Icons.phone_outlined,
                            size: 14, color: Color(0xff16A34A)),
                        const SizedBox(width: 6),
                        Text(
                          tenant.mobile,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (tenant.email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.email_outlined,
                          size: 14, color: AppColor.greyColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          tenant.email,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColor.greyColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (!isLongStay && payment != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xffF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xffE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Collection Payment Details',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColor.greyColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _kvRow('Gateway', payment.paymentGateway),
                  if (payment.payerMobileNumber.isNotEmpty &&
                      payment.payerMobileNumber.toLowerCase() != 'card')
                    _kvRow('Payer Account', payment.payerMobileNumber),
                  _kvRow(
                    'Payment Status',
                    payment.status.toUpperCase(),
                    valueColor: payment.status == 'successful'
                        ? const Color(0xff16A34A)
                        : payment.status == 'failed'
                            ? const Color(0xffDC2626)
                            : const Color(0xffD97706),
                  ),
                  _kvRow('Payment ID', payment.paymentId),
                ],
              ),
            ),
          ],
          if (isLongStay) ...[
            const SizedBox(height: 12),
            Obx(() {
              final isUpdating =
                  controller.updatingBookingId.value == bk.bookingId;
              if (!bk.isApprovedOrCompleted) {
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isUpdating
                        ? null
                        : () => controller
                            .approveLongStayApplication(bk.bookingId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryColor,
                      foregroundColor: AppColor.whiteColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: isUpdating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(
                      isUpdating ? 'Updating...' : 'Approve Application',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xffA7F3D0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle,
                        size: 16, color: Color(0xff16A34A)),
                    const SizedBox(width: 6),
                    Text(
                      'Application Approved',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xff065F46),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (bk.createdDateTime != null) ...[
            const SizedBox(height: 10),
            Text(
              'Created on ${DateFormat('dd MMM yyyy, hh:mm a').format(bk.createdDateTime!.toLocal())}',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: AppColor.greyColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _saleEnquiryCard(ReceivedSaleEnquiryItem item) {
    final imageUrl = ListingUtils.resolveImageUrl(item.imageUrl);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),
                    if (item.location.isNotEmpty)
                      Text(
                        item.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColor.greyColor,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      'Buyer: ${item.buyerName}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (item.unreadCount > 0)
                _pill(
                  label: '${item.unreadCount} unread',
                  bg: const Color(0xffEFF6FF),
                  fg: AppColor.primaryColor,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.latestMessage,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColor.greyColor,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => controller.openSaleEnquiryChat(item),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                foregroundColor: AppColor.whiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'View Conversation',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kvRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 11, color: AppColor.greyColor),
          ),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColor.textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookingStatusPill(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'approved':
        return _pill(
          label: status.toUpperCase(),
          bg: const Color(0xffECFDF5),
          fg: const Color(0xff15803D),
        );
      case 'completed':
        return _pill(
          label: 'COMPLETED',
          bg: const Color(0xffEFF6FF),
          fg: const Color(0xff1D4ED8),
        );
      case 'cancelled':
      case 'rejected':
        return _pill(
          label: status.toUpperCase(),
          bg: const Color(0xffFEF2F2),
          fg: const Color(0xffDC2626),
        );
      default:
        return _pill(
          label: status.toUpperCase(),
          bg: const Color(0xffFEF3C7),
          fg: const Color(0xffB45309),
        );
    }
  }

  Widget _pill({
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 72,
      height: 72,
      color: const Color(0xffE5E7EB),
      child: Icon(Icons.home_outlined, color: Colors.grey.shade500),
    );
  }
}
