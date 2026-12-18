class EnquiryCreatedModel {
  bool? success;
  String? message;
  EnquiryCreatedDataModel? data;

  EnquiryCreatedModel({this.success, this.message, this.data});

  EnquiryCreatedModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new EnquiryCreatedDataModel.fromJson(json['data']) : null;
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

class EnquiryCreatedDataModel {
  Enquiry? enquiry;
  Message? message;

  EnquiryCreatedDataModel({this.enquiry, this.message});

  EnquiryCreatedDataModel.fromJson(Map<String, dynamic> json) {
    enquiry =
    json['enquiry'] != null ? new Enquiry.fromJson(json['enquiry']) : null;
    message =
    json['message'] != null ? new Message.fromJson(json['message']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.enquiry != null) {
      data['enquiry'] = this.enquiry!.toJson();
    }
    if (this.message != null) {
      data['message'] = this.message!.toJson();
    }
    return data;
  }
}

class Enquiry {
  int? id;
  int? tenantId;
  int? landlordId;
  int? listingId;
  String? status;
  String? createdAt;
  String? updatedAt;

  Enquiry(
      {this.id,
        this.tenantId,
        this.landlordId,
        this.listingId,
        this.status,
        this.createdAt,
        this.updatedAt});

  Enquiry.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    tenantId = json['tenantId'];
    landlordId = json['landlordId'];
    listingId = json['listingId'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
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
    return data;
  }
}

class Message {
  int? id;
  int? enquiryId;
  int? senderId;
  String? content;
  String? attachmentUrl;
  String? attachmentType;
  bool? isRead;
  String? createdAt;

  Message(
      {this.id,
        this.enquiryId,
        this.senderId,
        this.content,
        this.attachmentUrl,
        this.attachmentType,
        this.isRead,
        this.createdAt});

  Message.fromJson(Map<String, dynamic> json) {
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
