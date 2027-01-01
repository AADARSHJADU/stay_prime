import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/model/tenant_booking_item_mapper.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/screen/tenant_add_review_screen.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/screen/tenant_booking_details_screen.dart';
import 'package:stay_prime/tenant_flow/booking_bottom/screen/tenant_invoice_screen.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../common/screen/notification_screen.dart';
import '../../../utils/app_constant.dart';
import '../../core/tenant_session_service.dart';
import '../../review/screen/review_screen.dart';
import '../model/get_tenant_booking_model.dart';

enum BookingTab { upcoming, ongoing, completed }

class TenantBookingItem {
  TenantBookingItem({
    required this.id,
    required this.listingId,
    required this.title,
    required this.address,
    required this.moveInDate,
    required this.duration,
    required this.rent,
    required this.status,
    String? imageAsset,
  }): imageAsset = imageAsset ?? ProjectImages.propertyImg;

  final String id;
  final String listingId;
  final String title;
  final String address;
  final String moveInDate;
  final String duration;
  final String rent;
  final String imageAsset;
  final BookingTab status;
}

class BookingBottomController extends GetxController {
  Worker? _loginWorker;
  final ScrollController scrollController = ScrollController();

  final Rx<TenantStayTypeFilter> selectedStayType =
      TenantStayTypeFilter.longStay.obs;
  final Rx<TenantBookingStatusFilter> selectedStatusFilter =
      TenantBookingStatusFilter.all.obs;

  int _activeRequestToken = 0;

  String get stayTypeApiParam =>
      selectedStayType.value == TenantStayTypeFilter.longStay
          ? 'long_stay'
          : 'short_stay';

  String buildBookingsUrl(int page, {String? stayType}) {
    final resolvedStay = stayType ?? stayTypeApiParam;
    return '${AppConstant.baseUrl}${AppConstant.getTenantBookings}'
        '?page=$page&limit=$_limit&stayType=$resolvedStay';
  }

  void selectStayType(
    TenantStayTypeFilter stayType, {
    bool forceFetch = false,
  }) {
    final changed = selectedStayType.value != stayType;
    if (!changed && !forceFetch) return;
    selectedStayType.value = stayType;
    _currentPage = 1;
    hasNextPage.value = false;
    if (changed) {
      getTenantBooking.clear();
    }
    getTenantBookings(forceRefresh: true);
  }

  void selectStatusFilter(TenantBookingStatusFilter status) {
    if (selectedStatusFilter.value == status) return;
    selectedStatusFilter.value = status;
  }

  List<Items> get filteredBookings {
    final filter = selectedStatusFilter.value;
    if (filter == TenantBookingStatusFilter.all) {
      return getTenantBooking.toList();
    }
    return getTenantBooking.where((item) {
      final raw = normalizedStatus(item);
      switch (filter) {
        case TenantBookingStatusFilter.all:
          return true;
        case TenantBookingStatusFilter.appliedPending:
          return raw == 'applied' || raw == 'pending';
        case TenantBookingStatusFilter.confirmed:
          return raw == 'confirmed';
        case TenantBookingStatusFilter.completed:
          return raw == 'completed';
        case TenantBookingStatusFilter.cancelled:
          return raw == 'cancelled';
      }
    }).toList();
  }

  String normalizedStatus(Items item) =>
      (item.status ?? 'applied').trim().toLowerCase();

  String statusBadgeLabel(Items item) {
    switch (normalizedStatus(item)) {
      case 'pending':
        return 'Pending Approval';
      case 'applied':
        return 'Applied (Pay at Property)';
      case 'confirmed':
        return 'Confirmed';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending Approval';
    }
  }

  bool isLongStayItem(Items item) {
    final raw = (item.stayType ?? item.listing?.stayType ?? stayTypeApiParam)
        .toLowerCase();
    return raw == 'long_stay';
  }

  bool canReviewItem(Items item) {
    final raw = normalizedStatus(item);
    return raw == 'confirmed' || raw == 'completed';
  }

  String appliedDateLabel(Items item) {
    final raw = item.createdAt;
    if (raw == null || raw.isEmpty) return '';
    try {
      final date = DateTime.parse(raw).toLocal();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return 'Applied: ${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<TenantSessionService>()) {
      if (TenantSessionService.to.isLoggedIn.value) {
        getTenantBookings();
      }

      _loginWorker = ever<bool>(TenantSessionService.to.isLoggedIn, (loggedIn) {
        if (loggedIn) {
          _currentPage = 1;
          getTenantBookings(forceRefresh: true);
        } else {
          getTenantBooking.clear();
          hasNextPage.value = false;
        }
      });
    }
    scrollController.addListener(() {
      if (scrollController.hasClients &&
          scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 200) {
        getTenantBookings(loadMore: true);
      }
    });
  }

  @override
  void onClose() {
    _loginWorker?.dispose();
    scrollController.dispose();
    super.onClose();
  }

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  int _currentPage = 1;
  final RxList<Items> getTenantBooking = <Items>[].obs;

  static const int _limit = 10;

  Future<void> getTenantBookings({
    bool loadMore = false,
    bool forceRefresh = false,
  }) async {
    debugPrint('getTenantBookings');

    // Login nahi hai to API hi mat maro (token nahi hoga)
    if (Get.isRegistered<TenantSessionService>() &&
        !TenantSessionService.to.isLoggedIn.value) {
      getTenantBooking.clear();
      return;
    }

    // Agar already load ho rha hai to skip (unless forced on tab switch)
    if (!forceRefresh && (isLoading.value || isLoadingMore.value)) return;
    if (loadMore && isLoadingMore.value) return;

    if (loadMore) {
      if (!hasNextPage.value) return;
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
    }

    final int requestToken = ++_activeRequestToken;
    final String requestedStayType = stayTypeApiParam;

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final page = loadMore ? _currentPage : 1;

      final String url = buildBookingsUrl(page, stayType: requestedStayType);
      debugPrint('getTenantBookings URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('getTenantBookings status: ${response.statusCode}');

      if (requestToken != _activeRequestToken ||
          requestedStayType != stayTypeApiParam) {
        return;
      }

      if (response.statusCode == 200) {
        final model = GetTenantBookingModel.fromJson(jsonDecode(response.body));
        final newItems = model.data?.items ?? [];
        final pagination = model.data?.pagination;

        if (loadMore) {
          getTenantBooking.addAll(newItems);
        } else {
          getTenantBooking.assignAll(newItems);
          _currentPage = 1;
        }

        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) _currentPage++;

        debugPrint('getTenantBooking: ${getTenantBooking.length}');
      } else {
        debugPrint('Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error getTenantBookings: $e');
    } finally {
      if (requestToken == _activeRequestToken) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  /// Pehli image ka full URL banata hai. Agar backend relative path
  /// bhejta hai (jaise "/uploads/...") to baseUrl prepend kar deta hai.
  String imageUrlFor(Items item) {
    final images = item.listing?.images;
    if (images == null || images.isEmpty) {
      return ProjectImages.propertyImg;
    }
    final url = images.first.imageUrl ?? '';
    if (url.isEmpty) return ProjectImages.propertyImg;
    if (url.startsWith('http')) return url;
    return AppConstant.imageUrl + url;
  }

  String rentLabel(Items item) {
    final rent = double.tryParse(item.listing?.rentPrice ?? '') ?? 0;
    final unit = _unitLabel(item.listing?.rentPriceUnit);
    return 'XAF ${rent.toInt()}$unit';
  }

  String _unitLabel(String? unit) {
    switch (unit) {
      case 'per_day':
        return '/ Day';
      case 'per_month':
        return '/ Month';
      case 'per_year':
        return '/ Year';
      default:
        return '';
    }
  }

  String availableFromLabel(Items item) {
    final candidates = [item.listing?.availableFrom, item.createdAt];
    for (final raw in candidates) {
      if (raw == null || raw.trim().isEmpty) continue;
      final date = DateTime.tryParse(raw.trim());
      if (date != null) {
        final local = date.toLocal();
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        return '${local.day} ${months[local.month - 1]} ${local.year}';
      }
    }
    return 'Immediate';
  }

  String stayTypeLabel(Items item) {
    final raw = (item.stayType ?? item.listing?.stayType ?? stayTypeApiParam)
        .trim();
    if (raw.isEmpty) return '—';
    return raw
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String addressLabel(Items item) {
    final listing = item.listing;
    if (listing == null) return '—';
    final parts = [listing.address1, listing.city, listing.state]
        .where((e) => e != null && e.isNotEmpty)
        .toList();
    return parts.isEmpty ? '—' : parts.join(', ');
  }

  String titleLabel(Items item) => item.listing?.title ?? '—';

  void onNotifications() {
    Get.to(()=> NotificationScreen());
  }

  // void messageLandlord(Items item) {
  //   TenantAccessGuard.openLandlordChat({
  //     'name': 'Steve Austin',
  //     'propertyTitle': titleLabel(item),
  //     'address': addressLabel(item),
  //     'imageAsset': imageUrlFor(item),
  //     'checkIn': availableFromLabel(item),
  //     'checkOut': '—',
  //     'isOnline': true,
  //   });
  // }

  void viewDetails(Items item) {
    final listingRef =
        item.listing?.listingId ?? item.listingId?.toString() ?? '';
    Get.to(
      () => TenantBookingDetailsScreen(),
      arguments: {
        'bookingId': item.bookingId,
        'listingId': listingRef,
        'title': titleLabel(item),
        'address': addressLabel(item),
        'imageAsset': imageUrlFor(item),
        'moveInDate': availableFromLabel(item),
        'stayType': stayTypeLabel(item),
        'rent': rentLabel(item),
      },
    );
  }

  void addReview(Items item) {
    final listingRef =
        item.listing?.listingId ?? item.listingId?.toString() ?? '';
    Get.to(
      () => ReviewScreen(),
      arguments: {
        'bookingId': item.bookingId,
        'listingId': listingRef,
        'title': titleLabel(item),
      },
    );
  }

  void openInvoice(Items item) {
    // print(item.paymentId);
    Get.to(
          () => TenantInvoiceScreen(),
      arguments: {
        'bookingId': item.bookingId,
        'paymentId': item.invoicePaymentId,
        'title': titleLabel(item),
      },
    );
  }

  void bookAgain(Items item) {
    // Get.snackbar('Book Again', 'Rebook ${titleLabel(item)}', snackPosition: SnackPosition.BOTTOM);
  }
}
/*class BookingBottomController extends GetxController {

  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    getTenantBookings();
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        getTenantBookings(loadMore: true);
      }
    });
  }

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasNextPage = false.obs;
  int _currentPage = 1;
  final RxList<Items> getTenantBooking = <Items>[].obs;

  static const int _limit = 10;

  Future<void> getTenantBookings({bool loadMore = false}) async {
    debugPrint('getTenantBookings');
    // Agar already load ho rha hai to skip
    if (isLoading.value || isLoadingMore.value) return;

    if (loadMore) {
      if (!hasNextPage.value) return;
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
    }

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      final page = loadMore ? _currentPage : 1;

      final String url = '${AppConstant.baseUrl}${AppConstant.getTenantBookings}'
          '?page=$page&limit=$_limit';
      debugPrint('fetchListings URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('getTenantBookings status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final model = GetTenantBookingModel.fromJson(jsonDecode(response.body));
        final newItems = model.data?.items ?? [];
        final pagination = model.data?.pagination;

        if (loadMore) {
          getTenantBooking.addAll(newItems);
        } else {
          getTenantBooking.assignAll(newItems);
          _currentPage = 1;
        }

        hasNextPage.value = pagination?.hasNextPage ?? false;
        if (hasNextPage.value) _currentPage++;

        debugPrint('getTenantBooking: ${getTenantBooking.length}');
      } else {
        debugPrint('Error: ${jsonDecode(response.body)['message']}');
      }
    } catch (e) {
      debugPrint('Error fetchListings: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// Pehli image ka full URL banata hai. Agar backend relative path
  /// bhejta hai (jaise "/uploads/...") to baseUrl prepend kar deta hai.
  String imageUrlFor(Items item) {
    final images = item.listing?.images;
    if (images == null || images.isEmpty) {
      return ProjectImages.propertyImg;
    }
    final url = images.first.imageUrl ?? '';
    if (url.isEmpty) return ProjectImages.propertyImg;
    if (url.startsWith('http')) return url;
    return AppConstant.baseUrl + url;
  }

  String rentLabel(Items item) {
    final rent = double.tryParse(item.listing?.rentPrice ?? '') ?? 0;
    final unit = _unitLabel(item.listing?.rentPriceUnit);
    return 'XAF ${rent.toInt()}$unit';
  }

  String _unitLabel(String? unit) {
    switch (unit) {
      case 'per_day':
        return '/ Day';
      case 'per_month':
        return '/ Month';
      case 'per_year':
        return '/ Year';
      default:
        return '';
    }
  }

  String availableFromLabel(Items item) {
    final candidates = [item.listing?.availableFrom, item.createdAt];
    for (final raw in candidates) {
      if (raw == null || raw.trim().isEmpty) continue;
      final date = DateTime.tryParse(raw.trim());
      if (date != null) {
        final local = date.toLocal();
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        return '${local.day} ${months[local.month - 1]} ${local.year}';
      }
    }
    return 'Immediate';
  }

  String stayTypeLabel(Items item) {
    final raw = (item.stayType ?? item.listing?.stayType ?? stayTypeApiParam)
        .trim();
    if (raw.isEmpty) return '—';
    return raw
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String addressLabel(Items item) {
    final listing = item.listing;
    if (listing == null) return '—';
    final parts = [listing.address1, listing.city, listing.state]
        .where((e) => e != null && e.isNotEmpty)
        .toList();
    return parts.isEmpty ? '—' : parts.join(', ');
  }

  String titleLabel(Items item) => item.listing?.title ?? '—';

  void onNotifications() {}

  void messageLandlord(Items item) {
    TenantAccessGuard.openLandlordChat({
      'name': 'Steve Austin',
      'propertyTitle': titleLabel(item),
      'address': addressLabel(item),
      'imageAsset': imageUrlFor(item),
      'checkIn': availableFromLabel(item),
      'checkOut': '—',
      'isOnline': true,
    });
  }

  void viewDetails(Items item) {
    Get.to(
          () => TenantBookingDetailsScreen(),
      arguments: {
        'bookingId': item.bookingId,
        'listingId': item.listingId,
        'title': titleLabel(item),
        'address': addressLabel(item),
        'imageAsset': imageUrlFor(item),
        'moveInDate': availableFromLabel(item),
        'stayType': stayTypeLabel(item),
        'rent': rentLabel(item),
      },
    );
  }

  void addReview(Items item) {
    Get.to(
          () => TenantAddReviewScreen(),
      arguments: {
        'bookingId': item.bookingId,
        'listingId': item.listingId,
        'title': titleLabel(item),
      },
    );
  }

  void openInvoice(Items item) {
    Get.to(
          () => TenantInvoiceScreen(),
      arguments: {
        'bookingId': item.bookingId,
        'paymentId': item.invoicePaymentId,
        'title': titleLabel(item),
      },
    );
  }

  void bookAgain(Items item) {
    // Get.snackbar('Book Again', 'Rebook ${titleLabel(item)}', snackPosition: SnackPosition.BOTTOM);
  }
}*/
// class BookingBottomController extends GetxController {
//   final RxInt selectedTabIndex = 0.obs;
//
//   final List<TenantBookingItem> _allBookings = [
//     TenantBookingItem(
//       listingId: '',
//       id: '1',
//       title: 'Modern Room Near 75 Howard Street',
//       address: '75 Howard St, San Francisco',
//       moveInDate: '26 April 2026',
//       duration: '3 Month',
//       rent: '\$360/ Month',
//       status: BookingTab.upcoming,
//     ),
//     TenantBookingItem(
//       listingId: '',
//       id: '2',
//       title: 'Modern Room Near 75 Howard Street',
//       address: '75 Howard St, San Francisco',
//       moveInDate: '26 April 2026',
//       duration: '3 Month',
//       rent: '\$360/ Month',
//       status: BookingTab.upcoming,
//     ),
//     TenantBookingItem(
//       listingId: '',
//       id: '3',
//       title: 'Modern Room Near 75 Howard Street',
//       address: '75 Howard St, San Francisco',
//       moveInDate: '26 April 2026',
//       duration: '3 Month',
//       rent: '\$360/ Month',
//       status: BookingTab.ongoing,
//     ),
//     TenantBookingItem(
//       listingId: '',
//       id: '4',
//       title: 'Modern Room Near 75 Howard Street',
//       address: '75 Howard St, San Francisco',
//       moveInDate: '26 April 2026',
//       duration: '3 Month',
//       rent: '\$360/ Month',
//       status: BookingTab.ongoing,
//     ),
//     TenantBookingItem(
//       listingId: '',
//       id: '5',
//       title: 'Modern Room Near 75 Howard Street',
//       address: '75 Howard St, San Francisco',
//       moveInDate: '26 April 2026',
//       duration: '3 Month',
//       rent: '\$360/ Month',
//       status: BookingTab.completed,
//     ),
//     TenantBookingItem(
//       listingId: '',
//       id: '6',
//       title: 'Modern Room Near 75 Howard Street',
//       address: '75 Howard St, San Francisco',
//       moveInDate: '26 April 2026',
//       duration: '3 Month',
//       rent: '\$360/ Month',
//       status: BookingTab.completed,
//     ),
//   ];
//
//   BookingTab get currentTab => BookingTab.values[selectedTabIndex.value];
//
//   List<TenantBookingItem> get filteredBookings =>
//       _allBookings.where((b) => b.status == currentTab).toList();
//
//   void selectTab(int index) {
//     if (index < 0 || index >= BookingTab.values.length) return;
//     selectedTabIndex.value = index;
//   }
//
//   String tabLabel(BookingTab tab) {
//     switch (tab) {
//       case BookingTab.upcoming:
//         return 'Upcoming';
//       case BookingTab.ongoing:
//         return 'Ongoing';
//       case BookingTab.completed:
//         return 'Completed';
//     }
//   }
//
//   String statusLabel(BookingTab tab) {
//     switch (tab) {
//       case BookingTab.upcoming:
//         return 'Upcoming';
//       case BookingTab.ongoing:
//         return 'Ongoing';
//       case BookingTab.completed:
//         return 'Completed';
//     }
//   }
//
//   void onNotifications() {}
//
//   void messageLandlord(TenantBookingItem item) {
//     TenantAccessGuard.openLandlordChat({
//       'name': 'Steve Austin',
//       'propertyTitle': item.title,
//       'address': item.address,
//       'imageAsset': item.imageAsset,
//       'checkIn': item.moveInDate,
//       'checkOut': '—',
//       'isOnline': true,
//     });
//   }
//
//   void viewDetails(TenantBookingItem item) {
//     Get.to(
//       () => TenantBookingDetailsScreen(),
//       arguments: item.toBookingArgs(),
//     );
//   }
//
//   void addReview(TenantBookingItem item) {
//     Get.to(
//       () => TenantAddReviewScreen(),
//       arguments: item.toBookingArgs(),
//     );
//   }
//
//   void openInvoice(TenantBookingItem item) {
//     Get.to(
//       () => TenantInvoiceScreen(),
//       arguments: item.toBookingArgs(),
//     );
//   }
//
//   void bookAgain(TenantBookingItem item) {
//     // Get.snackbar('Book Again', 'Rebook ${item.title}', snackPosition: SnackPosition.BOTTOM);
//   }
//
//
//   final RxBool isLoading = false.obs;
//   final RxBool isLoadingMore = false.obs;
//   final RxBool hasNextPage = false.obs;
//   int _currentPage = 1;
//   final RxList<Items> getTenantBooking = <Items>[].obs;
//   Future<void> fetchListings({bool loadMore = false}) async {
//     debugPrint('fetchListings');
//     // Agar already load ho rha hai to skip
//     if (isLoading.value || isLoadingMore.value) return;
//
//     if (loadMore) {
//       if (!hasNextPage.value) return;
//       isLoadingMore.value = true;
//     } else {
//       isLoading.value = true;
//     }
//
//     try {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       String? token = prefs.getString('token');
//
//       final page = loadMore ? _currentPage : 1;
//
//       // String url = '${AppConstant.baseUrl}${AppConstant.landlordListings}'
//       //     '?sort=$sort&page=$page&limit=10';
//       // if (filter.isNotEmpty) url += '&filter=$filter';
//
//       String url =AppConstant.baseUrl + AppConstant.getTenantBookings;
//       debugPrint('fetchListings URL: $url');
//
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {
//           "Accept": "application/json",
//           "Content-Type": "application/json",
//             "Authorization": "Bearer $token",
//         },
//       );
//
//       debugPrint('fetchListings status: ${response.statusCode}');
//
//       if (response.statusCode == 200) {
//         final model = GetTenantBookingModel.fromJson(jsonDecode(response.body));
//         final newItems = model.data?.items ?? [];
//         final pagination = model.data?.pagination;
//
//         // Filter based on flags
//         final trending = newItems;
//
//         if (loadMore) {
//           getTenantBooking.addAll(trending);
//         } else {
//           getTenantBooking.assignAll(trending);
//           _currentPage = 1;
//         }
//
//         hasNextPage.value = pagination?.hasNextPage ?? false;
//         if (hasNextPage.value) _currentPage++;
//
//         debugPrint('getTenantBooking: ${getTenantBooking.length}');
//       } else {
//         debugPrint('Error: ${jsonDecode(response.body)['message']}');
//       }
//     } catch (e) {
//       debugPrint('Error fetchListings: $e');
//     } finally {
//       isLoading.value = false;
//       isLoadingMore.value = false;
//     }
//   }
// }
