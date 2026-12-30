class GetChatListModel {
  bool? success;
  String? message;
  GetChatListDataModel? data;

  GetChatListModel({this.success, this.message, this.data});

  GetChatListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new GetChatListDataModel.fromJson(json['data']) : null;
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

class GetChatListDataModel {
  List<Items>? items;
  Pagination? pagination;

  GetChatListDataModel({this.items, this.pagination});

  GetChatListDataModel.fromJson(Map<String, dynamic> json) {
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
  String? status;
  String? createdAt;
  String? updatedAt;
  Listing? listing;
  Interlocutor? interlocutor;
  LatestMessage? latestMessage;
  int? unreadCount;

  Items(
      {this.id,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.listing,
        this.interlocutor,
        this.latestMessage,
        this.unreadCount});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    listing =
    json['listing'] != null ? new Listing.fromJson(json['listing']) : null;
    interlocutor = json['interlocutor'] != null
        ? new Interlocutor.fromJson(json['interlocutor'])
        : null;
    latestMessage = json['latestMessage'] != null
        ? new LatestMessage.fromJson(json['latestMessage'])
        : null;
    unreadCount = json['unreadCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['status'] = this.status;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    if (this.listing != null) {
      data['listing'] = this.listing!.toJson();
    }
    if (this.interlocutor != null) {
      data['interlocutor'] = this.interlocutor!.toJson();
    }
    if (this.latestMessage != null) {
      data['latestMessage'] = this.latestMessage!.toJson();
    }
    data['unreadCount'] = this.unreadCount;
    return data;
  }
}

class Listing {
  int? id;
  String? listingId;
  String? title;
  String? image;
  String? purpose;
  double? salePrice;
  String? currency;
  String? city;
  String? state;
  String? country;
  String? listingCode;

  Listing({
    this.id,
    this.listingId,
    this.title,
    this.image,
    this.purpose,
    this.salePrice,
    this.currency,
    this.city,
    this.state,
    this.country,
    this.listingCode,
  });

  Listing.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    listingId = json['listingId'];
    title = json['title'];
    image = json['image'];
    purpose = json['purpose']?.toString();
    salePrice = json['salePrice'] != null
        ? double.tryParse(json['salePrice'].toString())
        : null;
    currency = json['currency']?.toString();
    city = json['city']?.toString();
    state = json['state']?.toString();
    country = json['country']?.toString();
    listingCode = json['listingCode']?.toString() ?? json['listingId']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['listingId'] = this.listingId;
    data['title'] = this.title;
    data['image'] = this.image;
    data['purpose'] = this.purpose;
    data['salePrice'] = this.salePrice;
    data['currency'] = this.currency;
    data['city'] = this.city;
    data['state'] = this.state;
    data['country'] = this.country;
    data['listingCode'] = this.listingCode;
    return data;
  }
}

class Interlocutor {
  int? id;
  String? name;
  String? profilePicUrl;

  Interlocutor({this.id, this.name, this.profilePicUrl});

  Interlocutor.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    profilePicUrl = json['profilePicUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['profilePicUrl'] = this.profilePicUrl;
    return data;
  }
}

class LatestMessage {
  int? id;
  String? content;
  String? attachmentType;
  String? createdAt;
  bool? isRead;
  int? senderId;

  LatestMessage(
      {this.id,
        this.content,
        this.attachmentType,
        this.createdAt,
        this.isRead,
        this.senderId});

  LatestMessage.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    content = json['content'];
    attachmentType = json['attachmentType'];
    createdAt = json['createdAt'];
    isRead = json['isRead'];
    senderId = json['senderId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['content'] = this.content;
    data['attachmentType'] = this.attachmentType;
    data['createdAt'] = this.createdAt;
    data['isRead'] = this.isRead;
    data['senderId'] = this.senderId;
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
