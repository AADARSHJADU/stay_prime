class GetSubscriptionsPlanModel {
  bool? success;
  String? message;
  GetSubscriptionsPlanDataModel? data;

  GetSubscriptionsPlanModel({this.success, this.message, this.data});

  GetSubscriptionsPlanModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new GetSubscriptionsPlanDataModel.fromJson(json['data']) : null;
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

class GetSubscriptionsPlanDataModel {
  List<GetSubscriptionsPlanItems>? items;
  Pagination? pagination;

  GetSubscriptionsPlanDataModel({this.items, this.pagination});

  GetSubscriptionsPlanDataModel.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <GetSubscriptionsPlanItems>[];
      json['items'].forEach((v) {
        items!.add(new GetSubscriptionsPlanItems.fromJson(v));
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

class GetSubscriptionsPlanItems {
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

  GetSubscriptionsPlanItems(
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

  GetSubscriptionsPlanItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    price = json['price'];
    durationDays = json['durationDays'];
    userType = json['userType'];
    isActive = json['isActive'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt'];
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
