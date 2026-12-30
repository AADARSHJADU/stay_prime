import 'dart:convert';

class GetNotificationListModel {
  bool? success;
  String? message;
  Data? data;

  GetNotificationListModel({
    this.success,
    this.message,
    this.data,
  });

  GetNotificationListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];

    data = json['data'] != null
        ? Data.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['success'] = success;
    data['message'] = message;

    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }

    return data;
  }
}

class Data {
  List<GetNotificationListDataModel>? items;
  Pagination? pagination;

  Data({
    this.items,
    this.pagination,
  });

  Data.fromJson(Map<String, dynamic> json) {
    if (json['items'] is List) {
      items = <GetNotificationListDataModel>[];

      for (final v in (json['items'] as List)) {
        if (v is Map<String, dynamic>) {
          items!.add(GetNotificationListDataModel.fromJson(v));
        } else if (v is Map) {
          items!.add(
            GetNotificationListDataModel.fromJson(
              Map<String, dynamic>.from(v),
            ),
          );
        }
      }
    }

    pagination = json['pagination'] is Map
        ? Pagination.fromJson(
            Map<String, dynamic>.from(json['pagination'] as Map),
          )
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }

    if (pagination != null) {
      data['pagination'] = pagination!.toJson();
    }

    return data;
  }
}

class GetNotificationListDataModel {
  int? id;
  int? userId;
  String? title;
  String? message;
  String? type;
  bool? isRead;

  // Changed from String? to NotificationData?
  NotificationData? data;

  String? createdAt;
  String? updatedAt;

  GetNotificationListDataModel({
    this.id,
    this.userId,
    this.title,
    this.message,
    this.type,
    this.isRead,
    this.data,
    this.createdAt,
    this.updatedAt,
  });

  GetNotificationListDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int
        ? json['id'] as int
        : int.tryParse(json['id']?.toString() ?? '');
    userId = json['userId'] is int
        ? json['userId'] as int
        : int.tryParse(json['userId']?.toString() ?? '');
    title = json['title']?.toString();
    message = json['message']?.toString();
    type = json['type']?.toString();
    isRead = json['isRead'] is bool ? json['isRead'] as bool : null;

    data = _parseNotificationData(json['data']);

    createdAt = json['createdAt']?.toString();
    updatedAt = json['updatedAt']?.toString();
  }

  static NotificationData? _parseNotificationData(dynamic rawData) {
    if (rawData == null) return null;
    if (rawData is NotificationData) return rawData;
    if (rawData is Map<String, dynamic>) {
      return NotificationData.fromJson(rawData);
    }
    if (rawData is Map) {
      return NotificationData.fromJson(Map<String, dynamic>.from(rawData));
    }
    if (rawData is String) {
      final trimmed = rawData.trim();
      if (trimmed.isEmpty) return null;
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          return NotificationData.fromJson(decoded);
        }
        if (decoded is Map) {
          return NotificationData.fromJson(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    data['id'] = id;
    data['userId'] = userId;
    data['title'] = title;
    data['message'] = message;
    data['type'] = type;
    data['isRead'] = isRead;

    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }

    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;

    return data;
  }
}

class NotificationData {
  int? planId;
  String? type;
  String? bookingId;
  int? enquiryId;
  String? listingId;

  NotificationData({
    this.planId,
    this.type,
    this.bookingId,
    this.enquiryId,
    this.listingId,
  });

  NotificationData.fromJson(Map<String, dynamic> json) {
    planId = json['planId'] != null
        ? int.tryParse(json['planId'].toString())
        : null;
    type = json['type']?.toString();
    bookingId = json['bookingId']?.toString();
    enquiryId = json['enquiryId'] != null
        ? int.tryParse(json['enquiryId'].toString())
        : null;
    listingId = json['listingId']?.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'planId': planId,
      'type': type,
      'bookingId': bookingId,
      'enquiryId': enquiryId,
      'listingId': listingId,
    };
  }
}

class Pagination {
  int? totalItems;
  int? totalPages;
  int? currentPage;
  int? itemsPerPage;
  bool? hasNextPage;
  bool? hasPrevPage;

  Pagination({
    this.totalItems,
    this.totalPages,
    this.currentPage,
    this.itemsPerPage,
    this.hasNextPage,
    this.hasPrevPage,
  });

  Pagination.fromJson(Map<String, dynamic> json) {
    totalItems = json['totalItems'];
    totalPages = json['totalPages'];
    currentPage = json['currentPage'];
    itemsPerPage = json['itemsPerPage'];
    hasNextPage = json['hasNextPage'];
    hasPrevPage = json['hasPrevPage'];
  }

  Map<String, dynamic> toJson() {
    return {
      'totalItems': totalItems,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'itemsPerPage': itemsPerPage,
      'hasNextPage': hasNextPage,
      'hasPrevPage': hasPrevPage,
    };
  }
}
/*import 'dart:convert';

class GetNotificationListModel {
  bool? success;
  String? message;
  Data? data;

  GetNotificationListModel({this.success, this.message, this.data});

  GetNotificationListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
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

class Data {
  List<GetNotificationListDataModel>? items;
  Pagination? pagination;

  Data({this.items, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <GetNotificationListDataModel>[];
      json['items'].forEach((v) {
        items!.add(new GetNotificationListDataModel.fromJson(v));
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

class GetNotificationListDataModel {
  int? id;
  int? userId;
  String? title;
  String? message;
  String? type;
  bool? isRead;
  String? data;
  String? createdAt;
  String? updatedAt;

  GetNotificationListDataModel(
      {this.id,
        this.userId,
        this.title,
        this.message,
        this.type,
        this.isRead,
        this.data,
        this.createdAt,
        this.updatedAt});

  GetNotificationListDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    title = json['title'];
    message = json['message'];
    type = json['type'];
    isRead = json['isRead'];
    data = json['data'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['userId'] = this.userId;
    data['title'] = this.title;
    data['message'] = this.message;
    data['type'] = this.type;
    data['isRead'] = this.isRead;
    data['data'] = this.data;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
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
}*/
