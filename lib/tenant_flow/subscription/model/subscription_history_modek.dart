import 'package:stay_prime/tenant_flow/subscription/model/active_boost_model.dart';

class GetSubscriptionHistoryModel {
  bool? success;
  String? message;
  Data? data;

  GetSubscriptionHistoryModel({this.success, this.message, this.data});

  GetSubscriptionHistoryModel.fromJson(Map<String, dynamic> json) {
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
  List<GetSubscriptionHistoryDataModel>? items;
  Pagination? pagination;

  Data({this.items, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <GetSubscriptionHistoryDataModel>[];
      json['items'].forEach((v) {
        items!.add(new GetSubscriptionHistoryDataModel.fromJson(v));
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

class GetSubscriptionHistoryDataModel {
  int? id;
  int? userId;
  int? planId;
  int? listingId;
  String? startDate;
  String? endDate;
  String? status;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  Plan? plan;
  Transaction? transaction;
  BoostedListingSummary? listing;

  GetSubscriptionHistoryDataModel(
      {this.id,
        this.userId,
        this.planId,
        this.listingId,
        this.startDate,
        this.endDate,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.plan,
        this.transaction,
        this.listing});

  GetSubscriptionHistoryDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    planId = json['planId'];
    listingId = int.tryParse(json['listingId']?.toString() ?? '');
    startDate = json['startDate'];
    endDate = json['endDate'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt']?.toString();
    plan = json['plan'] != null ? new Plan.fromJson(json['plan']) : null;
    transaction = json['transaction'] != null
        ? new Transaction.fromJson(json['transaction'])
        : null;
    listing = json['listing'] != null
        ? BoostedListingSummary.fromJson(json['listing'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['userId'] = this.userId;
    data['planId'] = this.planId;
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    data['status'] = this.status;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    if (this.plan != null) {
      data['plan'] = this.plan!.toJson();
    }
    if (this.transaction != null) {
      data['transaction'] = this.transaction!.toJson();
    }
    return data;
  }
}

class Plan {
  int? id;
  String? name;
  String? description;
  String? price;
  int? durationDays;
  String? userType;
  bool? isActive;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;

  Plan(
      {this.id,
        this.name,
        this.description,
        this.price,
        this.durationDays,
        this.userType,
        this.isActive,
        this.createdAt,
        this.updatedAt,
        this.deletedAt});

  Plan.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    price = json['price'];
    durationDays = json['durationDays'];
    userType = json['userType'];
    isActive = json['isActive'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    data['price'] = this.price;
    data['durationDays'] = this.durationDays;
    data['userType'] = this.userType;
    data['isActive'] = this.isActive;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    return data;
  }
}

class Transaction {
  int? id;
  int? userId;
  int? planId;
  int? userSubscriptionId;
  String? amount;
  String? currency;
  String? paymentMethod;
  String? transactionId;
  String? paymentStatus;
  String? paymentDate;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;

  Transaction(
      {this.id,
        this.userId,
        this.planId,
        this.userSubscriptionId,
        this.amount,
        this.currency,
        this.paymentMethod,
        this.transactionId,
        this.paymentStatus,
        this.paymentDate,
        this.createdAt,
        this.updatedAt,
        this.deletedAt});

  Transaction.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    planId = json['planId'];
    userSubscriptionId = json['userSubscriptionId'];
    amount = json['amount'];
    currency = json['currency'];
    paymentMethod = json['paymentMethod'];
    transactionId = json['transactionId'];
    paymentStatus = json['paymentStatus'];
    paymentDate = json['paymentDate'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['userId'] = this.userId;
    data['planId'] = this.planId;
    data['userSubscriptionId'] = this.userSubscriptionId;
    data['amount'] = this.amount;
    data['currency'] = this.currency;
    data['paymentMethod'] = this.paymentMethod;
    data['transactionId'] = this.transactionId;
    data['paymentStatus'] = this.paymentStatus;
    data['paymentDate'] = this.paymentDate;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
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
