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
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(new Items.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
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
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;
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
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.listing,
        this.payment,
        this.invoicePaymentId,
        this.enquiryId});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    bookingId = json['bookingId'];
    tenantId = json['tenantId'];
    landlordId = json['landlordId'];
    listingId = json['listingId'];
    paymentId = json['paymentId'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
    listing =
    json['listing'] != null ? new Listing.fromJson(json['listing']) : null;
    payment =
    json['payment'] != null ? new Payment.fromJson(json['payment']) : null;
    invoicePaymentId = json['invoicePaymentId'];
    enquiryId = json['enquiryId'];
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
    id = json['id'];
    listingId = json['listingId'];
    title = json['title'];
    address1 = json['address1'];
    city = json['city'];
    state = json['state'];
    rentPrice = json['rentPrice'];
    rentPriceUnit = json['rentPriceUnit'];
    availableFrom = json['availableFrom'];
    stayType = json['stayType'];
    if (json['images'] != null) {
      images = <Images>[];
      json['images'].forEach((v) {
        images!.add(new Images.fromJson(v));
      });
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
    paymentId = json['paymentId'];
    amount = json['amount'];
    currency = json['currency'];
    status = json['status'];
    paymentGateway = json['paymentGateway'];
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
