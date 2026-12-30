class GetLandlordEnquiriesModel {
  bool? success;
  String? message;
  GetLandlordEnquiriesDataModel? data;

  GetLandlordEnquiriesModel({this.success, this.message, this.data});

  GetLandlordEnquiriesModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new GetLandlordEnquiriesDataModel.fromJson(json['data']) : null;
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

class GetLandlordEnquiriesDataModel {
  List<Items>? items;
  Pagination? pagination;

  GetLandlordEnquiriesDataModel({this.items, this.pagination});

  GetLandlordEnquiriesDataModel.fromJson(Map<String, dynamic> json) {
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
  int? tenantId;
  int? landlordId;
  int? listingId;
  String? status;
  String? createdAt;
  String? updatedAt;
  Listing? listing;
  Tenant? tenant;
  LatestMessage? latestMessage;

  Items(
      {this.id,
        this.tenantId,
        this.landlordId,
        this.listingId,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.listing,
        this.tenant,
        this.latestMessage});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    tenantId = json['tenantId'];
    landlordId = json['landlordId'];
    listingId = json['listingId'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    listing =
    json['listing'] != null ? new Listing.fromJson(json['listing']) : null;
    tenant =
    json['tenant'] != null ? new Tenant.fromJson(json['tenant']) : null;
    latestMessage = json['latestMessage'] != null
        ? new LatestMessage.fromJson(json['latestMessage'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['tenantId'] = this.tenantId;
    data['landlordId'] = this.landlordId;
    data['listingId'] = this.listingId;
    data['status'] = this.status;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    if (this.listing != null) {
      data['listing'] = this.listing!.toJson();
    }
    if (this.tenant != null) {
      data['tenant'] = this.tenant!.toJson();
    }
    if (this.latestMessage != null) {
      data['latestMessage'] = this.latestMessage!.toJson();
    }
    return data;
  }
}

class Listing {
  String? listingId;
  String? title;
  String? purpose;
  double? salePrice;
  String? currency;
  String? city;
  String? state;
  String? country;

  Listing({
    this.listingId,
    this.title,
    this.purpose,
    this.salePrice,
    this.currency,
    this.city,
    this.state,
    this.country,
  });

  Listing.fromJson(Map<String, dynamic> json) {
    listingId = json['listingId']?.toString() ?? json['id']?.toString();
    title = json['title'];
    purpose = json['purpose']?.toString();
    salePrice = json['salePrice'] != null
        ? double.tryParse(json['salePrice'].toString())
        : null;
    currency = json['currency']?.toString();
    city = json['city']?.toString();
    state = json['state']?.toString();
    country = json['country']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['listingId'] = this.listingId;
    data['title'] = this.title;
    data['purpose'] = this.purpose;
    data['salePrice'] = this.salePrice;
    data['currency'] = this.currency;
    data['city'] = this.city;
    data['state'] = this.state;
    data['country'] = this.country;
    return data;
  }
}

class Tenant {
  int? id;
  String? name;
  String? email;
  String? mobile;
  String? profilePicUrl;

  Tenant({this.id, this.name, this.email, this.mobile, this.profilePicUrl});

  Tenant.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    mobile = json['mobile'];
    profilePicUrl = json['profilePicUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['mobile'] = this.mobile;
    data['profilePicUrl'] = this.profilePicUrl;
    return data;
  }
}

class LatestMessage {
  int? id;
  int? enquiryId;
  int? senderId;
  String? content;
  String? attachmentUrl;
  String? attachmentType;
  bool? isRead;
  String? createdAt;

  LatestMessage(
      {this.id,
        this.enquiryId,
        this.senderId,
        this.content,
        this.attachmentUrl,
        this.attachmentType,
        this.isRead,
        this.createdAt});

  LatestMessage.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    enquiryId = json['enquiryId'];
    senderId = json['senderId'];
    content = json['content'];
    attachmentUrl = json['attachmentUrl'];
    attachmentType = json['attachmentType'];
    isRead = json['isRead'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['enquiryId'] = this.enquiryId;
    data['senderId'] = this.senderId;
    data['content'] = this.content;
    data['attachmentUrl'] = this.attachmentUrl;
    data['attachmentType'] = this.attachmentType;
    data['isRead'] = this.isRead;
    data['createdAt'] = this.createdAt;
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
