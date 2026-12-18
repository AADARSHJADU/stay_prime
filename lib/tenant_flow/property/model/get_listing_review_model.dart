class GetListingReviewModel {
  bool? success;
  String? message;
  GetListingReviewDataModel? data;

  GetListingReviewModel({this.success, this.message, this.data});

  GetListingReviewModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new GetListingReviewDataModel.fromJson(json['data']) : null;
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

class GetListingReviewDataModel {
  List<GetListingReviewItems>? items;
  Pagination? pagination;
  int? reviewsCount;
  String? averageRating;

  GetListingReviewDataModel({this.items, this.pagination, this.reviewsCount, this.averageRating});

  GetListingReviewDataModel.fromJson(Map<String, dynamic> json) {
    if (json['items'] != null) {
      items = <GetListingReviewItems>[];
      json['items'].forEach((v) {
        items!.add(new GetListingReviewItems.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? new Pagination.fromJson(json['pagination'])
        : null;
    reviewsCount = json['reviewsCount'];
    averageRating = json['averageRating'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.items != null) {
      data['items'] = this.items!.map((v) => v.toJson()).toList();
    }
    if (this.pagination != null) {
      data['pagination'] = this.pagination!.toJson();
    }
    data['reviewsCount'] = this.reviewsCount;
    data['averageRating'] = this.averageRating;
    return data;
  }
}

class GetListingReviewItems {
  int? id;
  int? userId;
  int? listingId;
  String? rating;
  String? comment;
  // String? images;
  String? createdAt;
  String? updatedAt;
  User? user;

  GetListingReviewItems(
      {this.id,
        this.userId,
        this.listingId,
        this.rating,
        this.comment,
        // this.images,
        this.createdAt,
        this.updatedAt,
        this.user});

  GetListingReviewItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    listingId = json['listingId'];
    rating = json['rating'];
    comment = json['comment'];
    // images = json['images'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['userId'] = this.userId;
    data['listingId'] = this.listingId;
    data['rating'] = this.rating;
    data['comment'] = this.comment;
    // data['images'] = this.images;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? name;
  String? email;
  String? mobile;
  String? role;
  String? city;
  String? country;
  String? profilePicUrl;
  bool? isActive;
  String? isVerified;

  User(
      {this.id,
        this.name,
        this.email,
        this.mobile,
        this.role,
        this.city,
        this.country,
        this.profilePicUrl,
        this.isActive,
        this.isVerified});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    mobile = json['mobile'];
    role = json['role'];
    city = json['city'];
    country = json['country'];
    profilePicUrl = json['profilePicUrl'];
    isActive = json['isActive'];
    isVerified = json['isVerified'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['mobile'] = this.mobile;
    data['role'] = this.role;
    data['city'] = this.city;
    data['country'] = this.country;
    data['profilePicUrl'] = this.profilePicUrl;
    data['isActive'] = this.isActive;
    data['isVerified'] = this.isVerified;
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
