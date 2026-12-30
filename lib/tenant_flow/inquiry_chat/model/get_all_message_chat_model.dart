class GetAllMessageChatModel {
  bool? success;
  String? message;
  GetAllMessageChatDataModel? data;

  GetAllMessageChatModel({this.success, this.message, this.data});

  GetAllMessageChatModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new GetAllMessageChatDataModel.fromJson(json['data']) : null;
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

class GetAllMessageChatDataModel {
  String? status;
  List<Items>? items;
  Pagination? pagination;

  GetAllMessageChatDataModel({this.status, this.items, this.pagination});

  GetAllMessageChatDataModel.fromJson(Map<String, dynamic> json) {
    status = json['status']?.toString();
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
    data['status'] = this.status;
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
  int? enquiryId;
  int? senderId;
  String? content;
  String? attachmentUrl;
  String? attachmentType;
  bool? isRead;
  String? createdAt;
   String? attachment;

  Items(
      {this.id,
        this.enquiryId,
        this.senderId,
        this.content,
        this.attachmentUrl,
        this.attachmentType,
        this.isRead,
        this.createdAt, this.attachment});
  factory Items.fromJson(Map<String, dynamic> json) => Items(
    id: json['id'],
    enquiryId: _parseInt(json['enquiryId']),
    // enquiryId: json['enquiryId'],
    senderId: json['senderId'],
    content: json['content'],
    isRead: json['isRead'],
    createdAt: json['createdAt'],
    attachmentUrl: json['attachmentUrl'],
    attachmentType:json['attachmentType'] ,
    attachment: json['attachment'],   // 👈 API ke actual key name se badlo agar alag ho
  );
  // Items.fromJson(Map<String, dynamic> json) {
  //   id          = _parseInt(json['id']);
  //   enquiryId   = _parseInt(json['enquiryId']);
  //   senderId    = _parseInt(json['senderId']);
  //   content = json['content'];
  //   attachmentUrl = json['attachmentUrl'];
  //   attachmentType = json['attachmentType'];
  //   isRead = json['isRead'];
  //   createdAt = json['createdAt'];
  //   attachment: json['attachment'];
  // }
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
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
