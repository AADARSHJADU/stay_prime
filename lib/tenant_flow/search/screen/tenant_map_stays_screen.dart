import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/tenant_flow/dashboard/controller/tenant_home_controller.dart';
import 'package:stay_prime/tenant_flow/dashboard/screen/tenant_home_screen.dart';
import 'package:stay_prime/tenant_flow/search/controller/tenant_map_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

import '../../dashboard/model/tenant_listing_model.dart';

class TenantMapStaysScreen extends StatelessWidget {
  TenantMapStaysScreen({super.key});

  final TenantMapController controller = Get.put(TenantMapController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.8),
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        leadingWidth: 70,
        leading: Center(
          child: InkWell(
            onTap: Get.back,
            child: SvgPicture.asset(
              ProjectImages.arrowBack,
              width: 22,
              height: 22,
            ),
          ),
        ),
        titleSpacing: 0,
        title: Container(
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
          child: TextField(
            readOnly: true,
            style: GoogleFonts.poppins(
              color: Color(0xff9C9FAF),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: controller.isSaleMode ? "Properties for Sale" : "Stays",
              hintStyle: GoogleFonts.poppins(
                color: Color(0xff9C9FAF),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
            ),
          ),
        ),
        actions: [
          if (controller.isSaleMode)
            Obx(
              () => IconButton(
                tooltip: controller.showMapView.value ? 'List View' : 'Map View',
                icon: Icon(
                  controller.showMapView.value
                      ? Icons.view_list_outlined
                      : Icons.map_outlined,
                  color: AppColor.primaryColor,
                ),
                onPressed: () =>
                    controller.showMapView.value = !controller.showMapView.value,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              onTap: controller.onFilter,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  ProjectImages.filterTenant,
                  width: 20,
                  height: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(
        () => Column(
          children: [
            if (controller.showMapView.value)
              Expanded(
                flex: 5,
                child: Stack(children: [_buildMap(controller)]),
              ),
            Expanded(flex: 5, child: _buildStaysList(controller)),
          ],
        ),
      ),
    );
  }

  Widget _buildMapHeader(BuildContext context, TenantMapController c) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(color: AppColor.whiteColor.withOpacity(0.4)),
      child: Row(
        children: [
          Material(
            color: AppColor.whiteColor,
            shape: const CircleBorder(),
            elevation: 2,
            child: InkWell(
              onTap: Get.back,
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.arrow_back_ios_new, size: 18),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColor.whiteColor,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                children: [
                  SvgPicture.asset(ProjectImages.search, width: 16, height: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: c.searchController,
                      onChanged: c.onSearchChanged,
                      onSubmitted: c.onSearchSubmitted,
                      textInputAction: TextInputAction.search,
                      style: GoogleFonts.poppins(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: c.isSaleMode
                            ? 'Search sale properties or city'
                            : 'Search by property name or city',
                        hintStyle: GoogleFonts.poppins(
                          color: const Color(0xff9CA3AF),
                          fontSize: 12,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        suffixIcon: Obx(() {
                          if (c.searchKeyword.value.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.close,
                              size: 16,
                              color: Color(0xff6B7280),
                            ),
                            onPressed: c.clearSearch,
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: c.onFilter,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              child: SvgPicture.asset(
                ProjectImages.filterTenant,
                width: 20,
                height: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(TenantMapController c) {
    if (c.mapCenter.value == null) {
      return  Center(
        child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,),
      );
    }

    return FlutterMap(
      options: MapOptions(
        initialCenter: c.mapCenter.value!,
        initialZoom: 13,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.stayprime.stay_prime',
        ),
        MarkerLayer(
          markers: [

            ...c.priceMarkers.map(
              (m) => Marker(
                point: m.position,
                width: 80,
                height: 32,
                child: _priceMarker(m.price, m.isSelected),
              ),
            ),
            Marker(
              alignment: Alignment.topRight,
              point: c.mapCenter.value!,
              width: 28,
              height: 28,
              child: const Icon(Icons.location_on, color: Colors.red, size: 28),
            ),

          ],
        ),
      ],
    );
  }

  Widget _priceMarker(String price, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: selected ? AppColor.primaryColor : AppColor.whiteColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: selected ? AppColor.primaryColor : const Color(0xffE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        price,
        style: GoogleFonts.poppins(
          color: selected ? Colors.white : AppColor.primaryColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildStaysList(TenantMapController c) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
            child: Obx(() => Center(
              child: Text(
                c.isSaleMode
                    ? 'Properties for Sale : ${c.stayCount.value}'
                    : 'Available Stays : ${c.stayCount.value}',
                style: GoogleFonts.poppins(
                  color: AppColor.blackColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )),
          ),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (c.availableStays.isEmpty) {
                return Center(
                  child: Text(
                    'No stays found',
                    style: GoogleFonts.poppins(fontSize: 13, color: AppColor.textColor),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: c.availableStays.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (_, index) => _stayApiCard(c, c.availableStays[index]),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _stayApiCard(TenantMapController c, Items item) {
    final imageUrl = c.getImageUrl(item);

    return GestureDetector(
      // onTap: () => c.openPropertyDetail(item),
      onTap: (){
        c.onPropertyTapNew(item.listingId.toString());
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                 AppConstant.imageUrl+ imageUrl,
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 160,
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image_not_supported),
                  ),
                )
                    : Image.asset(
                  ProjectImages.propertyImg,
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
              if (item.isTrending == true)
                Positioned(
                  top: 0, left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    decoration:  BoxDecoration(
                      color: AppColor.primaryColor,
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(4)),
                    ),
                    child: Text('Top Listing',
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600)),
                  ),
                ),
              Positioned(
                top: 10,
                right: 10,
                child: /*Obx(
                      () => */GestureDetector(
                    onTap: () => c.addFavoritesListing(item.listingId.toString()),
                    child: Container(
                      // padding: const EdgeInsets.all(6),
                      // decoration: const BoxDecoration(
                      //   color: Colors.white,
                      //   shape: BoxShape.circle,
                      // ),
                      child: item.favCount == 1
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
                // ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                Text(
                  item.purpose == 'sale'
                      ? '${item.currency ?? 'XAF'} ${ListingUtils.formatPriceNumber(item.salePrice)}'
                      : 'XAF ${formatPrice(item.rentPrice) ?? '0'}/${formatRentUnit(item.rentPriceUnit) ?? 'Month'}',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColor.primaryColor),
                ),
                const Spacer(),
                if (item.purpose == 'sale')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      ListingUtils.formatSaleStatus(item.saleStatus),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primaryColor,
                      ),
                    ),
                  )
                else ...[
                  const Icon(Icons.star, color: Color(0xffFBBF24), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${item.reviewsCount ?? 0} reviews',
                    style: GoogleFonts.poppins(
                        fontSize: 12, fontWeight: FontWeight.w500, color: AppColor.textColor),
                  ),
                ],
              ],
            ),
          ),
          Text(
            item.purpose == 'sale'
                ? (item.title ?? 'Property for sale')
                : '${item.roomDetails ?? ''} in ${item.city ?? ''}',
            style: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.w600, color: AppColor.textColor),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              SvgPicture.asset(ProjectImages.location,
                  width: 12, height: 12, color: AppColor.textColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item.address1 ?? '',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500, fontSize: 11, color: AppColor.textColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // Widget _buildStaysList(TenantMapController c) {
  //   return Container(
  //     decoration: const BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.only(
  //         topLeft: Radius.circular(30),
  //         topRight: Radius.circular(30)
  //       ),
  //       // borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Color(0x1A000000),
  //           blurRadius: 10,
  //           offset: Offset(0, -2),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         // Center(
  //         //   child: Container(
  //         //     margin: const EdgeInsets.only(top: 8),
  //         //     width: 40,
  //         //     height: 4,
  //         //     decoration: BoxDecoration(
  //         //       color: const Color(0xffD1D5DB),
  //         //       borderRadius: BorderRadius.circular(2),
  //         //     ),
  //         //   ),
  //         // ),
  //         Padding(
  //           padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
  //           child: Obx(
  //             () => Center(
  //               child: Text(
  //                 'Available Stays : ${c.stayCount.value}',
  //                 style: GoogleFonts.poppins(
  //                   color: AppColor.blackColor,
  //                   fontSize: 13,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //         Expanded(
  //           child: Obx(
  //             () => ListView.separated(
  //               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
  //               itemCount: c.availableStays.length,
  //               separatorBuilder: (_, __) => const SizedBox(height: 14),
  //               itemBuilder: (_, index) =>
  //                   _stayCard(c, c.availableStays[index]),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  ///
  Widget _stayCard(TenantMapController c, TenantPropertyItem item) {
    return GestureDetector(
      onTap: () => c.openPropertyDetail(item),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
              child: Image.asset(
                item.imageAsset,
                width: double.infinity,
                height: 160,
                fit: BoxFit.cover,
              ),
            ),
            if (item.tag != null)
              Positioned(
                top: 0,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(4)
                    ),
                  ),
                  child: Text(
                    item.tag!,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 10,
              right: 10,
              child: Obx(
                () => GestureDetector(
                  onTap: () => c.toggleFavorite(item),
                  child: Container(
                    // padding: const EdgeInsets.all(6),
                    // decoration: const BoxDecoration(
                    //   color: Colors.white,
                    //   shape: BoxShape.circle,
                    // ),
                    child: item.isFavorite.value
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
                    // Icon(
                    //   item.isFavorite.value
                    //       ? Icons.favorite
                    //       : Icons.favorite_border,
                    //   color: item.isFavorite.value
                    //       ? Colors.red
                    //       : AppColor.textColor,
                    //   size: 18,
                    // ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            children: [
              Text(
                item.price,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.blackColor,
                ),
              ),
              const Spacer(),
              const Icon(Icons.star, color: Color(0xffFBBF24), size: 16),
              const SizedBox(width: 4),
              Text(
                '${item.rating} (${item.reviewCount})',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textColor
                ),
              ),
            ],
          ),
        ),
        Text(
          '${item.bhk} Apartment in ${item.city.split(',').first}',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColor.textColor,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            SvgPicture.asset(ProjectImages.location, width: 12, height: 12,color: AppColor.textColor,),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                item.address,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                  color: AppColor.textColor,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    );
  }
}
