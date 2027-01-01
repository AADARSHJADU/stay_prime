import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stay_prime/tenant_flow/dashboard/controller/tenant_home_controller.dart';
import 'package:stay_prime/utils/app_color.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';
import 'package:stay_prime/utils/listing_utils.dart';

import '../../../utils/app_color.dart';
import '../../filter/screen/tenant_filter_screen.dart';
import '../../review/screen/review_screen.dart';
import '../model/recommendations_listing_model.dart';
import '../model/tenant_listing_model.dart' hide Images;
import '../model/tenant_listing_model.dart' as tenant_model show Images;

/*without shimmer code */
// class TenantHomeScreen extends StatelessWidget {
//   TenantHomeScreen({super.key});
//
//   final TenantHomeController controller =
//       Get.isRegistered<TenantHomeController>()
//       ? Get.find<TenantHomeController>()
//       : Get.put(TenantHomeController(), permanent: true);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColor.whiteColor,
//       body: Column(
//         children: [
//           _buildBlueHeader(context, controller),
//           Expanded(
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildSearchBar(controller),
//                   const SizedBox(height: 20),
//                   _sectionHeader(
//                     'Trending Stays',
//                     () => controller.onSeeAll('Trending Stays'),
//                   ),
//                   const SizedBox(height: 12),
//                   _buildTrendingList(controller),
//                   const SizedBox(height: 10),
//                   _sectionHeader('Browse by Category', null),
//                   const SizedBox(height: 12),
//                   _buildCategories(controller),
//                   const SizedBox(height: 24),
//                   _sectionHeader(
//                     'Featured Properties',
//                     () => controller.onSeeAll('Featured Properties'),
//                   ),
//                   const SizedBox(height: 12),
//                   _buildFeaturedList(controller),
//                   const SizedBox(height: 24),
//                   _sectionHeader('Deals Near You', null),
//                   const SizedBox(height: 12),
//                   _buildNearbyCard(controller),
//                   // _sectionHeader('Deals Near You', null),
//                   // const SizedBox(height: 12),
//                   // _buildDealsSection(controller),
//                   const SizedBox(height: 24),
//                   _sectionHeader(
//                     'Recommended',
//                     () => controller.onSeeAll('Recommended'),
//                   ),
//                   const SizedBox(height: 12),
//                   _buildRecommendedList(controller),
//                   const SizedBox(height: 24),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNearbyCard(TenantHomeController c) {
//     return Obx(() {
//       final item = c.nearbyListing.value;
//       if (item == null) {
//         return const SizedBox(
//           height: 100,
//           child: Center(child: Text('No nearby listing')),
//         );
//       }
//
//       // Image nikalo
//       String? imageUrl;
//       if (item.images != null && item.images!.isNotEmpty) {
//         final main = item.images!.firstWhere(
//               (img) => img.isMain == true,
//           orElse: () => item.images!.first,
//         );
//         imageUrl = main.imageUrl;
//       }
//
//
//
//       return Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         child: GestureDetector(
//           onTap: () {
//             c.onPropertyTapNew(item.listingId.toString());
//           },
//           // onTap: (){
//           //   Get.to(ReviewScreen());
//           // },
//           child: Container(
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: const Color(0xffE5E7EB)),
//             ),
//             clipBehavior: Clip.antiAlias,
//             child: Row(
//               children: [
//                 // Left - Image
//                 SizedBox(
//                   width: 130,
//                   height: 140,
//                   child: Stack(
//                     children: [
//                       imageUrl != null
//                           ? Image.network(
//                          imageUrl,
//                         width: 130,
//                         height: 140,
//                         fit: BoxFit.cover,
//                         errorBuilder: (_, __, ___) => Container(
//                           color: Colors.grey[200],
//                           child: const Icon(Icons.image_not_supported),
//                         ),
//                       )
//                           : Image.asset(
//                         ProjectImages.propertyImg,
//                         width: 130,
//                         height: 140,
//                         fit: BoxFit.cover,
//                       ),
//                       // Distance badge
//                       // if (item.distance != null)
//                       //   Positioned(
//                       //     bottom: 8,
//                       //     left: 8,
//                       //     child: Container(
//                       //       padding: const EdgeInsets.symmetric(
//                       //         horizontal: 6,
//                       //         vertical: 3,
//                       //       ),
//                       //       decoration: BoxDecoration(
//                       //         color: Colors.black.withOpacity(0.6),
//                       //         borderRadius: BorderRadius.circular(4),
//                       //       ),
//                       //       child: Row(
//                       //         children: [
//                       //           const Icon(Icons.near_me,
//                       //               color: Colors.white, size: 10),
//                       //           const SizedBox(width: 3),
//                       //           Text(
//                       //             '${item.distance!.toStringAsFixed(1)} km',
//                       //             style: GoogleFonts.poppins(
//                       //               color: Colors.white,
//                       //               fontSize: 9,
//                       //               fontWeight: FontWeight.w500,
//                       //             ),
//                       //           ),
//                       //         ],
//                       //       ),
//                       //     ),
//                       //   ),
//                     ],
//                   ),
//                 ),
//                 // Right - Details
//                 Expanded(
//                   child: Container(
//                     height: 140,
//                     color: AppColor.primaryColor,
//                     padding: const EdgeInsets.all(12),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Expanded(
//                               child: Text(
//                                 item.title ?? '',
//                                 maxLines: 2,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: GoogleFonts.poppins(
//                                   color: Colors.white,
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ),
//                             if (item.rentPrice != null)
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 6,
//                                   vertical: 3,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                                 child: Text(
//                                   '\$${double.tryParse(item.rentPrice?.toString() ?? '0')?.toInt() ?? 0}',
//                                   style: GoogleFonts.poppins(
//                                     color: AppColor.primaryColor,
//                                     fontSize: 10,
//                                     fontWeight: FontWeight.w700,
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                         const SizedBox(height: 5),
//                         _dealLine('Type:', item.roomDetails ?? '-'),
//                         // _dealLine('Status:', _capitalize(item.furnishingStatus)),
//                         _dealLine('City:', '${item.city ?? ''}, ${item.state ?? ''}'),
//                         _dealLine(
//                           'Validity:',
//                           formatValidity(item.availableFrom),
//                         ),
//                         const Spacer(),
//                         Row(
//                           children: [
//                             const Icon(Icons.star,
//                                 color: Color(0xffFFAD22), size: 14),
//                             const SizedBox(width: 4),
//                             Text(
//                               '${item.reviewsCount ?? 0} ',
//                               style: GoogleFonts.poppins(
//                                 color: Colors.white,
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     });
//   }
//
//   String formatValidity(String? date) {
//     if (date == null || date.isEmpty) return '';
//
//     try {
//       final parsedDate = DateTime.parse(date);
//       return 'Till ${DateFormat('d MMMM').format(parsedDate)}';
//     } catch (e) {
//       return '';
//     }
//   }
//
//   Widget _buildBlueHeader(BuildContext context, TenantHomeController c) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.fromLTRB(
//         16,
//         MediaQuery.of(context).padding.top + 8,
//         16,
//         16,
//       ),
//       color: AppColor.primaryColor,
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Obx((){
//             return   c.selectedLocation.value.isEmpty?
//             SizedBox():SvgPicture.asset(
//               ProjectImages.location,
//               width: 18,
//               height: 18,
//               colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
//             );
//           }),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Obx(
//               () => Row(
//                 children: [
//                   c.selectedLocation.value.isEmpty?
//                   SizedBox():Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Text(
//                             c.selectedLocation.value,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: GoogleFonts.poppins(
//                               color: Colors.white,
//                               fontSize: 11,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           const Icon(
//                             Icons.keyboard_arrow_down,
//                             color: Colors.white,
//                             size: 20,
//                           ),
//                         ],
//                       ),
//                       Text(
//                         c.selectedCityLocation.value,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: GoogleFonts.poppins(
//                           color: Colors.white,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           GestureDetector(
//             onTap: c.onNotifications,
//             child: SvgPicture.asset(
//               ProjectImages.notificationIconTenant,
//               width: 22,
//               height: 22,
//               // colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSearchBar(TenantHomeController c) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
//       child: Row(
//         children: [
//           Expanded(
//             child: Material(
//               color: AppColor.whiteColor,
//               borderRadius: BorderRadius.circular(6),
//               elevation: 2,
//               shadowColor: Colors.black26,
//               child: Container(
//                 height: 48,
//                 padding: const EdgeInsets.symmetric(horizontal: 12),
//                 child: Row(
//                   children: [
//                     InkWell(
//                       onTap: c.openSearch,
//                       child: SvgPicture.asset(
//                         ProjectImages.search,
//                         width: 18,
//                         height: 18,
//                         colorFilter: const ColorFilter.mode(
//                           Color(0xff676767),
//                           BlendMode.srcIn,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: InkWell(
//                         onTap: c.openSearch,
//                         child: Text(
//                           'Search by city, area or property',
//                           style: GoogleFonts.poppins(
//                             color: const Color(0xff676767),
//                             fontSize: 11,
//                             fontWeight: FontWeight.w400,
//                           ),
//                         ),
//                       ),
//                     ),
//                     Container(
//                       height: 28,
//                       width: 1,
//                       color: AppColor.greyColor.withOpacity(0.5),
//                     ),
//                     const SizedBox(width: 8),
//                     InkWell(
//                       onTap: (){
//                         Get.to(() => TenantFilterScreen(), arguments: {'source': 'home'});
//                         // Get.to(() => TenantFilterScreen());
//                       },
//                       // onTap: c.openSearch,
//                       child: SvgPicture.asset(
//                         ProjectImages.filterTenant,
//                         width: 20,
//                         height: 20,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 10),
//           // Material(
//           //   color: AppColor.whiteColor,
//           //   borderRadius: BorderRadius.circular(10),
//           //   child: InkWell(
//           //     onTap: c.onFilter,
//           //     borderRadius: BorderRadius.circular(10),
//           //     child: Container(
//           //       width: 48,
//           //       height: 48,
//           //       decoration: BoxDecoration(
//           //         borderRadius: BorderRadius.circular(10),
//           //         border: Border.all(color: const Color(0xffE5E7EB)),
//           //       ),
//           //       child: Center(
//           //         child: SvgPicture.asset(ProjectImages.filterTenant, width: 20, height: 20),
//           //       ),
//           //     ),
//           //   ),
//           // ),
//         ],
//       ),
//     );
//   }
//
//   Widget _sectionHeader(String title, VoidCallback? onSeeAll) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         children: [
//           Expanded(
//             child: Text(
//               title,
//               style: GoogleFonts.poppins(
//                 color: AppColor.blackColor,
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           if (onSeeAll != null)
//             GestureDetector(
//               onTap: onSeeAll,
//               child: Text(
//                 'See all',
//                 style: GoogleFonts.poppins(
//                   color: AppColor.primaryColor,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   // Widget _buildTrendingList(TenantHomeController c) {
//   //   return Obx(
//   //     () => SizedBox(
//   //       height: 200,
//   //       child: ListView.separated(
//   //         scrollDirection: Axis.horizontal,
//   //         padding: const EdgeInsets.symmetric(horizontal: 16),
//   //         itemCount: c.trendingStays.length,
//   //         separatorBuilder: (_, __) => const SizedBox(width: 20),
//   //         itemBuilder: (_, index) => _trendingCard(c, c.trendingStays[index]),
//   //       ),
//   //     ),
//   //   );
//   // }
//   Widget _buildTrendingList(TenantHomeController c) {
//     return Obx(() {
//       if (c.isLoading.value) {
//         return  SizedBox(
//           height: 200,
//           child: Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,)),
//         );
//       }
//       if (c.trendingStaysNew.isEmpty) {
//         return const SizedBox(
//           height: 200,
//           child: Center(child: Text('No trending stays')),
//         );
//       }
//       return SizedBox(
//         height: 200,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           itemCount: c.trendingStaysNew.length,
//           separatorBuilder: (_, __) => const SizedBox(width: 20),
//           itemBuilder: (_, index) =>
//               _trendingApiCard(c, c.trendingStaysNew[index]),
//         ),
//       );
//     });
//   }
//
//   String? getImageUrl(Items item) {
//     if (item.images == null || item.images!.isEmpty) return null;
//
//     final mainImage = item.images!.firstWhere(
//           (img) => img.isMain == true,
//       orElse: () => item.images!.first, // fallback to first image
//     );
//     return mainImage.imageUrl;
//   }
//
//   Widget _trendingApiCard(TenantHomeController c, Items item) {
//     final imageUrl = getImageUrl(item);
//
//     final imageUrlNew = imageUrl!.contains('http')
//         ? imageUrl
//         : '${AppConstant.imageUrl}$imageUrl';
//
//     return GestureDetector(
//       onTap: () {
//         c.onPropertyTapNew(item.listingId.toString());
//       },
//       child: SizedBox(
//         width: 130,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Stack(
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   child: imageUrl != null
//                       ? Image.network(
//                     imageUrlNew,
//                    // AppConstant.imageUrl + imageUrl,
//                     width: 150,
//                     height: 110,
//                     fit: BoxFit.cover,
//                     errorBuilder: (_, __, ___) => Container(
//                       width: 150,
//                       height: 110,
//                       color: Colors.grey[200],
//                       child: const Icon(Icons.image_not_supported),
//                     ),
//                   )
//                       : Image.asset(
//                     ProjectImages.propertyImg,
//                     width: 150,
//                     height: 110,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//                 Positioned(
//                   top: 8,
//                   right: 8,
//                   child:
//                   InkWell(
//                     onTap: (){
//                       c.addFavoritesListing(item.listingId.toString(),'trending');
//                     },
//                     child:
//                     item.favCount == 1
//                         ? SvgPicture.asset(
//                       ProjectImages.likeTrendingStay,
//                       width: 18,
//                       height: 18,
//                     )
//                         : SvgPicture.asset(
//                       ProjectImages.disLike,
//                       width: 18,
//                       height: 18,
//                     ),
//                     /*SvgPicture.asset(
//                       ProjectImages.disLike,
//                       width: 18,
//                       height: 18,
//                     ),*/
//                   ),
//                   /*Obx(
//                         () => InkWell(
//                       // onTap: () => c.toggleFavorite(item),
//                       child: *//*item.isFavorite.value
//                           ? SvgPicture.asset(
//                         ProjectImages.likeTrendingStay,
//                         width: 18,
//                         height: 18,
//                       )
//                           :*//*
//                       // Container(
//                       //   padding: const EdgeInsets.all(6),
//                       //   decoration: BoxDecoration(
//                       //     color: Colors.white.withOpacity(0.9),
//                       //     shape: BoxShape.circle,
//                       //   ),
//                       //   child: Icon(
//                       //     item.isFavorite.value ? Icons.favorite : Icons.favorite_border,
//                       //     color: item.isFavorite.value ? Colors.red : AppColor.textColor,
//                       //     size: 18,
//                       //   ),
//                       // ),
//                     ),
//                   ),*/
//                 ),
//                 if (item.isTrending == true)
//                   Positioned(
//                     top: 0,
//                     left: 0,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                       decoration:  BoxDecoration(
//                         color: AppColor.primaryColor,
//                         borderRadius: BorderRadius.only(
//                           topLeft: Radius.circular(10),
//                         ),
//                       ),
//                       child: Text(
//                         'Top Listing',
//                         style: GoogleFonts.poppins(
//                           color: Colors.white,
//                           fontSize: 9,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               '\$${formatPrice(item.rentPrice) ?? '0'}/${formatRentUnit(item.rentPriceUnit)}',
//               // '₹${item.rentPrice ?? '0'}/${item.rentPriceUnit ?? 'Month'}',
//               style: GoogleFonts.poppins(
//                 color: AppColor.blackColor,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             Text(
//               '${item.city ?? ''}, ${item.state ?? ''}',
//               style: GoogleFonts.poppins(
//                 color: AppColor.blackColor,
//                 fontSize: 11,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             // const SizedBox(height: 4),
//             Row(
//               children: [
//                 SvgPicture.asset(ProjectImages.location, width: 12, height: 12,
//                     color: AppColor.textColor),
//                 const SizedBox(width: 4),
//                 Expanded(
//                   child: Text(
//                     item.address1 ?? '',
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: GoogleFonts.poppins(
//                       color: AppColor.textColor,
//                       fontSize: 10,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 4),
//             Row(
//               children: [
//                 const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
//                 const SizedBox(width: 4),
//                 Text(
//                   '${item.reviewsCount ?? 0}',
//                   style: GoogleFonts.poppins(
//                     color: AppColor.textColor,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 Text(
//                   '  •  ${_capitalize(item.furnishingStatus)}',
//                   style: GoogleFonts.poppins(
//                     color: AppColor.textColor,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   String _capitalize(String? text) {
//     if (text == null || text.isEmpty) return '';
//     return text[0].toUpperCase() + text.substring(1).toLowerCase();
//   }
//
//   Widget _featuredApiCard(TenantHomeController c, Items item) {
//     final imageUrl = getImageUrl(item);
//
//     final imageUrlNew = imageUrl!.contains('http')
//         ? imageUrl
//         : '${AppConstant.imageUrl}$imageUrl';
//     return GestureDetector(
//       // onTap: () {
//       //   // c.onPropertyTapFromApi(item);
//       // },
//       onTap: () {
//         c.onPropertyTapNew(item.listingId.toString());
//       },
//       child: SizedBox(
//         width: 190,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Stack(
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(4),
//                   child: imageUrlNew != null
//                       ? Image.network(
//                     imageUrlNew,
//                     // AppConstant.imageUrl + imageUrl,
//                     width: 190,
//                     height: 120,
//                     fit: BoxFit.cover,
//                     errorBuilder: (_, __, ___) => Container(
//                       width: 190,
//                       height: 120,
//                       color: Colors.grey[200],
//                       child: const Icon(Icons.image_not_supported),
//                     ),
//                   )
//                       : Image.asset(
//                     ProjectImages.listingDetail,
//                     width: 190,
//                     height: 120,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//                 // Bottom badges: BHK | Baths | Furnished
//                 Positioned(
//                   left: 10,
//                   right: 10,
//                   bottom: 10,
//                   child: Row(
//                     children: [
//                       SvgPicture.asset(ProjectImages.room,
//                           height: 10, width: 10, color: Colors.white),
//                       Text(
//                         ' ${item.roomDetails ?? '-'} |',
//                         style: GoogleFonts.poppins(
//                             color: Colors.white, fontSize: 8,
//                             fontWeight: FontWeight.w600),
//                       ),
//                       const SizedBox(width: 4),
//                       SvgPicture.asset(ProjectImages.bath,
//                           height: 10, width: 10, color: Colors.white),
//                       Text(
//                         ' ${item.bathrooms ?? 0} Bath |',
//                         style: GoogleFonts.poppins(
//                             color: Colors.white, fontSize: 8,
//                             fontWeight: FontWeight.w600),
//                       ),
//                       const SizedBox(width: 4),
//                       SvgPicture.asset(ProjectImages.furnished,
//                           height: 10, width: 10, color: Colors.white),
//                       Flexible(
//                         child: Text(
//                           ' ${item.furnishingStatus ?? ''}',
//                           overflow: TextOverflow.ellipsis,
//                           maxLines: 1,
//                           style: GoogleFonts.poppins(
//                               color: Colors.white, fontSize: 8,
//                               fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Top Listing tag
//                 Positioned(
//                   top: 0,
//                   left: 0,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration:  BoxDecoration(
//                       color: AppColor.primaryColor,
//                       borderRadius: BorderRadius.only(topLeft: Radius.circular(4)),
//                     ),
//                     child: Text(
//                       'Top Listing',
//                       style: GoogleFonts.poppins(
//                         color: Colors.white,
//                         fontSize: 9,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   top: 8,
//                   right: 8,
//                   child:
//                 InkWell(
//                   onTap: (){
//                     c.addFavoritesListing(item.listingId.toString(),'feature');
//                   },
//                   child:   item.favCount == 1
//                       ? SvgPicture.asset(
//                     ProjectImages.likeTrendingStay,
//                     width: 18,
//                     height: 18,
//                   )
//                       : SvgPicture.asset(
//                     ProjectImages.disLike,
//                     width: 18,
//                     height: 18,
//                   ),
//                 )
//                   /*Obx(
//                         () => InkWell(
//                       // onTap: () => c.toggleFavorite(item),
//                       child: *//*item.isFavorite.value
//                           ? SvgPicture.asset(
//                         ProjectImages.likeTrendingStay,
//                         width: 18,
//                         height: 18,
//                       )
//                           :*//*
//                       // Container(
//                       //   padding: const EdgeInsets.all(6),
//                       //   decoration: BoxDecoration(
//                       //     color: Colors.white.withOpacity(0.9),
//                       //     shape: BoxShape.circle,
//                       //   ),
//                       //   child: Icon(
//                       //     item.isFavorite.value ? Icons.favorite : Icons.favorite_border,
//                       //     color: item.isFavorite.value ? Colors.red : AppColor.textColor,
//                       //     size: 18,
//                       //   ),
//                       // ),
//                     ),
//                   ),*/
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               '\$${formatPrice(item.rentPrice) ?? '0'}/${formatRentUnit(item.rentPriceUnit)}',
//               // '₹${item.rentPrice ?? '0'}/${item.rentPriceUnit ?? 'Month'}',
//               style: GoogleFonts.poppins(
//                 color: AppColor.blackColor,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             Text(
//               '${item.roomDetails ?? ''} Apartment in ${item.city ?? ''}',
//               overflow: TextOverflow.ellipsis,
//               style: GoogleFonts.poppins(
//                 fontSize: 10,
//                 fontWeight: FontWeight.w500,
//                 color: AppColor.textColor,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Row(
//               children: [
//                 SvgPicture.asset(ProjectImages.location,
//                     width: 12, height: 12, color: AppColor.textColor),
//                 const SizedBox(width: 4),
//                 Expanded(
//                   child: Text(
//                     item.address1 ?? '',
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: GoogleFonts.poppins(
//                         fontSize: 10, color: AppColor.textColor),
//                   ),
//                 ),
//                 const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
//                 const SizedBox(width: 2),
//                 Text(
//                   '${item.reviewsCount ?? 0}',
//                   style: GoogleFonts.poppins(
//                       fontSize: 10, fontWeight: FontWeight.w600),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//
//
//
//
//   Widget _buildCategories(TenantHomeController c) {
//     return Obx(
//       () => SizedBox(
//         height: 90,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           itemCount: TenantHomeController.propertyTypesNew.length,
//           // itemCount: c.categories.length,
//           separatorBuilder: (_, __) => const SizedBox(width: 10),
//           itemBuilder: (_, index) {
//             final cat = TenantHomeController.propertyTypesNew[index];
//             // final cat = c.categories[index];
//             return GestureDetector(
//               // onTap: () => c.onCategoryTapNew(int.parse(cat.id.toString())),
//               child: Container(
//                 width: 100,
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   // color: cat.backgroundColor,
//                   color: Colors.white,
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColor.blackColor.withOpacity(0.1),
//                       blurRadius: 4,
//                       offset: Offset(5, 3),
//                     ),
//                     // BoxShadow(
//                     //   color: Colors.black.withOpacity(0.06),
//                     //   blurRadius: 8,
//                     //   offset: const Offset(0, 2),
//                     // ),
//                   ],
//                   // boxShadow: [
//                   //   BoxShadow(
//                   //     color: Colors.black38,
//                   //     blurRadius: 5,
//                   //     offset: Offset(5, 3)
//                   //   )
//                   // ],
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SvgPicture.network(cat.icon.toString(), width: 15, height: 15,
//                       errorBuilder: (_, __, ___) {
//                         return Container(
//                           color: Colors.grey.shade200,
//                           child: const Center(
//                             child: Icon(
//                               Icons.image_not_supported_outlined,
//                               size: 15,
//                               color: Colors.grey,
//                             ),
//                           ),
//                         );
//                       },
//                       /*color: cat.iconColor*/),
//                     SizedBox(height: 5,),
//                     // const Spacer(),
//                     Text(
//                       cat.name.toString(),
//                       style: GoogleFonts.poppins(
//                         color: AppColor.blackColor,
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     // Text(
//                     //   cat.subtitle,
//                     //   maxLines: 2,
//                     //   overflow: TextOverflow.ellipsis,
//                     //   style: GoogleFonts.poppins(
//                     //     color: AppColor.blackColor,
//                     //     fontSize: 10,
//                     //     fontWeight: FontWeight.w400,
//                     //     height: 1.2,
//                     //   ),
//                     // ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   // Widget _buildFeaturedList(TenantHomeController c) {
//   //   return Obx(
//   //     () => SizedBox(
//   //       height: 200,
//   //       child: ListView.separated(
//   //         scrollDirection: Axis.horizontal,
//   //         padding: const EdgeInsets.symmetric(horizontal: 16),
//   //         itemCount: c.featuredProperties.length,
//   //         separatorBuilder: (_, __) => const SizedBox(width: 12),
//   //         itemBuilder: (_, index) =>
//   //             _featuredCard(c, c.featuredProperties[index]),
//   //       ),
//   //     ),
//   //   );
//   // }
//   Widget _buildFeaturedList(TenantHomeController c) {
//     return Obx(() {
//       if (c.isLoading.value) {
//         return  SizedBox(
//           height: 200,
//           child: Center(child: CircularProgressIndicator(color: AppColor.primaryColor,strokeWidth: 3,)),
//         );
//       }
//       if (c.featuredPropertiesNew.isEmpty) {
//         return const SizedBox(
//           height: 200,
//           child: Center(child: Text('No featured properties')),
//         );
//       }
//       return SizedBox(
//         height: 200,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           itemCount: c.featuredPropertiesNew.length,
//           separatorBuilder: (_, __) => const SizedBox(width: 12),
//           itemBuilder: (_, index) =>
//               _featuredApiCard(c, c.featuredPropertiesNew[index]),
//         ),
//       );
//     });
//   }
//
//   // Widget _featuredCard(TenantHomeController c, TenantPropertyItem item) {
//   //   return GestureDetector(
//   //     onTap: () => c.onPropertyTap(item),
//   //     child: SizedBox(
//   //       width: 190,
//   //       child: Column(
//   //         crossAxisAlignment: CrossAxisAlignment.start,
//   //         children: [
//   //           Stack(
//   //             children: [
//   //               ClipRRect(
//   //                 borderRadius: BorderRadius.circular(4),
//   //                 child: Image.asset(
//   //                   item.imageAsset,
//   //                   width: 190,
//   //                   height: 120,
//   //                   fit: BoxFit.cover,
//   //                 ),
//   //               ),
//   //               Positioned(
//   //                 left: 20,
//   //                 right: 15,
//   //                 bottom: 10,
//   //                 child: Row(
//   //                   children: [
//   //                     Row(
//   //                       children: [
//   //                         SvgPicture.asset(ProjectImages.room,height: 10,width: 10,color: AppColor.whiteColor,),
//   //                         Text(
//   //                           ' ${item.bhk} |',
//   //                           style: GoogleFonts.poppins(
//   //                             color: Colors.white,
//   //                             fontSize: 8,
//   //                             fontWeight: FontWeight.w600,
//   //                           ),
//   //                         ),
//   //                       ],
//   //                     ),
//   //                     SizedBox(width: 4,),
//   //                     Row(
//   //                       children: [
//   //                         SvgPicture.asset(ProjectImages.bath,height: 10,width: 10,color: AppColor.whiteColor,),
//   //                         Text(
//   //                           ' ${item.baths} |',
//   //                           style: GoogleFonts.poppins(
//   //                             color: Colors.white,
//   //                             fontSize: 8,
//   //                             fontWeight: FontWeight.w600,
//   //                           ),
//   //                         ),
//   //                       ],
//   //                     ),
//   //                     SizedBox(width: 4,),
//   //                     Row(
//   //                       children: [
//   //                         SvgPicture.asset(ProjectImages.furnished,height: 10,width: 10,color: AppColor.whiteColor,),
//   //                         Text(
//   //                           " ${item.furnished}",
//   //                           style: GoogleFonts.poppins(
//   //                             color: Colors.white,
//   //                             fontSize: 8,
//   //                             fontWeight: FontWeight.w600,
//   //                           ),
//   //                         ),
//   //                       ],
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //               // if (item.tag != null)
//   //                 Positioned(
//   //                   top: 0,
//   //                   left: 0,
//   //                   child: Container(
//   //                     padding: const EdgeInsets.symmetric(
//   //                       horizontal: 8,
//   //                       vertical: 4,
//   //                     ),
//   //                     decoration: BoxDecoration(
//   //                       color: AppColor.primaryColor,
//   //                       borderRadius: BorderRadius.only(
//   //                         topLeft: Radius.circular(4),
//   //                       ),
//   //                     ),
//   //                     child: Text(
//   //                       "Top Listing",
//   //                       style: GoogleFonts.poppins(
//   //                         color: AppColor.whiteColor,
//   //                         fontSize: 9,
//   //                         fontWeight: FontWeight.w600,
//   //                       ),
//   //                     ),
//   //                   ),
//   //                 ),
//   //               Positioned(
//   //                 top: 8,
//   //                 right: 8,
//   //                 child: Obx(
//   //                       () => InkWell(
//   //                     onTap: () => c.toggleFavorite(item),
//   //                     child: item.isFavorite.value
//   //                         ? SvgPicture.asset(
//   //                       ProjectImages.likeTrendingStay,
//   //                       width: 18,
//   //                       height: 18,
//   //                     )
//   //                         : SvgPicture.asset(
//   //                       ProjectImages.disLike,
//   //                       width: 18,
//   //                       height: 18,
//   //                     ),
//   //                     // Container(
//   //                     //   padding: const EdgeInsets.all(6),
//   //                     //   decoration: BoxDecoration(
//   //                     //     color: Colors.white.withOpacity(0.9),
//   //                     //     shape: BoxShape.circle,
//   //                     //   ),
//   //                     //   child: Icon(
//   //                     //     item.isFavorite.value ? Icons.favorite : Icons.favorite_border,
//   //                     //     color: item.isFavorite.value ? Colors.red : AppColor.textColor,
//   //                     //     size: 18,
//   //                     //   ),
//   //                     // ),
//   //                   ),
//   //                 ),
//   //               ),
//   //             ],
//   //           ),
//   //           const SizedBox(height: 8),
//   //           RichText(
//   //             text: TextSpan(
//   //               style: GoogleFonts.poppins(
//   //                 fontSize: 13,
//   //                 color: AppColor.textColor,
//   //               ),
//   //               children: [
//   //                 TextSpan(
//   //                   text: item.price,
//   //                   style: GoogleFonts.poppins(fontWeight: FontWeight.w500,color: AppColor.blackColor),
//   //                 ),
//   //                 // TextSpan(
//   //                 //   text:
//   //                 //       '  ${item.bhk} Apartment in ${item.city.split(',').first}',
//   //                 //   style: const TextStyle(
//   //                 //     fontWeight: FontWeight.w500,
//   //                 //     color: Color(0xff6B7280),
//   //                 //   ),
//   //                 // ),
//   //               ],
//   //             ),
//   //           ),
//   //           Text(
//   //             '${item.bhk} Apartment in ${item.city.split(',').first}',
//   //             overflow: TextOverflow.ellipsis,
//   //             style: GoogleFonts.poppins(
//   //               fontWeight: FontWeight.w500,
//   //               fontSize: 10,
//   //               color:AppColor.textColor,
//   //             ),
//   //           ),
//   //           const SizedBox(height: 4),
//   //           Row(
//   //             children: [
//   //               SvgPicture.asset(ProjectImages.location, width: 12, height: 12, color:AppColor.textColor,),
//   //               const SizedBox(width: 4),
//   //               Expanded(
//   //                 child: Text(
//   //                   item.address,
//   //                   maxLines: 1,
//   //                   overflow: TextOverflow.ellipsis,
//   //                   style: GoogleFonts.poppins(
//   //                     fontSize: 10,
//   //                     color:AppColor.textColor,
//   //                   ),
//   //                 ),
//   //               ),
//   //               const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
//   //               const SizedBox(width: 2),
//   //               Text(
//   //                 '${item.rating} (${item.reviewCount})',
//   //                 style: GoogleFonts.poppins(
//   //                   fontSize: 10,
//   //                   fontWeight: FontWeight.w600,
//   //                 ),
//   //               ),
//   //             ],
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//
//   Widget _buildDealsSection(TenantHomeController c) {
//     return Obx(
//       () => Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         child: Column(
//           children: c.dealsNearYou.map((deal) => _dealCard(deal)).toList(),
//         ),
//       ),
//     );
//   }
//
//   Widget _dealCard(TenantDealItem deal) {
//     return Container(
//       height: 140,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(7),
//         border: Border.all(color: const Color(0xffE5E7EB)),
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: Row(
//         children: [
//           Expanded(
//             flex: 4,
//             child: Image.asset(deal.imageAsset, fit: BoxFit.cover, height: 140),
//           ),
//           Expanded(
//             flex: 5,
//             child: Container(
//               color: AppColor.primaryColor,
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           deal.title,
//                           style: GoogleFonts.poppins(
//                             color:AppColor.whiteColor,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 6,
//                           vertical: 3,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: Text(
//                           deal.discount,
//                           style: GoogleFonts.poppins(
//                             color: AppColor.primaryColor,
//                             fontSize: 10,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   _dealLine('Apply on:', deal.applyOn),
//                   _dealLine('Condition:', deal.condition),
//                   _dealLine('Validity:', deal.validity),
//                   const Spacer(),
//                   Row(
//                     children: [
//                       const Icon(Icons.star, color: Color(0xffFFAD22), size: 14),
//                       const SizedBox(width: 4),
//                       Text(
//                         '${deal.rating} (${deal.reviewCount})',
//                         style: GoogleFonts.poppins(
//                           color: AppColor.whiteColor,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _dealLine(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 2),
//       child: RichText(
//         text: TextSpan(
//           style: GoogleFonts.poppins(
//             color: Colors.white.withOpacity(0.85),
//             fontSize: 9,
//           ),
//           children: [
//             TextSpan(
//               text: '$label ',
//               style:  GoogleFonts.poppins(
//                 color: AppColor.whiteColor,
//                 fontSize: 11,
//                 fontWeight: FontWeight.w600
//               ),
//             ),
//             TextSpan(
//               text: value,
//               style:  GoogleFonts.poppins(
//                   color: AppColor.whiteColor,
//                   fontSize: 11,
//                   fontWeight: FontWeight.w300
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
// /*  Widget _buildRecommendedList(TenantHomeController c) {
//     return Obx(
//       () => SizedBox(
//         height: 260,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           itemCount: c.recommendedListings.length,
//           // itemCount: c.recommended.length,
//           separatorBuilder: (_, __) => const SizedBox(width: 12),
//           itemBuilder: (_, index) {
//             final item = c.recommendedListings[index];
//             if (item == null) {
//               return const SizedBox(
//                 height: 100,
//                 child: Center(child: Text('No nearby listing')),
//               );
//             }
//             return
//               _recommendedCard(c, c.recommendedListings[index]);},
//         ),
//       ),
//     );
//   }*/
//
//   Widget _buildRecommendedList(TenantHomeController c) {
//     return Obx(() {
//       if (c.recommendedListings.isEmpty) {
//         return const SizedBox(
//           height: 100,
//           child: Center(
//             child: Text('No recommended listings'),
//           ),
//         );
//       }
//
//       return SizedBox(
//         height: 260,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           itemCount: c.recommendedListings.length,
//           separatorBuilder: (_, __) => const SizedBox(width: 12),
//           itemBuilder: (_, index) {
//
//             final item = c.recommendedListings[index];
//             return _recommendedCard(c, item);
//           },
//         ),
//       );
//     });
//   }
//
//   Widget _recommendedCard(TenantHomeController c, RecommendationListingDataModel item) {
//     // Main image nikalo
//     // final mainImage = item.images?.firstWhere(
//     //       (img) => img.isMain == true,
//     //   orElse: () => item.images?.isNotEmpty == true ? item.images!.first : Images(),
//     // );
//     // Image nikalo
//     String? imageUrl;
//     if (item.images != null && item.images!.isNotEmpty) {
//       final main = item.images!.firstWhere(
//             (img) => img.isMain == true,
//         orElse: () => item.images!.first,
//       );
//       imageUrl = main.imageUrl;
//     }
//
//     // Tag decide karo
//     String? tag;
//     if (item.isFeatured == true) tag = 'Featured';
//     else if (item.isTrending == true) tag = 'Trending';
//
//     return InkWell(
//       onTap: () {
//         c.onPropertyTapNew(item.listingId.toString());
//       },
//       child: SizedBox(
//         width: 150,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ── Image + Tag + Favourite ──
//             Stack(
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   child: (imageUrl != null &&
//                       imageUrl.isNotEmpty)
//                       ? Image.network(
//                     imageUrl,
//                     width: 150,
//                     height: 110,
//                     fit: BoxFit.cover,
//                     errorBuilder: (_, __, ___) => _placeholderImage(),
//                     loadingBuilder: (_, child, progress) {
//                       if (progress == null) return child;
//                       return Container(
//                         width: 150,
//                         height: 110,
//                         color: Colors.grey[200],
//                         child: const Center(
//                           child: CircularProgressIndicator(strokeWidth: 2),
//                         ),
//                       );
//                     },
//                   )
//                       : _placeholderImage(),
//                 ),
//                 // Favourite button
//                 Positioned(
//                   top: 8,
//                   right: 8,
//                   child: InkWell(
//                     onTap: (){
//                       c.addFavoritesListing(item.listingId.toString(),'recommended');
//                     },
//                     child:   item.favCount == 1
//                         ? SvgPicture.asset(
//                       ProjectImages.likeTrendingStay,
//                       width: 18,
//                       height: 18,
//                     )
//                         : SvgPicture.asset(
//                       ProjectImages.disLike,
//                       width: 18,
//                       height: 18,
//                     ),
//                   )
//                 ),
//               ],
//             ),
//
//             const SizedBox(height: 8),
//
//             // ── Price ──
//             Text(
//               '₹${formatPrice(item.rentPrice)?? '0'} / ${formatRentUnit(item.rentPriceUnit) ?? 'month'}',
//               style: GoogleFonts.poppins(
//                 color: AppColor.blackColor,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//
//             // ── City ──
//             Text(
//               item.city ?? '',
//               style: GoogleFonts.poppins(
//                 color: AppColor.blackColor,
//                 fontSize: 11,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//
//             const SizedBox(height: 4),
//
//             // ── Address ──
//             Row(
//               children: [
//                 SvgPicture.asset(
//                   ProjectImages.location,
//                   width: 12,
//                   height: 12,
//                   color: AppColor.textColor,
//                 ),
//                 const SizedBox(width: 4),
//                 Expanded(
//                   child: Text(
//                     item.address1 ?? '',
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: GoogleFonts.poppins(
//                       color: AppColor.textColor,
//                       fontSize: 10,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//
//             const SizedBox(height: 4),
//
//             // ── Rating + Furnishing ──
//             Row(
//               children: [
//                 const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
//                 const SizedBox(width: 4),
//                 Text(
//                   '${formatRating(item.averageRating) ?? '0.0'} (${item.reviewsCount ?? 0})',
//                   style: GoogleFonts.poppins(
//                     color: AppColor.textColor,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 Text(
//                   '  •  ${_capitalize(item.furnishingStatus) ?? ''}',
//                   style: GoogleFonts.poppins(
//                     color: AppColor.textColor,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _placeholderImage() {
//     return Container(
//       width: 150,
//       height: 110,
//       color: Colors.grey[300],
//       child: const Icon(Icons.home, color: Colors.grey, size: 40),
//     );
//   }
//
//   Widget _trendingCard(TenantHomeController c, TenantPropertyItem item) {
//     return GestureDetector(
//       // onTap: () => c.onPropertyTap(item),
//       child: SizedBox(
//         width: 130,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Stack(
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   // borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                   child: Image.asset(
//                     item.imageAsset,
//                     width: 150,
//                     height: 110,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//                 if (item.tag != null)
//                   Positioned(
//                     top: 0,
//                     left: 0,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: AppColor.primaryColor,
//                         borderRadius: BorderRadius.only(
//                           topLeft: Radius.circular(10),
//                         ),
//                       ),
//                       child: Text(
//                         item.tag!,
//                         style: GoogleFonts.poppins(
//                           color: AppColor.whiteColor,
//                           fontSize: 9,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 Positioned(
//                   top: 8,
//                   right: 8,
//                   child: Obx(
//                         () => InkWell(
//                       onTap: () => c.toggleFavorite(item),
//                       child: item.isFavorite.value
//                           ? SvgPicture.asset(
//                         ProjectImages.likeTrendingStay,
//                         width: 18,
//                         height: 18,
//                       )
//                           : SvgPicture.asset(
//                         ProjectImages.disLike,
//                         width: 18,
//                         height: 18,
//                       ),
//                       // Container(
//                       //   padding: const EdgeInsets.all(6),
//                       //   decoration: BoxDecoration(
//                       //     color: Colors.white.withOpacity(0.9),
//                       //     shape: BoxShape.circle,
//                       //   ),
//                       //   child: Icon(
//                       //     item.isFavorite.value ? Icons.favorite : Icons.favorite_border,
//                       //     color: item.isFavorite.value ? Colors.red : AppColor.textColor,
//                       //     size: 18,
//                       //   ),
//                       // ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               item.price,
//               style: GoogleFonts.poppins(
//                 color: AppColor.blackColor,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             Text(
//               item.city,
//               style: GoogleFonts.poppins(
//                 color: AppColor.blackColor,
//                 fontSize: 11,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Row(
//               children: [
//                 SvgPicture.asset(ProjectImages.location, width: 12, height: 12,color: AppColor.textColor,),
//                 const SizedBox(width: 4),
//                 Expanded(
//                   child: Text(
//                     item.address,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: GoogleFonts.poppins(
//                       color: AppColor.textColor,
//                       fontSize: 10,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 4),
//             Row(
//               children: [
//                 const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
//                 const SizedBox(width: 4),
//                 Text(
//                   '${item.rating} (${item.reviewCount})',
//                   style: GoogleFonts.poppins(
//                     color: AppColor.textColor,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 Text(
//                   '  •  ${item.furnished}',
//                   style: GoogleFonts.poppins(
//                     color:AppColor.textColor,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
// }
/**/

import 'package:shimmer/shimmer.dart';

class TenantHomeScreen extends StatelessWidget {
  TenantHomeScreen({super.key});

  final TenantHomeController controller =
      Get.isRegistered<TenantHomeController>()
      ? Get.find<TenantHomeController>()
      : Get.put(TenantHomeController(), permanent: true);

  // ── BUILD ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: Column(
        children: [
          _buildBlueHeader(context, controller),
          Obx(
            () => controller.isBuyMode
                ? _buildBuySearchBar(controller)
                : _buildSearchBar(controller),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(() {
              if (controller.isBuyMode) {
                return _buildBuyBody(context, controller);
              }
              if (controller.isLoading.value) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: AppColor.primaryColor,
                        strokeWidth: 3,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Loading properties...',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColor.primaryColor,
                onRefresh: () async {
                  await controller.fetchListings();
                  await controller.tenantPropertyType();
                  await controller.getRecommendationListing();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      _sectionHeader(
                        'Trending Stays',
                        () => controller.onSeeAll('Trending Stays'),
                      ),
                      const SizedBox(height: 12),
                      _buildTrendingList(controller),
                      const SizedBox(height: 10),
                      _sectionHeader('Browse by Category', null),
                      const SizedBox(height: 12),
                      _buildCategories(controller),
                      const SizedBox(height: 24),
                      _sectionHeader(
                        'Featured Properties',
                        () => controller.onSeeAll('Featured Properties'),
                      ),
                      const SizedBox(height: 12),
                      _buildFeaturedList(controller),
                      const SizedBox(height: 24),
                      _sectionHeader('Deals Near You', null),
                      const SizedBox(height: 12),
                      _buildNearbyCard(controller),
                      const SizedBox(height: 24),
                      _sectionHeader(
                        'Recommended',
                        () => controller.onSeeAll('Recommended'),
                      ),
                      const SizedBox(height: 12),
                      _buildRecommendedList(controller),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── HEADER ───────────────────────────────────────────────────────────────────

  Widget _buildBlueHeader(BuildContext context, TenantHomeController c) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 8,
        16,
        14,
      ),
      color: AppColor.primaryColor,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                return c.selectedLocation.value.isEmpty
                    ? const SizedBox()
                    : SvgPicture.asset(
                        ProjectImages.location,
                        width: 18,
                        height: 18,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      );
              }),
              const SizedBox(width: 8),
              Expanded(
                child: Obx(
                  () => Row(
                    children: [
                      c.selectedLocation.value.isEmpty
                          ? const SizedBox()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      c.selectedLocation.value,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ],
                                ),
                                Text(
                                  c.selectedCityLocation.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: c.onNotifications,
                child: SvgPicture.asset(
                  ProjectImages.notificationIconTenant,
                  width: 22,
                  height: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Primary RENT / BUY Mode Switcher
          Obx(
            () => Container(
              height: 38,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _modeTab(c, 'rent', 'RENT'),
                  _modeTab(c, 'buy', 'BUY'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeTab(TenantHomeController c, String mode, String label) {
    final selected = c.activeMode.value == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => c.switchMode(mode),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: selected ? AppColor.primaryColor : Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBuyBody(BuildContext context, TenantHomeController c) {
    if (c.isBuyLoading.value) {
      return Center(
        child: CircularProgressIndicator(
          color: AppColor.primaryColor,
          strokeWidth: 3,
        ),
      );
    }

    return RefreshIndicator(
      color: AppColor.primaryColor,
      onRefresh: c.fetchBuyHomeData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _sectionHeader('Browse by Property Type', null),
            const SizedBox(height: 12),
            _buildBuyPropertyTypes(c),
            const SizedBox(height: 24),
            _sectionHeader(
              'Featured for Sale',
              () => c.onSeeAll('Featured for Sale'),
            ),
            const SizedBox(height: 12),
            _buildSaleHorizontalList(c, c.saleFeaturedListings, 'No featured properties for sale'),
            const SizedBox(height: 24),
            _sectionHeader(
              'Recently Added',
              () => c.onSeeAll('Recently Added'),
            ),
            const SizedBox(height: 12),
            _buildSaleHorizontalList(c, c.saleRecentListings, 'No properties for sale yet'),
            if (c.saleRecentViewedListings.isNotEmpty) ...[
              const SizedBox(height: 24),
              _sectionHeader('Recently Viewed', null),
              const SizedBox(height: 12),
              _buildSaleHorizontalList(c, c.saleRecentViewedListings, ''),
            ],
            const SizedBox(height: 24),
            _sectionHeader(
              'Recommended for You',
              () => c.onSeeAll('Recommended'),
            ),
            const SizedBox(height: 12),
            _buildSaleRecommendedList(c),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildBuySearchBar(TenantHomeController c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: AppColor.whiteColor,
              borderRadius: BorderRadius.circular(6),
              elevation: 2,
              shadowColor: Colors.black26,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        if (c.searchController.text.trim().isNotEmpty) {
                          c.submitDashboardSearch();
                        } else {
                          c.openSearch();
                        }
                      },
                      child: SvgPicture.asset(
                        ProjectImages.search,
                        width: 18,
                        height: 18,
                        colorFilter: const ColorFilter.mode(
                          Color(0xff676767),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: c.searchController,
                        onChanged: c.onSearchChanged,
                        onSubmitted: c.submitDashboardSearch,
                        textInputAction: TextInputAction.search,
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search houses, apartments, land by name or city...',
                          hintStyle: GoogleFonts.poppins(
                            color: const Color(0xff676767),
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 15),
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
                                color: Color(0xff676767),
                              ),
                              onPressed: c.clearDashboardSearch,
                            );
                          }),
                        ),
                      ),
                    ),
                    Container(
                      height: 28,
                      width: 1,
                      color: AppColor.greyColor.withOpacity(0.5),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        Get.to(
                          () => TenantFilterScreen(),
                          arguments: {'source': 'home', 'purpose': 'sale'},
                        );
                      },
                      child: SvgPicture.asset(
                        ProjectImages.filterTenant,
                        width: 20,
                        height: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: AppColor.primaryColor,
            borderRadius: BorderRadius.circular(6),
            elevation: 2,
            child: InkWell(
              onTap: c.openBuyMapView,
              borderRadius: BorderRadius.circular(6),
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.map_outlined, color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuyPropertyTypes(TenantHomeController c) {
    return Obx(() {
      final types = TenantHomeController.propertyTypesNew;
      if (types.isEmpty) return const SizedBox.shrink();
      return SizedBox(
        height: 90,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: types.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, index) {
            final pt = types[index];
            final rawIcon = pt.icon ?? '';
            final fullIconUrl = ListingUtils.resolveImageUrl(rawIcon);
            return GestureDetector(
              onTap: () => c.onPropertyTypeClicked(pt),
              child: Container(
                width: 108,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xffF3F4F6)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.blackColor.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (fullIconUrl.isNotEmpty)
                      Image.network(
                        fullIconUrl,
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                        color: AppColor.primaryColor,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.home_work_outlined,
                          size: 22,
                          color: AppColor.primaryColor,
                        ),
                      )
                    else
                      Icon(
                        Icons.home_work_outlined,
                        size: 22,
                        color: AppColor.primaryColor,
                      ),
                    const SizedBox(height: 8),
                    Text(
                      pt.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: AppColor.blackColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildSaleHorizontalList(
    TenantHomeController c,
    RxList<Items> list,
    String emptyLabel,
  ) {
    return Obx(() {
      if (list.isEmpty) {
        if (emptyLabel.isEmpty) return const SizedBox.shrink();
        return SizedBox(
          height: 110,
          child: Center(
            child: Text(
              emptyLabel,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            ),
          ),
        );
      }
      return SizedBox(
        height: 235,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, index) => _saleListingCard(c, list[index]),
        ),
      );
    });
  }

  Widget _saleListingCard(TenantHomeController c, Items item) {
    final imageUrl = getImageUrl(item);
    final resolvedImg = ListingUtils.resolveImageUrl(imageUrl);
    final currency = item.currency ?? 'XAF';
    final priceStr = ListingUtils.formatPriceNumber(item.salePrice);
    final saleStatusLabel = ListingUtils.formatSaleStatus(item.saleStatus);
    final areaText = (item.propertyArea != null && item.propertyArea!.isNotEmpty)
        ? '${item.propertyArea} ${item.propertyUnit ?? 'sqm'}'
        : '';
    final specText = item.bedrooms != null
        ? '${item.bedrooms} Beds${areaText.isNotEmpty ? ' • $areaText' : ''}'
        : (item.landUseType != null && item.landUseType!.isNotEmpty)
            ? '${item.landUseType}${areaText.isNotEmpty ? ' • $areaText' : ''}'
            : areaText;

    return GestureDetector(
      onTap: () => c.onPropertyTapNew(item.listingId.toString()),
      child: Container(
        width: 205,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xffE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                resolvedImg.isNotEmpty
                    ? Image.network(
                        resolvedImg,
                        width: 205,
                        height: 118,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 205,
                          height: 118,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image_not_supported),
                        ),
                      )
                    : Image.asset(
                        ProjectImages.propertyImg,
                        width: 205,
                        height: 118,
                        fit: BoxFit.cover,
                      ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.saleStatus == 'sold'
                          ? const Color(0xffDC2626)
                          : item.saleStatus == 'under_offer'
                              ? const Color(0xffD97706)
                              : AppColor.primaryColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      saleStatusLabel,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Obx(() {
                    final isFav = controller.isListingFavorited(item.listingId.toString());
                    return InkWell(
                      onTap: () => c.addFavoritesListing(item.listingId.toString(), 'sale'),
                      child: isFav
                          ? SvgPicture.asset(ProjectImages.likeTrendingStay, width: 18, height: 18)
                          : SvgPicture.asset(ProjectImages.disLike, width: 18, height: 18),
                    );
                  }),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$currency $priceStr',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColor.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.title ?? 'Property for sale',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      SvgPicture.asset(
                        ProjectImages.location,
                        width: 11,
                        height: 11,
                        color: const Color(0xff6B7280),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [item.city, item.state, item.country]
                              .where((e) => e != null && e.isNotEmpty)
                              .join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: const Color(0xff6B7280),
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (specText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      specText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: AppColor.textColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleRecommendedList(TenantHomeController c) {
    return Obx(() {
      if (c.saleRecommendedListings.isEmpty) {
        return SizedBox(
          height: 90,
          child: Center(
            child: Text(
              'No recommended sale properties',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            ),
          ),
        );
      }
      return SizedBox(
        height: 235,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: c.saleRecommendedListings.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, index) {
            final rec = c.saleRecommendedListings[index];
            final mapped = Items(
              id: rec.id,
              listingId: rec.listingId,
              title: rec.title,
              city: rec.city,
              state: rec.state,
              country: rec.country,
              propertyArea: rec.propertyArea,
              propertyUnit: rec.propertyUnit,
              purpose: rec.purpose ?? 'sale',
              salePrice: rec.salePrice,
              currency: rec.currency,
              saleStatus: rec.saleStatus,
              bedrooms: rec.bedrooms,
              images: rec.images
                  ?.map((e) => tenant_model.Images(
                        id: e.id,
                        imageUrl: e.imageUrl,
                        sortOrder: e.sortOrder,
                        isMain: e.isMain,
                      ))
                  .toList(),
            );
            return _saleListingCard(c, mapped);
          },
        ),
      );
    });
  }

  // ── SEARCH BAR ───────────────────────────────────────────────────────────────

  Widget _buildSearchBar(TenantHomeController c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: AppColor.whiteColor,
              borderRadius: BorderRadius.circular(6),
              elevation: 2,
              shadowColor: Colors.black26,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        if (c.searchController.text.trim().isNotEmpty) {
                          c.submitDashboardSearch();
                        } else {
                          c.openSearch();
                        }
                      },
                      child: SvgPicture.asset(
                        ProjectImages.search,
                        width: 18,
                        height: 18,
                        colorFilter: const ColorFilter.mode(
                          Color(0xff676767),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: c.searchController,
                        onChanged: c.onSearchChanged,
                        onSubmitted: c.submitDashboardSearch,
                        textInputAction: TextInputAction.search,
                        style: GoogleFonts.poppins(
                          color: AppColor.textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search by property name, city or area',
                          hintStyle: GoogleFonts.poppins(
                            color: const Color(0xff676767),
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 15),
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
                                color: Color(0xff676767),
                              ),
                              onPressed: c.clearDashboardSearch,
                            );
                          }),
                        ),
                      ),
                    ),
                    Container(
                      height: 28,
                      width: 1,
                      color: AppColor.greyColor.withOpacity(0.5),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        Get.to(
                          () => TenantFilterScreen(),
                          arguments: {'source': 'home'},
                        );
                      },
                      child: SvgPicture.asset(
                        ProjectImages.filterTenant,
                        width: 20,
                        height: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── SECTION HEADER ───────────────────────────────────────────────────────────

  Widget _sectionHeader(String title, VoidCallback? onSeeAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Text(
                'See all',
                style: GoogleFonts.poppins(
                  color: AppColor.primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── TRENDING ─────────────────────────────────────────────────────────────────

  Widget _buildTrendingList(TenantHomeController c) {
    return Obx(() {
      if (c.isLoading.value) {
        return SizedBox(
          height: 200,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColor.primaryColor,
              strokeWidth: 3,
            ),
          ),
        );
      }
      if (c.trendingStaysNew.isEmpty) {
        return const SizedBox(
          height: 200,
          child: Center(child: Text('No trending stays')),
        );
      }
      return SizedBox(
        height: 200,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: c.trendingStaysNew.length,
          separatorBuilder: (_, __) => const SizedBox(width: 20),
          itemBuilder: (_, index) =>
              _trendingApiCard(c, c.trendingStaysNew[index]),
        ),
      );
    });
  }

  String? getImageUrl(Items item) {
    if (item.images == null || item.images!.isEmpty) return null;
    final mainImage = item.images!.firstWhere(
      (img) => img.isMain == true,
      orElse: () => item.images!.first,
    );
    return mainImage.imageUrl;
  }

  Widget _trendingApiCard(TenantHomeController c, Items item) {
    final imageUrl = getImageUrl(item);
    final imageUrlNew = (imageUrl != null && imageUrl.contains('http'))
        ? imageUrl
        : '${AppConstant.imageUrl}${imageUrl ?? ''}';

    return GestureDetector(
      onTap: () => c.onPropertyTapNew(item.listingId.toString()),
      child: SizedBox(
        width: 130,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: imageUrl != null
                      ? Image.network(
                          imageUrlNew,
                          width: 150,
                          height: 110,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 150,
                            height: 110,
                            color: Colors.grey[200],
                            child: const Icon(Icons.image_not_supported),
                          ),
                        )
                      : Image.asset(
                          ProjectImages.propertyImg,
                          width: 150,
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child:
                  Obx(() {
                    final isFav = controller.isListingFavorited(item.listingId.toString());
                    return InkWell(
                      onTap: () => c.addFavoritesListing(item.listingId.toString(), 'trending'),
                      child: isFav
                          ? SvgPicture.asset(ProjectImages.likeTrendingStay, width: 18, height: 18)
                          : SvgPicture.asset(ProjectImages.disLike, width: 18, height: 18),
                    );
                  })
                  // InkWell(
                  //   onTap: () => c.addFavoritesListing(
                  //     item.listingId.toString(),
                  //     'trending',
                  //   ),
                  //   child: item.favCount == 1
                  //       ? SvgPicture.asset(
                  //           ProjectImages.likeTrendingStay,
                  //           width: 18,
                  //           height: 18,
                  //         )
                  //       : SvgPicture.asset(
                  //           ProjectImages.disLike,
                  //           width: 18,
                  //           height: 18,
                  //         ),
                  // ),
                ),
                if (item.isTrending == true)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Top Listing',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'XAF ${formatPrice(item.rentPrice) ?? '0'}/${formatRentUnit(item.rentPriceUnit)}',
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${item.city ?? ''}, ${item.state ?? ''}',
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              children: [
                SvgPicture.asset(
                  ProjectImages.location,
                  width: 12,
                  height: 12,
                  color: AppColor.textColor,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.address1 ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
                const SizedBox(width: 4),
                Text(
                  '${item.reviewsCount ?? 0}',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '  •  ${_capitalize(item.furnishingStatus)}',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── CATEGORIES ───────────────────────────────────────────────────────────────

  Widget _buildCategories(TenantHomeController c) {
    return Obx(() {
      if (c.isCategoriesLoading.value && c.listingTypes.isEmpty) {
        return SizedBox(
          height: 90,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColor.primaryColor,
              strokeWidth: 3,
            ),
          ),
        );
      }
      if (c.listingTypes.isEmpty) {
        return const SizedBox.shrink();
      }
      return SizedBox(
        height: 95,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: c.listingTypes.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, index) {
            final cat = c.listingTypes[index];
            final rawIcon = cat.icon ?? '';
            final fullIconUrl = rawIcon.startsWith('http')
                ? rawIcon
                : (rawIcon.startsWith('/')
                    ? '${AppConstant.imageUrl}$rawIcon'
                    : '${AppConstant.imageUrl}/$rawIcon');
            final isSvg = rawIcon.toLowerCase().endsWith('.svg');

            return GestureDetector(
              onTap: () => c.onCategoryClicked(cat),
              child: Container(
                width: 105,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.blackColor.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(2, 2),
                    ),
                  ],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xffF3F4F6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (rawIcon.isNotEmpty)
                      isSvg
                          ? SvgPicture.network(
                              fullIconUrl,
                              width: 24,
                              height: 24,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.home_work_outlined,
                                size: 24,
                                color: Color(0xff6B7280),
                              ),
                            )
                          : Image.network(
                              fullIconUrl,
                              width: 24,
                              height: 24,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.home_work_outlined,
                                size: 24,
                                color: Color(0xff6B7280),
                              ),
                            )
                    else
                      const Icon(
                        Icons.home_work_outlined,
                        size: 24,
                        color: Color(0xff6B7280),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      cat.name.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: AppColor.blackColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  // ── FEATURED ─────────────────────────────────────────────────────────────────

  Widget _buildFeaturedList(TenantHomeController c) {
    return Obx(() {
      if (c.isLoading.value) {
        return SizedBox(
          height: 200,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColor.primaryColor,
              strokeWidth: 3,
            ),
          ),
        );
      }
      if (c.featuredPropertiesNew.isEmpty) {
        return const SizedBox(
          height: 200,
          child: Center(child: Text('No featured properties')),
        );
      }
      return SizedBox(
        height: 200,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: c.featuredPropertiesNew.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, index) =>
              _featuredApiCard(c, c.featuredPropertiesNew[index]),
        ),
      );
    });
  }

  Widget _featuredApiCard(TenantHomeController c, Items item) {
    final imageUrl = getImageUrl(item);
    final imageUrlNew = (imageUrl != null && imageUrl.contains('http'))
        ? imageUrl
        : '${AppConstant.imageUrl}${imageUrl ?? ''}';

    return GestureDetector(
      onTap: () => c.onPropertyTapNew(item.listingId.toString()),
      child: SizedBox(
        width: 190,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: imageUrl != null
                      ? Image.network(
                          imageUrlNew,
                          width: 190,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 190,
                            height: 120,
                            color: Colors.grey[200],
                            child: const Icon(Icons.image_not_supported),
                          ),
                        )
                      : Image.asset(
                          ProjectImages.listingDetail,
                          width: 190,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                ),
                // Bottom badges
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        ProjectImages.room,
                        height: 10,
                        width: 10,
                        color: Colors.white,
                      ),
                      Text(
                        ' ${item.roomDetails ?? '-'} |',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      SvgPicture.asset(
                        ProjectImages.bath,
                        height: 10,
                        width: 10,
                        color: Colors.white,
                      ),
                      Text(
                        ' ${item.bathrooms ?? 0} Bath |',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      SvgPicture.asset(
                        ProjectImages.furnished,
                        height: 10,
                        width: 10,
                        color: Colors.white,
                      ),
                      Flexible(
                        child: Text(
                          ' ${item.furnishingStatus ?? ''}',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Top Listing tag
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                      ),
                    ),
                    child: Text(
                      'Top Listing',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                // Favourite
                Positioned(
                  top: 8,
                  right: 8,
                  child:
                  Obx(() {
                    final isFav = controller.isListingFavorited(item.listingId.toString());
                    return InkWell(
                      onTap: () => c.addFavoritesListing(item.listingId.toString(), 'feature'),
                      child: isFav
                          ? SvgPicture.asset(ProjectImages.likeTrendingStay, width: 18, height: 18)
                          : SvgPicture.asset(ProjectImages.disLike, width: 18, height: 18),
                    );
                  })
                    /*InkWell(
                    onTap: () => c.addFavoritesListing(
                      item.listingId.toString(),
                      'feature',
                    ),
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
                  ),*/
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'XAF ${formatPrice(item.rentPrice) ?? '0'}/${formatRentUnit(item.rentPriceUnit)}',
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${item.roomDetails ?? ''} Apartment in ${item.city ?? ''}',
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColor.textColor,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                SvgPicture.asset(
                  ProjectImages.location,
                  width: 12,
                  height: 12,
                  color: AppColor.textColor,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.address1 ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColor.textColor,
                    ),
                  ),
                ),
                const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
                const SizedBox(width: 2),
                Text(
                  '${item.reviewsCount ?? 0}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── NEARBY ───────────────────────────────────────────────────────────────────

  Widget _buildNearbyCard(TenantHomeController c) {
    return Obx(() {
      if (c.isLoading.value) {
        return SizedBox(
          height: 140,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColor.primaryColor,
              strokeWidth: 3,
            ),
          ),
        );
      }

      final item = c.nearbyListing.value;
      if (item == null) {
        return const SizedBox(
          height: 100,
          child: Center(child: Text('No nearby listing')),
        );
      }

      String? imageUrl;
      if (item.images != null && item.images!.isNotEmpty) {
        final main = item.images!.firstWhere(
          (img) => img.isMain == true,
          orElse: () => item.images!.first,
        );
        imageUrl = main.imageUrl;
      }


      final imageUrlNew = (imageUrl != null && imageUrl.contains('http'))
          ? imageUrl
          : '${AppConstant.imageUrl}${imageUrl ?? ''}';

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GestureDetector(
          onTap: () => c.onPropertyTapNew(item.listingId.toString()),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xffE5E7EB)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                // Left – Image
                SizedBox(
                  width: 130,
                  height: 140,
                  child:(imageUrlNew != null && imageUrlNew.isNotEmpty)
                      ? Image.network(
                        imageUrlNew,
                          width: 130,
                          height: 140,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.image_not_supported),
                          ),
                        )
                      : _placeholderImage(),
                ),
                // Right – Details
                Expanded(
                  child: Container(
                    height: 140,
                    color: AppColor.primaryColor,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.title ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (item.rentPrice != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'XAF ${(double.tryParse(item.rentPrice?.toString() ?? '0')?.toInt() ?? 0)}',
                                  style: GoogleFonts.poppins(
                                    color: AppColor.primaryColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        _dealLine('Type:', item.roomDetails ?? '-'),
                        _dealLine(
                          'City:',
                          '${item.city ?? ''}, ${item.state ?? ''}',
                        ),
                        _dealLine(
                          'Validity:',
                          formatValidity(item.availableFrom),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Color(0xffFFAD22),
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${item.reviewsCount ?? 0} ',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ── RECOMMENDED ──────────────────────────────────────────────────────────────

  Widget _buildRecommendedList(TenantHomeController c) {
    return Obx(() {
      if (c.isLoading.value) {
        return SizedBox(
          height: 260,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColor.primaryColor,
              strokeWidth: 3,
            ),
          ),
        );
      }
      if (c.recommendedListings.isEmpty) {
        return const SizedBox(
          height: 100,
          child: Center(child: Text('No recommended listings')),
        );
      }
      return SizedBox(
        height: 260,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: c.recommendedListings.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, index) =>
              _recommendedCard(c, c.recommendedListings[index]),
        ),
      );
    });
  }

  Widget _recommendedCard(
    TenantHomeController c,
    RecommendationListingDataModel item,
  ) {
    String? imageUrl;
    if (item.images != null && item.images!.isNotEmpty) {
      final main = item.images!.firstWhere(
        (img) => img.isMain == true,
        orElse: () => item.images!.first,
      );
      imageUrl = main.imageUrl;
    }

    final imageUrlNew = (imageUrl != null && imageUrl.contains('http'))
        ? imageUrl
        : '${AppConstant.imageUrl}${imageUrl ?? ''}';

    return InkWell(
      onTap: () => c.onPropertyTapNew(item.listingId.toString()),
      child: SizedBox(
        width: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: (imageUrlNew != null && imageUrlNew.isNotEmpty)
                      ? Image.network(
                        imageUrlNew,
                          width: 150,
                          height: 110,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _placeholderImage(),
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              width: 150,
                              height: 110,
                              color: Colors.grey[200],
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                        )
                      : _placeholderImage(),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Obx(() {
                    final isFav = controller.isListingFavorited(item.listingId.toString());
                    return InkWell(
                      onTap: () => c.addFavoritesListing(item.listingId.toString(), 'feature'),
                      child: isFav
                          ? SvgPicture.asset(ProjectImages.likeTrendingStay, width: 18, height: 18)
                          : SvgPicture.asset(ProjectImages.disLike, width: 18, height: 18),
                    );
                  }),
                  // child: InkWell(
                  //   onTap: () => c.addFavoritesListing(
                  //     item.listingId.toString(),
                  //     'recommended',
                  //   ),
                  //   child: item.favCount == 1
                  //       ? SvgPicture.asset(
                  //           ProjectImages.likeTrendingStay,
                  //           width: 18,
                  //           height: 18,
                  //         )
                  //       : SvgPicture.asset(
                  //           ProjectImages.disLike,
                  //           width: 18,
                  //           height: 18,
                  //         ),
                  // ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'XAF ${formatPrice(item.rentPrice) ?? '0'} / ${formatRentUnit(item.rentPriceUnit) ?? 'month'}',
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              item.city ?? '',
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                SvgPicture.asset(
                  ProjectImages.location,
                  width: 12,
                  height: 12,
                  color: AppColor.textColor,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.address1 ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
                const SizedBox(width: 4),
                Text(
                  '${formatRating(item.averageRating) ?? '0.0'} (${item.reviewsCount ?? 0})',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '  •  ${_capitalize(item.furnishingStatus)}',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── DEALS (legacy static) ────────────────────────────────────────────────────

  Widget _buildDealsSection(TenantHomeController c) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: c.dealsNearYou.map((deal) => _dealCard(deal)).toList(),
        ),
      ),
    );
  }

  Widget _dealCard(TenantDealItem deal) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xffE5E7EB)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Image.asset(deal.imageAsset, fit: BoxFit.cover, height: 140),
          ),
          Expanded(
            flex: 5,
            child: Container(
              color: AppColor.primaryColor,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          deal.title,
                          style: GoogleFonts.poppins(
                            color: AppColor.whiteColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          deal.discount,
                          style: GoogleFonts.poppins(
                            color: AppColor.primaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _dealLine('Apply on:', deal.applyOn),
                  _dealLine('Condition:', deal.condition),
                  _dealLine('Validity:', deal.validity),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Color(0xffFFAD22),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${deal.rating} (${deal.reviewCount})',
                        style: GoogleFonts.poppins(
                          color: AppColor.whiteColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── SHARED HELPERS ───────────────────────────────────────────────────────────

  Widget _dealLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.85),
            fontSize: 9,
          ),
          children: [
            TextSpan(
              text: '$label ',
              style: GoogleFonts.poppins(
                color: AppColor.whiteColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(
              text: value,
              style: GoogleFonts.poppins(
                color: AppColor.whiteColor,
                fontSize: 11,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: 150,
      height: 110,
      color: Colors.grey[300],
      child: const Icon(Icons.home, color: Colors.grey, size: 40),
    );
  }

  String _capitalize(String? text) {
    if (text == null || text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  String formatValidity(String? date) {
    if (date == null || date.isEmpty) return '';
    try {
      final parsedDate = DateTime.parse(date);
      return 'Till ${DateFormat('d MMMM').format(parsedDate)}';
    } catch (e) {
      return '';
    }
  }

  // ── LEGACY STATIC CARD (kept for reference, not used in active build) ────────

  Widget _trendingCard(TenantHomeController c, TenantPropertyItem item) {
    return GestureDetector(
      child: SizedBox(
        width: 130,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    item.imageAsset,
                    width: 150,
                    height: 110,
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
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(10),
                        ),
                      ),
                      child: Text(
                        item.tag!,
                        style: GoogleFonts.poppins(
                          color: AppColor.whiteColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Obx(
                    () => InkWell(
                      onTap: () => c.toggleFavorite(item),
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
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.price,
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              item.city,
              style: GoogleFonts.poppins(
                color: AppColor.blackColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                SvgPicture.asset(
                  ProjectImages.location,
                  width: 12,
                  height: 12,
                  color: AppColor.textColor,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: AppColor.textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, color: Color(0xffFBBF24), size: 14),
                const SizedBox(width: 4),
                Text(
                  '${item.rating} (${item.reviewCount})',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '  •  ${item.furnished}',
                  style: GoogleFonts.poppins(
                    color: AppColor.textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── SHIMMER HELPERS ─────────────────────────────────────────────────────────

  Widget _shimmerBox({
    double width = double.infinity,
    double height = 12,
    double radius = 4,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _shimmerWrap(Widget child) {
    return Shimmer.fromColors(
      baseColor: const Color(0xffE5E7EB),
      highlightColor: const Color(0xffF9FAFB),
      child: child,
    );
  }

  /// Shimmer skeleton for Trending card (width 130)
  Widget _trendingShimmerCard() {
    return _shimmerWrap(
      SizedBox(
        width: 130,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shimmerBox(width: 130, height: 110, radius: 10),
            const SizedBox(height: 8),
            _shimmerBox(width: 80, height: 12),
            const SizedBox(height: 4),
            _shimmerBox(width: 60, height: 10),
            const SizedBox(height: 4),
            _shimmerBox(width: 110, height: 10),
            const SizedBox(height: 4),
            _shimmerBox(width: 70, height: 10),
          ],
        ),
      ),
    );
  }

  /// Shimmer skeleton for Featured card (width 190)
  Widget _featuredShimmerCard() {
    return _shimmerWrap(
      SizedBox(
        width: 190,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shimmerBox(width: 190, height: 120, radius: 4),
            const SizedBox(height: 8),
            _shimmerBox(width: 100, height: 12),
            const SizedBox(height: 4),
            _shimmerBox(width: 140, height: 10),
            const SizedBox(height: 4),
            _shimmerBox(width: 160, height: 10),
          ],
        ),
      ),
    );
  }

  /// Shimmer skeleton for Recommended card (width 150)
  Widget _recommendedShimmerCard() {
    return _shimmerWrap(
      SizedBox(
        width: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shimmerBox(width: 150, height: 110, radius: 10),
            const SizedBox(height: 8),
            _shimmerBox(width: 90, height: 12),
            const SizedBox(height: 4),
            _shimmerBox(width: 60, height: 10),
            const SizedBox(height: 4),
            _shimmerBox(width: 130, height: 10),
            const SizedBox(height: 4),
            _shimmerBox(width: 100, height: 10),
          ],
        ),
      ),
    );
  }

  /// Shimmer skeleton for Nearby card
  Widget _nearbyShimmerCard() {
    return _shimmerWrap(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _shimmerBox(width: 130, height: 140, radius: 0),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _shimmerBox(width: 120, height: 12),
                      _shimmerBox(width: 80, height: 10),
                      _shimmerBox(width: 100, height: 10),
                      _shimmerBox(width: 90, height: 10),
                      _shimmerBox(width: 50, height: 10),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shimmer skeleton for Category chip
  Widget _categoryShimmerItem() {
    return _shimmerWrap(
      Container(
        width: 100,
        height: 80,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shimmerBox(width: 20, height: 20, radius: 4),
            const SizedBox(height: 8),
            _shimmerBox(width: 70, height: 10),
          ],
        ),
      ),
    );
  }
}

String formatPrice(dynamic price) {
  if (price == null) return '0';

  final value = double.tryParse(price.toString()) ?? 0;

  return value % 1 == 0 ? value.toInt().toString() : value.toString();
}

String formatRating(dynamic rating) {
  if (rating == null) return '0';

  final value = double.tryParse(rating.toString()) ?? 0;

  return value % 1 == 0 ? value.toInt().toString() : value.toString();
}

String formatRentUnit(String? unit) {
  if (unit == null || unit.isEmpty) return 'Month';

  return unit
      .replaceFirst('per_', '')
      .split('_')
      .map((e) => e[0].toUpperCase() + e.substring(1).toLowerCase())
      .join(' ');
}
