import 'package:stay_prime/utils/listing_utils.dart';

enum BookingStayFilter { all, shortStay, longStay }

enum BookingPurposeFilter { all, rent, sale }

enum BookingStateFilter { all, active, pending, rejected, archived, boosted }

enum ReceivedMainFilter {
  all,
  boosted,
  booked,
  saleEnquiries,
  approved,
  pending,
  rejected,
  archived,
}

extension ReceivedMainFilterX on ReceivedMainFilter {
  String get apiValue {
    switch (this) {
      case ReceivedMainFilter.all:
        return 'all';
      case ReceivedMainFilter.boosted:
        return 'boosted';
      case ReceivedMainFilter.booked:
        return 'booked';
      case ReceivedMainFilter.saleEnquiries:
        return 'sale_enquiries';
      case ReceivedMainFilter.approved:
        return 'approved';
      case ReceivedMainFilter.pending:
        return 'pending';
      case ReceivedMainFilter.rejected:
        return 'rejected';
      case ReceivedMainFilter.archived:
        return 'archived';
    }
  }

  String get label {
    switch (this) {
      case ReceivedMainFilter.all:
        return 'All Properties';
      case ReceivedMainFilter.boosted:
        return 'Boosted';
      case ReceivedMainFilter.booked:
        return 'Bookings';
      case ReceivedMainFilter.saleEnquiries:
        return 'Sale Enquiries';
      case ReceivedMainFilter.approved:
        return 'Active';
      case ReceivedMainFilter.pending:
        return 'Pending';
      case ReceivedMainFilter.rejected:
        return 'Rejected';
      case ReceivedMainFilter.archived:
        return 'Archived';
    }
  }

  static List<ReceivedMainFilter> optionsForPurpose(
    BookingPurposeFilter purpose,
  ) {
    if (purpose == BookingPurposeFilter.sale) {
      return const [
        ReceivedMainFilter.all,
        ReceivedMainFilter.boosted,
        ReceivedMainFilter.saleEnquiries,
        ReceivedMainFilter.approved,
        ReceivedMainFilter.pending,
        ReceivedMainFilter.rejected,
        ReceivedMainFilter.archived,
      ];
    }
    return const [
      ReceivedMainFilter.all,
      ReceivedMainFilter.boosted,
      ReceivedMainFilter.booked,
      ReceivedMainFilter.approved,
      ReceivedMainFilter.pending,
      ReceivedMainFilter.rejected,
      ReceivedMainFilter.archived,
    ];
  }
}

class ReceivedBookingListing {
  final int? id;
  final String listingId;
  final String title;
  final String? address1;
  final String? city;
  final String? state;
  final String purpose;
  final String? status;
  final String? saleStatus;
  final bool isArchived;
  final bool isBooked;
  final bool? isBoosted;
  final bool? isActivelyBoosted;
  final String? boostExpiresAt;
  final dynamic rentPrice;
  final dynamic salePrice;
  final String currency;
  final String? imageUrl;
  final String? stayType;

  const ReceivedBookingListing({
    this.id,
    required this.listingId,
    required this.title,
    this.address1,
    this.city,
    this.state,
    this.purpose = 'rent',
    this.status,
    this.saleStatus,
    this.isArchived = false,
    this.isBooked = false,
    this.isBoosted,
    this.isActivelyBoosted,
    this.boostExpiresAt,
    this.rentPrice,
    this.salePrice,
    this.currency = 'XAF',
    this.imageUrl,
    this.stayType,
  });

  factory ReceivedBookingListing.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ReceivedBookingListing(
        listingId: '',
        title: 'Property',
      );
    }

    String? extractedImage;
    final rawImages = json['images'];
    if (rawImages is List && rawImages.isNotEmpty) {
      Map<String, dynamic>? mainMap;
      for (final img in rawImages) {
        if (img is Map<String, dynamic> && img['isMain'] == true) {
          mainMap = img;
          break;
        }
      }
      final first = mainMap ?? rawImages.first;
      if (first is String) {
        extractedImage = first;
      } else if (first is Map) {
        extractedImage = (first['imageUrl'] ?? first['url'])?.toString();
      }
    } else if (json['image'] != null) {
      extractedImage = json['image'].toString();
    }

    return ReceivedBookingListing(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      listingId: (json['listingId'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Property').toString(),
      address1: json['address1']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      purpose: (json['purpose'] ?? 'rent').toString().toLowerCase(),
      status: json['status']?.toString(),
      saleStatus: json['saleStatus']?.toString(),
      isArchived: json['isArchived'] == true,
      isBooked: json['isBooked'] == true,
      isBoosted: json['isBoosted'] is bool ? json['isBoosted'] as bool : null,
      isActivelyBoosted: json['isActivelyBoosted'] is bool
          ? json['isActivelyBoosted'] as bool
          : null,
      boostExpiresAt: json['boostExpiresAt']?.toString(),
      rentPrice: json['rentPrice'],
      salePrice: json['salePrice'],
      currency: (json['currency'] ?? 'XAF').toString(),
      imageUrl: extractedImage,
      stayType: json['stayType']?.toString(),
    );
  }

  bool get hasActiveBoost => ListingUtils.isListingBoostActive(
        isActivelyBoosted: isActivelyBoosted,
        isBoosted: isBoosted,
        boostExpiresAt: boostExpiresAt,
      );

  String get displayAddress {
    final parts = [address1, city, state]
        .where((e) => e != null && e.trim().isNotEmpty)
        .cast<String>()
        .toList();
    return parts.isEmpty ? 'Location N/A' : parts.join(', ');
  }

  dynamic get displayPrice =>
      purpose == 'sale' ? (salePrice ?? rentPrice ?? 0) : (rentPrice ?? 0);
}

class ReceivedBookingTenant {
  final int? id;
  final String name;
  final String email;
  final String mobile;
  final String? profilePicUrl;

  const ReceivedBookingTenant({
    this.id,
    required this.name,
    required this.email,
    required this.mobile,
    this.profilePicUrl,
  });

  factory ReceivedBookingTenant.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ReceivedBookingTenant(
        name: 'Guest',
        email: '',
        mobile: '',
      );
    }
    return ReceivedBookingTenant(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      name: (json['name'] ?? 'Guest').toString(),
      email: (json['email'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      profilePicUrl: json['profilePicUrl']?.toString(),
    );
  }
}

class ReceivedBookingPayment {
  final String paymentId;
  final String paymentGateway;
  final String payerMobileNumber;
  final String status;
  final dynamic amount;

  const ReceivedBookingPayment({
    required this.paymentId,
    required this.paymentGateway,
    required this.payerMobileNumber,
    required this.status,
    this.amount,
  });

  factory ReceivedBookingPayment.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ReceivedBookingPayment(
        paymentId: 'N/A',
        paymentGateway: 'STRIPE',
        payerMobileNumber: '',
        status: 'pending',
      );
    }
    return ReceivedBookingPayment(
      paymentId: (json['paymentId'] ?? json['id'] ?? 'N/A').toString(),
      paymentGateway: (json['paymentGateway'] ?? 'Stripe').toString().toUpperCase(),
      payerMobileNumber: (json['payerMobileNumber'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString().toLowerCase(),
      amount: json['amount'],
    );
  }
}

class ReceivedBookingItem {
  final int? id;
  final String bookingId;
  final String status;
  final String createdAt;
  final String stayType;
  final String listingId;
  final ReceivedBookingListing listing;
  final ReceivedBookingTenant tenant;
  final ReceivedBookingPayment? payment;

  const ReceivedBookingItem({
    this.id,
    required this.bookingId,
    required this.status,
    required this.createdAt,
    required this.stayType,
    required this.listingId,
    required this.listing,
    required this.tenant,
    this.payment,
  });

  factory ReceivedBookingItem.fromJson(
    Map<String, dynamic> json, {
    required String defaultStayType,
  }) {
    final rawListing = json['listing'] ?? json['Property'];
    final listing = ReceivedBookingListing.fromJson(
      rawListing is Map<String, dynamic> ? rawListing : null,
    );

    final rawTenant = json['tenant'] ?? json['User'];
    final tenant = ReceivedBookingTenant.fromJson(
      rawTenant is Map<String, dynamic> ? rawTenant : null,
    );

    final rawPayment = json['payment'];
    final payment = rawPayment is Map<String, dynamic>
        ? ReceivedBookingPayment.fromJson(rawPayment)
        : null;

    final resolvedStayType =
        (json['stayType'] ?? listing.stayType ?? defaultStayType).toString();
    final fallbackListingId =
        (json['listingId'] ?? listing.listingId).toString();

    return ReceivedBookingItem(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      bookingId: (json['bookingId'] ?? json['id'] ?? '').toString(),
      status: (json['status'] ??
              (resolvedStayType == 'long_stay' ? 'pending' : 'confirmed'))
          .toString()
          .toLowerCase(),
      createdAt: (json['createdAt'] ?? '').toString(),
      stayType: resolvedStayType,
      listingId: fallbackListingId,
      listing: listing,
      tenant: tenant,
      payment: payment,
    );
  }

  ReceivedBookingItem copyWith({String? status}) {
    return ReceivedBookingItem(
      id: id,
      bookingId: bookingId,
      status: status ?? this.status,
      createdAt: createdAt,
      stayType: stayType,
      listingId: listingId,
      listing: listing,
      tenant: tenant,
      payment: payment,
    );
  }

  bool get isLongStay => stayType == 'long_stay';
  bool get isApprovedOrCompleted =>
      status == 'confirmed' || status == 'completed';
  bool get isRejectedOrCancelled =>
      status == 'cancelled' || status == 'rejected';

  DateTime? get createdDateTime => DateTime.tryParse(createdAt);

  bool matchesStay(BookingStayFilter filter) {
    switch (filter) {
      case BookingStayFilter.all:
        return true;
      case BookingStayFilter.shortStay:
        return stayType == 'short_stay';
      case BookingStayFilter.longStay:
        return stayType == 'long_stay';
    }
  }

  bool matchesPurpose(BookingPurposeFilter filter) {
    switch (filter) {
      case BookingPurposeFilter.all:
        return true;
      case BookingPurposeFilter.rent:
        return listing.purpose != 'sale';
      case BookingPurposeFilter.sale:
        return listing.purpose == 'sale';
    }
  }

  bool matchesState(BookingStateFilter filter) {
    final listingStatus = (listing.status ?? '').toLowerCase();
    switch (filter) {
      case BookingStateFilter.all:
        return true;
      case BookingStateFilter.active:
        return !listing.isArchived &&
            (listingStatus == 'approved' || isApprovedOrCompleted);
      case BookingStateFilter.pending:
        return status == 'pending' || listingStatus == 'pending';
      case BookingStateFilter.rejected:
        return isRejectedOrCancelled || listingStatus == 'rejected';
      case BookingStateFilter.archived:
        return listing.isArchived;
      case BookingStateFilter.boosted:
        return listing.hasActiveBoost;
    }
  }
}

class ReceivedSaleEnquiryItem {
  final int id;
  final String listingId;
  final String title;
  final String location;
  final String? imageUrl;
  final String buyerName;
  final String? buyerProfilePic;
  final String latestMessage;
  final String createdAt;
  final int unreadCount;
  final ReceivedBookingListing listing;

  const ReceivedSaleEnquiryItem({
    required this.id,
    required this.listingId,
    required this.title,
    required this.location,
    this.imageUrl,
    required this.buyerName,
    this.buyerProfilePic,
    required this.latestMessage,
    required this.createdAt,
    required this.unreadCount,
    required this.listing,
  });

  factory ReceivedSaleEnquiryItem.fromJson(Map<String, dynamic> json) {
    final rawListing = json['listing'] is Map<String, dynamic>
        ? json['listing'] as Map<String, dynamic>
        : <String, dynamic>{};
    final listing = ReceivedBookingListing.fromJson(rawListing);

    final rawBuyer = json['interlocutor'] is Map<String, dynamic>
        ? json['interlocutor'] as Map<String, dynamic>
        : (json['tenant'] is Map<String, dynamic>
            ? json['tenant'] as Map<String, dynamic>
            : <String, dynamic>{});

    final rawLatest = json['latestMessage'] is Map<String, dynamic>
        ? json['latestMessage'] as Map<String, dynamic>
        : null;

    final locationParts = [
      rawListing['city']?.toString(),
      rawListing['state']?.toString(),
      rawListing['country']?.toString(),
    ].where((e) => e != null && e.trim().isNotEmpty).cast<String>().toList();

    final latestMsg = rawLatest != null
        ? (rawLatest['content']?.toString().trim().isNotEmpty == true
            ? rawLatest['content'].toString()
            : 'Attachment sent')
        : 'Conversation opened';

    return ReceivedSaleEnquiryItem(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      listingId: (rawListing['listingId'] ?? json['listingId'] ?? '').toString(),
      title: (rawListing['title'] ?? 'Property').toString(),
      location: locationParts.join(', '),
      imageUrl: rawListing['image']?.toString() ?? listing.imageUrl,
      buyerName: (rawBuyer['name'] ?? 'Buyer').toString(),
      buyerProfilePic: rawBuyer['profilePicUrl']?.toString(),
      latestMessage: latestMsg,
      createdAt: (rawLatest?['createdAt'] ?? json['createdAt'] ?? '').toString(),
      unreadCount: json['unreadCount'] is int
          ? json['unreadCount'] as int
          : int.tryParse('${json['unreadCount']}') ?? 0,
      listing: listing,
    );
  }

  bool matchesState(BookingStateFilter filter) {
    final listingStatus = (listing.status ?? '').toLowerCase();
    switch (filter) {
      case BookingStateFilter.all:
        return true;
      case BookingStateFilter.active:
        return !listing.isArchived && listingStatus == 'approved';
      case BookingStateFilter.pending:
        return listingStatus == 'pending';
      case BookingStateFilter.rejected:
        return listingStatus == 'rejected';
      case BookingStateFilter.archived:
        return listing.isArchived;
      case BookingStateFilter.boosted:
        return listing.hasActiveBoost;
    }
  }
}
