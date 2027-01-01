enum TenantStayTypeFilter { longStay, shortStay }

enum TenantBookingStatusFilter {
  all,
  appliedPending,
  confirmed,
  completed,
  cancelled,
}

class GetTenantBookingModel {
  bool? success;
  String? message;
  GetTenantBookingDataModel? data;

  GetTenantBookingModel({this.success, this.message, this.data});

  GetTenantBookingModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new GetTenantBookingDataModel.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class GetTenantBookingDataModel {
  List<Items>? items;
  Pagination? pagination;

  GetTenantBookingDataModel({this.items, this.pagination});

  GetTenantBookingDataModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['rows'];
    if (rawItems is List) {
      items = <Items>[];
      for (final v in rawItems) {
        if (v is Map<String, dynamic>) {
          items!.add(Items.fromJson(v));
        }
      }
    }
    if (json['pagination'] != null &&
        json['pagination'] is Map<String, dynamic>) {
      pagination = Pagination.fromJson(json['pagination']);
    } else if (json['totalPages'] != null || json['currentPage'] != null) {
      final current = int.tryParse('${json['currentPage'] ?? 1}') ?? 1;
      final total = int.tryParse('${json['totalPages'] ?? 1}') ?? 1;
      pagination = Pagination(
        totalItems: int.tryParse('${json['totalItems'] ?? 0}'),
        totalPages: total,
        currentPage: current,
        hasNextPage: current < total,
        hasPrevPage: current > 1,
      );
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.items != null) {
      data['items'] = this.items!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    return data;
  }
}

class Items {
  int? id;
  String? bookingId;
  int? tenantId;
  int? landlordId;
  int? listingId;
  int? paymentId;
  String? status;
  String? stayType;
  String? amount;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  Listing? listing;
  Payment? payment;
  String? invoicePaymentId;
  int? enquiryId;

  Items(
      {this.id,
        this.bookingId,
        this.tenantId,
        this.landlordId,
        this.listingId,
        this.paymentId,
        this.status,
        this.stayType,
        this.amount,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.listing,
        this.payment,
        this.invoicePaymentId,
        this.enquiryId});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.tryParse('${json['id']}');
    bookingId = json['bookingId']?.toString();
    tenantId = json['tenantId'] is int
        ? json['tenantId']
        : int.tryParse('${json['tenantId']}');
    landlordId = json['landlordId'] is int
        ? json['landlordId']
        : int.tryParse('${json['landlordId']}');
    listingId = json['listingId'] is int
        ? json['listingId']
        : int.tryParse('${json['listingId']}');
    paymentId = json['paymentId'] is int
        ? json['paymentId']
        : int.tryParse('${json['paymentId']}');
    status = json['status']?.toString();
    amount = json['amount']?.toString();
    createdAt = json['createdAt']?.toString();
    updatedAt = json['updatedAt']?.toString();
    deletedAt = json['deletedAt'];
    final rawListing = json['listing'] ?? json['Property'];
    listing = rawListing is Map<String, dynamic>
        ? Listing.fromJson(rawListing)
        : null;
    payment = json['payment'] is Map<String, dynamic>
        ? Payment.fromJson(json['payment'])
        : null;
    stayType = json['stayType']?.toString() ?? listing?.stayType;
    invoicePaymentId =
        json['invoicePaymentId']?.toString() ?? payment?.paymentId;
    enquiryId = json['enquiryId'] is int
        ? json['enquiryId']
        : int.tryParse('${json['enquiryId']}');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['bookingId'] = this.bookingId;
    data['tenantId'] = this.tenantId;
    data['landlordId'] = this.landlordId;
    data['listingId'] = this.listingId;
    data['paymentId'] = this.paymentId;
    data['status'] = this.status;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    if (this.listing != null) {
      data['listing'] = this.listing!.toJson();
    }
    if (this.payment != null) {
      data['payment'] = this.payment!.toJson();
    }
    data['invoicePaymentId'] = this.invoicePaymentId;
    data['enquiryId'] = this.enquiryId;
    return data;
  }
}

class Listing {
  int? id;
  String? listingId;
  String? title;
  String? address1;
  String? city;
  String? state;
  String? rentPrice;
  String? rentPriceUnit;
  String? availableFrom;
  String? stayType;
  List<Images>? images;

  Listing(
      {this.id,
        this.listingId,
        this.title,
        this.address1,
        this.city,
        this.state,
        this.rentPrice,
        this.rentPriceUnit,
        this.availableFrom,
        this.stayType,
        this.images});

  Listing.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.tryParse('${json['id']}');
    listingId = json['listingId']?.toString();
    title = json['title']?.toString();
    address1 = json['address1']?.toString();
    city = json['city']?.toString();
    state = json['state']?.toString();
    rentPrice = json['rentPrice']?.toString();
    rentPriceUnit = json['rentPriceUnit']?.toString();
    availableFrom = json['availableFrom']?.toString();
    stayType = json['stayType']?.toString();
    if (json['images'] is List) {
      images = <Images>[];
      for (final v in json['images']) {
        if (v is Map<String, dynamic>) {
          images!.add(Images.fromJson(v));
        } else if (v is String) {
          images!.add(Images(imageUrl: v));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['listingId'] = this.listingId;
    data['title'] = this.title;
    data['address1'] = this.address1;
    data['city'] = this.city;
    data['state'] = this.state;
    data['rentPrice'] = this.rentPrice;
    data['rentPriceUnit'] = this.rentPriceUnit;
    data['availableFrom'] = this.availableFrom;
    data['stayType'] = this.stayType;
    if (this.images != null) {
      data['images'] = this.images!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Images {
  String? imageUrl;

  Images({this.imageUrl});

  Images.fromJson(Map<String, dynamic> json) {
    imageUrl = json['imageUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['imageUrl'] = this.imageUrl;
    return data;
  }
}

class Payment {
  String? paymentId;
  String? amount;
  String? currency;
  String? status;
  String? paymentGateway;

  Payment(
      {this.paymentId,
        this.amount,
        this.currency,
        this.status,
        this.paymentGateway});

  Payment.fromJson(Map<String, dynamic> json) {
    paymentId = json['paymentId']?.toString();
    amount = json['amount']?.toString();
    currency = json['currency']?.toString();
    status = json['status']?.toString();
    paymentGateway = json['paymentGateway']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['paymentId'] = this.paymentId;
    data['amount'] = this.amount;
    data['currency'] = this.currency;
    data['status'] = this.status;
    data['paymentGateway'] = this.paymentGateway;
    return data;
  }
}

class Pagination {
  int? totalItems;
  int? totalPages;
  int? currentPage;
  int? itemsPerPage;
  bool? hasNextPage;
  bool? hasPrevPage;

  Pagination(
      {this.totalItems,
        this.totalPages,
        this.currentPage,
        this.itemsPerPage,
        this.hasNextPage,
        this.hasPrevPage});

  Pagination.fromJson(Map<String, dynamic> json) {
    totalItems = json['totalItems'];
    totalPages = json['totalPages'];
    currentPage = json['currentPage'];
    itemsPerPage = json['itemsPerPage'];
    hasNextPage = json['hasNextPage'];
    hasPrevPage = json['hasPrevPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalItems'] = this.totalItems;
    data['totalPages'] = this.totalPages;
    data['currentPage'] = this.currentPage;
    data['itemsPerPage'] = this.itemsPerPage;
    data['hasNextPage'] = this.hasNextPage;
    data['hasPrevPage'] = this.hasPrevPage;
    return data;
  }
}
