import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:stay_prime/tenant_flow/dashboard/controller/tenant_see_all_controller.dart';
import 'package:stay_prime/tenant_flow/dashboard/model/tenant_listing_model.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

class TenantSeeAllScreen extends StatelessWidget {
  final String? initialSection;
  final String? categoryName;
  final int? listingTypeId;
  final int? propertyTypeId;
  final String purpose;

  const TenantSeeAllScreen({
    super.key,
    this.initialSection,
    this.categoryName,
    this.listingTypeId,
    this.propertyTypeId,
    this.purpose = 'rent',
  });

  @override
  Widget build(BuildContext context) {
    final tag = categoryName != null
        ? 'cat_${purpose}_${propertyTypeId ?? listingTypeId ?? categoryName}'
        : '${purpose}_${initialSection ?? 'see_all'}';

    final controller = Get.put(
      TenantSeeAllController(
        initialSection: initialSection,
        categoryName: categoryName,
        listingTypeId: listingTypeId,
        propertyTypeId: propertyTypeId,
        purpose: purpose,
      ),
      tag: tag,
    );

    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, controller),
            _buildSearchAndFilters(controller),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return _buildShimmerList();
                }

                if (controller.listings.isEmpty) {
                  return _buildEmptyState(controller);
                }

                return RefreshIndicator(
                  color: AppColor.primaryColor,
                  onRefresh: () => controller.fetchListings(),
                  child: ListView.separated(
                    controller: controller.scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: controller.listings.length + 1,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      if (index == controller.listings.length) {
                        return _buildLoadMoreFooter(controller);
                      }

                      final item = controller.listings[index];
                      return _buildPropertyCard(context, controller, item);
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ── HEADER ─────────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context, TenantSeeAllController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xffF3F4F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 18,
                color: AppColor.textColor,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Obx(() {
                  final section = controller.selectedSection.value;
                  final displayTitle = controller.categoryName != null &&
                          controller.categoryName!.isNotEmpty
                      ? controller.categoryName!
                      : ((section == 'All' || section.isEmpty)
                          ? (controller.isSaleMode ? 'Properties for Sale' : 'All Stays')
                          : section);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${controller.totalCount.value} properties found',
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  );
                }),
              ),
              if (controller.isSaleMode)
                InkWell(
                  onTap: controller.openMapView,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.map_outlined, size: 16, color: AppColor.primaryColor),
                        const SizedBox(width: 4),
                        Text(
                          'Map',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColor.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      }

  // ── SEARCH & FILTER CHIPS ──────────────────────────────────────────────────

  Widget _buildSearchAndFilters(TenantSeeAllController controller) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          // Search Field
          Container(
            decoration: BoxDecoration(
              color: const Color(0xffF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onSearchChanged,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColor.textColor,
              ),
              decoration: InputDecoration(
                hintText: 'Search city, state, area, or stay...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.grey[500],
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: Obx(() {
                  if (controller.searchKeyword.value.isNotEmpty) {
                    return IconButton(
                      icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                      onPressed: controller.clearSearch,
                    );
                  }
                  return const SizedBox.shrink();
                }),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Horizontal Filter Chips
          SizedBox(
            height: 28,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.availableSections.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final section = controller.availableSections[index];
                return Obx(() {
                  final isSelected =
                      controller.selectedSection.value.toLowerCase() ==
                          section.toLowerCase();

                  return GestureDetector(
                    onTap: () => controller.onSectionChanged(section),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColor.primaryColor
                            : const Color(0xffF3F4F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        section,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.grey[700],
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── PROPERTY CARD ──────────────────────────────────────────────────────────

  Widget _buildPropertyCard(
    BuildContext context,
    TenantSeeAllController controller,
    Items item,
  ) {
    final imageUrl = _getImageUrl(item);
    final isFav = controller.isItemFavorited(item);

    return GestureDetector(
      onTap: () => controller.openPropertyDetail(item),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Stack
            Stack(
              children: [
                SizedBox(
                  height: 170,
                  width: double.infinity,
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: const Color(0xffE5E7EB),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xff2563EB),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 36,
                              ),
                            ),
                          ),
                        )
                      : Image.asset(
                          ProjectImages.propertyImg,
                          fit: BoxFit.cover,
                        ),
                ),

                // Gradient Overlay for readability
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.35),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.15),
                        ],
                      ),
                    ),
                  ),
                ),

                // Top Left Badges (Trending / Featured / Listing Type)
                Positioned(
                  top: 10,
                  left: 10,
                  child: Row(
                    children: [
                      if (item.isTrending == true) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xffF59E0B),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Trending',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (item.isFeatured == true) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primaryColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Featured',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.purpose == 'sale'
                              ? ListingUtils.formatSaleStatus(item.saleStatus)
                              : (item.listingType?.name ?? 'For Rent'),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Top Right Favorite Button
                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    onTap: () => controller.toggleFavorite(item),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: isFav
                          ? SvgPicture.asset(
                              ProjectImages.likeTrendingStay,
                              width: 18,
                              height: 18,
                            )
                          : SvgPicture.asset(
                              ProjectImages.disLike,
                              width: 18,
                              height: 18,
                            ),
                    ),
                  ),
                ),
              ],
            ),

            // Card Body
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price and Rating Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.purpose == 'sale'
                            ? '${item.currency ?? 'XAF'} ${ListingUtils.formatPriceNumber(item.salePrice)}'
                            : 'XAF ${_formatPrice(item.rentPrice)}/${_formatRentUnit(item.rentPriceUnit)}',
                        style: GoogleFonts.poppins(
                          color: AppColor.primaryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (item.purpose != 'sale')
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xffFBBF24),
                              size: 18,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              item.averageRating ?? '4.5',
                              style: GoogleFonts.poppins(
                                color: AppColor.textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              ' (${item.reviewsCount ?? 0})',
                              style: GoogleFonts.poppins(
                                color: Colors.grey[500],
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Title
                  Text(
                    item.title ??
                        '${item.roomDetails ?? ''} Stay in ${item.city ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Location
                  Row(
                    children: [
                      SvgPicture.asset(
                        ProjectImages.location,
                        width: 13,
                        height: 13,
                        colorFilter: ColorFilter.mode(
                          Colors.grey[600]!,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${item.address1 ?? ''}${item.city != null ? ', ${item.city}' : ''}${item.state != null ? ', ${item.state}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.grey[600],
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Amenity / Feature Badges
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (item.purpose == 'sale' && item.bedrooms != null)
                        _featureChip(
                          icon: Icons.bedroom_parent_outlined,
                          label: '${item.bedrooms} Beds',
                        ),
                      if (item.purpose != 'sale' &&
                          item.roomDetails != null &&
                          item.roomDetails!.isNotEmpty)
                        _featureChip(
                          icon: Icons.bedroom_parent_outlined,
                          label: item.roomDetails!,
                        ),
                      if (item.bathrooms != null)
                        _featureChip(
                          icon: Icons.bathtub_outlined,
                          label: '${item.bathrooms} Bath',
                        ),
                      if (item.purpose == 'sale' &&
                          item.landUseType != null &&
                          item.landUseType!.isNotEmpty)
                        _featureChip(
                          icon: Icons.landscape_outlined,
                          label: item.landUseType!,
                        ),
                      if (item.purpose != 'sale' &&
                          item.furnishingStatus != null &&
                          item.furnishingStatus!.isNotEmpty)
                        _featureChip(
                          icon: Icons.chair_outlined,
                          label: _capitalize(item.furnishingStatus!),
                        ),
                      if (item.propertyArea != null &&
                          item.propertyArea!.isNotEmpty)
                        _featureChip(
                          icon: Icons.straighten_outlined,
                          label: '${_formatPrice(item.propertyArea)} ${item.propertyUnit ?? 'sqft'}',
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xffF3F4F6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[700]),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ── LOAD MORE FOOTER ───────────────────────────────────────────────────────

  Widget _buildLoadMoreFooter(TenantSeeAllController controller) {
    return Obx(() {
      if (controller.isLoadingMore.value) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: AppColor.primaryColor,
                  strokeWidth: 2.5,
                ),
                const SizedBox(height: 8),
                Text(
                  'Loading more stays...',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      }

      if (!controller.hasNextPage.value && controller.listings.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text(
              "You've reached the end of the list",
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[500],
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        );
      }

      return const SizedBox.shrink();
    });
  }

  // ── EMPTY STATE ────────────────────────────────────────────────────────────

  Widget _buildEmptyState(TenantSeeAllController controller) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColor.primaryColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.home_work_outlined,
                size: 54,
                color: AppColor.primaryColor,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No Stays Found',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColor.textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'We couldn\'t find any properties matching your current filter or search criteria.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                controller.clearSearch();
                controller.onSectionChanged('All');
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(
                'Show All Properties',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── SHIMMER SKELETON ───────────────────────────────────────────────────────

  Widget _buildShimmerList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: 4,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) => _shimmerCard(),
    );
  }

  Widget _shimmerCard() {
    return Shimmer.fromColors(
      baseColor: const Color(0xffE5E7EB),
      highlightColor: const Color(0xffF9FAFB),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 170,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 90,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Container(
                        width: 50,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 180,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 130,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 60,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── HELPERS ────────────────────────────────────────────────────────────────

  String? _getImageUrl(Items item) {
    if (item.images == null || item.images!.isEmpty) return null;
    final mainImage = item.images!.firstWhere(
      (img) => img.isMain == true,
      orElse: () => item.images!.first,
    );

    final url = mainImage.imageUrl;
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    return '${AppConstant.imageUrl}$url';
  }

  String _formatPrice(dynamic price) {
    if (price == null) return '0';
    final value = double.tryParse(price.toString()) ?? 0;
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }

  String _formatRentUnit(String? unit) {
    if (unit == null || unit.isEmpty) return 'Month';
    return unit
        .replaceFirst('per_', '')
        .split('_')
        .map((e) => e.isNotEmpty ? e[0].toUpperCase() + e.substring(1).toLowerCase() : '')
        .join(' ');
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }
}
