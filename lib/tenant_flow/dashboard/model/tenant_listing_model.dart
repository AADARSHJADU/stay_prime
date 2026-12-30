import 'package:stay_prime/utils/listing_utils.dart';

// import 'package:stay_prime/utils/listing_utils.dart';

// class TenantListingModel {
//   bool? success;
//   String? message;
//   TenantListingDataModel? data;
//
//   TenantListingModel({this.success, this.message, this.data});
//
//   TenantListingModel.fromJson(Map<String, dynamic> json) {
//     success = json['success'];
//     message = json['message'];
//     data = json['data'] != null ? new TenantListingDataModel.fromJson(json['data']) : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['success'] = this.success;
//     data['message'] = this.message;
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     return data;
//   }
// }
//
// class TenantListingDataModel {
//   List<Items>? items;
//   Pagination? pagination;
//
//   TenantListingDataModel({this.items, this.pagination});
//
//   TenantListingDataModel.fromJson(Map<String, dynamic> json) {
//     if (json['items'] != null) {
//       items = <Items>[];
//       json['items'].forEach((v) {
//         items!.add(new Items.fromJson(v));
//       });
//     }
//     pagination = json['pagination'] != null
//         ? new Pagination.fromJson(json['pagination'])
//         : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.items != null) {
//       data['items'] = this.items!.map((v) => v.toJson()).toList();
//     }
//     if (this.pagination != null) {
//       data['pagination'] = this.pagination!.toJson();
//     }
//     return data;
//   }
// }
//
// class Items {
//   int? id;
//   String? listingId;
//   int? userId;
//   int? propertyTypeId;
//   int? listingTypeId;
//   String? title;
//   String? about;
//   String? address1;
//   String? latitude1;
//   String? longitude1;
//   String? address2;
//   String? latitude2;
//   String? longitude2;
//   String? city;
//   String? state;
//   String? pincode;
//   String? country;
//   String? roomDetails;
//   int? bathrooms;
//   String? furnishingStatus;
//   String? propertyArea;
//   String? propertyUnit;
//   String? rentPrice;
//   String? rentPriceUnit;
//   String? securityDeposit;
//   String? availableFrom;
//   String? amenityIds;
//   String? status;
//   int? approvedBy;
//   String? approvedAt;
//   Null? rejectedBy;
//   Null? rejectedAt;
//   Null? rejectionReason;
//   int? reviewsCount;
//   int? viewsCount;
//   int? favCount;
//   int? enquiriesCount;
//   bool? isActive;
//   bool? isArchived;
//   bool? isFeatured;
//   bool? isTrending;
//   String? createdAt;
//   String? updatedAt;
//   Null? deletedAt;
//   List<Images>? images;
//   ListingType? listingType;
//   ListingType? propertyType;
//
//   Items(
//       {this.id,
//         this.listingId,
//         this.userId,
//         this.propertyTypeId,
//         this.listingTypeId,
//         this.title,
//         this.about,
//         this.address1,
//         this.latitude1,
//         this.longitude1,
//         this.address2,
//         this.latitude2,
//         this.longitude2,
//         this.city,
//         this.state,
//         this.pincode,
//         this.country,
//         this.roomDetails,
//         this.bathrooms,
//         this.furnishingStatus,
//         this.propertyArea,
//         this.propertyUnit,
//         this.rentPrice,
//         this.rentPriceUnit,
//         this.securityDeposit,
//         this.availableFrom,
//         this.amenityIds,
//         this.status,
//         this.approvedBy,
//         this.approvedAt,
//         this.rejectedBy,
//         this.rejectedAt,
//         this.rejectionReason,
//         this.reviewsCount,
//         this.viewsCount,
//         this.favCount,
//         this.enquiriesCount,
//         this.isActive,
//         this.isArchived,
//         this.isFeatured,
//         this.isTrending,
//         this.createdAt,
//         this.updatedAt,
//         this.deletedAt,
//         this.images,
//         this.listingType,
//         this.propertyType});
//
//   Items.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     listingId = json['listingId'];
//     userId = json['userId'];
//     propertyTypeId = json['propertyTypeId'];
//     listingTypeId = json['listingTypeId'];
//     title = json['title'];
//     about = json['about'];
//     address1 = json['address1'];
//     latitude1 = json['latitude1'];
//     longitude1 = json['longitude1'];
//     address2 = json['address2'];
//     latitude2 = json['latitude2'];
//     longitude2 = json['longitude2'];
//     city = json['city'];
//     state = json['state'];
//     pincode = json['pincode'];
//     country = json['country'];
//     roomDetails = json['roomDetails'];
//     bathrooms = json['bathrooms'];
//     furnishingStatus = json['furnishingStatus'];
//     propertyArea = json['propertyArea'];
//     propertyUnit = json['propertyUnit'];
//     rentPrice = json['rentPrice'];
//     rentPriceUnit = json['rentPriceUnit'];
//     securityDeposit = json['securityDeposit'];
//     availableFrom = json['availableFrom'];
//     amenityIds = json['amenityIds'];
//     status = json['status'];
//     approvedBy = json['approvedBy'];
//     approvedAt = json['approvedAt'];
//     rejectedBy = json['rejectedBy'];
//     rejectedAt = json['rejectedAt'];
//     rejectionReason = json['rejectionReason'];
//     reviewsCount = json['reviewsCount'];
//     viewsCount = json['viewsCount'];
//     favCount = json['favCount'];
//     enquiriesCount = json['enquiriesCount'];
//     isActive = json['isActive'];
//     isArchived = json['isArchived'];
//     isFeatured = json['isFeatured'];
//     isTrending = json['isTrending'];
//     createdAt = json['createdAt'];
//     updatedAt = json['updatedAt'];
//     deletedAt = json['deletedAt'];
//     if (json['images'] != null) {
//       images = <Images>[];
//       json['images'].forEach((v) {
//         images!.add(new Images.fromJson(v));
//       });
//     }
//     listingType = json['listingType'] != null
//         ? new ListingType.fromJson(json['listingType'])
//         : null;
//     propertyType = json['propertyType'] != null
//         ? new ListingType.fromJson(json['propertyType'])
//         : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['listingId'] = this.listingId;
//     data['userId'] = this.userId;
//     data['propertyTypeId'] = this.propertyTypeId;
//     data['listingTypeId'] = this.listingTypeId;
//     data['title'] = this.title;
//     data['about'] = this.about;
//     data['address1'] = this.address1;
//     data['latitude1'] = this.latitude1;
//     data['longitude1'] = this.longitude1;
//     data['address2'] = this.address2;
//     data['latitude2'] = this.latitude2;
//     data['longitude2'] = this.longitude2;
//     data['city'] = this.city;
//     data['state'] = this.state;
//     data['pincode'] = this.pincode;
//     data['country'] = this.country;
//     data['roomDetails'] = this.roomDetails;
//     data['bathrooms'] = this.bathrooms;
//     data['furnishingStatus'] = this.furnishingStatus;
//     data['propertyArea'] = this.propertyArea;
//     data['propertyUnit'] = this.propertyUnit;
//     data['rentPrice'] = this.rentPrice;
//     data['rentPriceUnit'] = this.rentPriceUnit;
//     data['securityDeposit'] = this.securityDeposit;
//     data['availableFrom'] = this.availableFrom;
//     data['amenityIds'] = this.amenityIds;
//     data['status'] = this.status;
//     data['approvedBy'] = this.approvedBy;
//     data['approvedAt'] = this.approvedAt;
//     data['rejectedBy'] = this.rejectedBy;
//     data['rejectedAt'] = this.rejectedAt;
//     data['rejectionReason'] = this.rejectionReason;
//     data['reviewsCount'] = this.reviewsCount;
//     data['viewsCount'] = this.viewsCount;
//     data['favCount'] = this.favCount;
//     data['enquiriesCount'] = this.enquiriesCount;
//     data['isActive'] = this.isActive;
//     data['isArchived'] = this.isArchived;
//     data['isFeatured'] = this.isFeatured;
//     data['isTrending'] = this.isTrending;
//     data['createdAt'] = this.createdAt;
//     data['updatedAt'] = this.updatedAt;
//     data['deletedAt'] = this.deletedAt;
//     if (this.images != null) {
//       data['images'] = this.images!.map((v) => v.toJson()).toList();
//     }
//     if (this.listingType != null) {
//       data['listingType'] = this.listingType!.toJson();
//     }
//     if (this.propertyType != null) {
//       data['propertyType'] = this.propertyType!.toJson();
//     }
//     return data;
//   }
// }
//
// class Images {
//   int? id;
//   String? imageUrl;
//   int? sortOrder;
//   bool? isMain;
//
//   Images({this.id, this.imageUrl, this.sortOrder, this.isMain});
//
//   Images.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     imageUrl = json['imageUrl'];
//     sortOrder = json['sortOrder'];
//     isMain = json['isMain'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['imageUrl'] = this.imageUrl;
//     data['sortOrder'] = this.sortOrder;
//     data['isMain'] = this.isMain;
//     return data;
//   }
// }
//
// class ListingType {
//   int? id;
//   String? name;
//   String? icon;
//
//   ListingType({this.id, this.name, this.icon});
//
//   ListingType.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     name = json['name'];
//     icon = json['icon'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['name'] = this.name;
//     data['icon'] = this.icon;
//     return data;
//   }
// }
//
// class Pagination {
//   int? totalItems;
//   int? totalPages;
//   int? currentPage;
//   int? itemsPerPage;
//   bool? hasNextPage;
//   bool? hasPrevPage;
//
//   Pagination(
//       {this.totalItems,
//         this.totalPages,
//         this.currentPage,
//         this.itemsPerPage,
//         this.hasNextPage,
//         this.hasPrevPage});
//
//   Pagination.fromJson(Map<String, dynamic> json) {
//     totalItems = json['totalItems'];
//     totalPages = json['totalPages'];
//     currentPage = json['currentPage'];
//     itemsPerPage = json['itemsPerPage'];
//     hasNextPage = json['hasNextPage'];
//     hasPrevPage = json['hasPrevPage'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['totalItems'] = this.totalItems;
//     data['totalPages'] = this.totalPages;
//     data['currentPage'] = this.currentPage;
//     data['itemsPerPage'] = this.itemsPerPage;
//     data['hasNextPage'] = this.hasNextPage;
//     data['hasPrevPage'] = this.hasPrevPage;
//     return data;
//   }
// }

class TenantListingModel {
  bool? success;
  String? message;
  TenantListingDataModel? data;

  TenantListingModel({this.success, this.message, this.data});

  TenantListingModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new TenantListingDataModel.fromJson(json['data']) : null;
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

class TenantListingDataModel {
  List<Items>? items;
  Pagination? pagination;

  TenantListingDataModel({this.items, this.pagination});

  TenantListingDataModel.fromJson(Map<String, dynamic> json) {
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
  String? listingId;
  int? userId;
  int? propertyTypeId;
  int? listingTypeId;
  String? title;
  String? about;
  String? address1;
  String? latitude1;
  String? longitude1;
  String? address2;
  String? latitude2;
  String? longitude2;
  String? city;
  String? state;
  String? pincode;
  String? country;
  String? roomDetails;
  int? bathrooms;
  String? furnishingStatus;
  String? propertyArea;
  String? propertyUnit;
  String? rentPrice;
  String? rentPriceUnit;
  String? securityDeposit;
  String? availableFrom;
  // String? amenityIds;
  // List<int>? amenityIds;
  String? status;
  // int? approvedBy;
  // String? approvedAt;
  // Null? rejectedBy;
  // Null? rejectedAt;
  // Null? rejectionReason;
  int? reviewsCount;
  String? averageRating;
  int? viewsCount;
  int? favCount;
  int? enquiriesCount;
  bool? isActive;
  bool? isArchived;
  bool? isFeatured;
  bool? isTrending;
  String? purpose;
  String? salePrice;
  String? currency;
  String? saleStatus;
  String? sellerType;
  int? bedrooms;
  String? landUseType;
  String? roadAccess;
  List<String>? utilities;
  String? titleSurveyInfo;
  String? videoUrl;
  bool? isBoosted;
  bool? isActivelyBoosted;
  String? boostStartedAt;
  String? boostExpiresAt;
  int? boostPlanId;
  BoostPlanInfo? boostPlan;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  List<Images>? images;
  ListingType? listingType;
  ListingType? propertyType;
  Owner? owner;

  Items(
      {this.id,
        this.listingId,
        this.userId,
        this.propertyTypeId,
        this.listingTypeId,
        this.title,
        this.about,
        this.address1,
        this.latitude1,
        this.longitude1,
        this.address2,
        this.latitude2,
        this.longitude2,
        this.city,
        this.state,
        this.pincode,
        this.country,
        this.roomDetails,
        this.bathrooms,
        this.furnishingStatus,
        this.propertyArea,
        this.propertyUnit,
        this.rentPrice,
        this.rentPriceUnit,
        this.securityDeposit,
        this.availableFrom,
        // this.amenityIds,
        this.status,
        // this.approvedBy,
        // this.approvedAt,
        // this.rejectedBy,
        // this.rejectedAt,
        // this.rejectionReason,
        this.reviewsCount,
        this.averageRating,
        this.viewsCount,
        this.favCount,
        this.enquiriesCount,
        this.isActive,
        this.isArchived,
        this.isFeatured,
        this.isTrending,
        this.purpose,
        this.salePrice,
        this.currency,
        this.saleStatus,
        this.sellerType,
        this.bedrooms,
        this.landUseType,
        this.roadAccess,
        this.utilities,
        this.titleSurveyInfo,
        this.videoUrl,
        this.isBoosted,
        this.isActivelyBoosted,
        this.boostStartedAt,
        this.boostExpiresAt,
        this.boostPlanId,
        this.boostPlan,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.images,
        this.listingType,
        this.propertyType,
        this.owner});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    listingId = json['listingId'];
    userId = json['userId'];
    propertyTypeId = json['propertyTypeId'];
    listingTypeId = json['listingTypeId'];
    title = json['title'];
    about = json['about'];
    address1 = json['address1'];
    latitude1 = json['latitude1'];
    longitude1 = json['longitude1'];
    address2 = json['address2'];
    latitude2 = json['latitude2'];
    longitude2 = json['longitude2'];
    city = json['city'];
    state = json['state'];
    pincode = json['pincode'];
    country = json['country'];
    roomDetails = json['roomDetails'];
    bathrooms = json['bathrooms'];
    furnishingStatus = json['furnishingStatus'];
    propertyArea = json['propertyArea'];
    propertyUnit = json['propertyUnit'];
    rentPrice = json['rentPrice'];
    rentPriceUnit = json['rentPriceUnit'];
    securityDeposit = json['securityDeposit'];
    availableFrom = json['availableFrom'];
    // amenityIds = json['amenityIds'];
    // amenityIds = json['amenityIds'] != null
    //     ? List<int>.from(json['amenityIds'])
    //     : [];
    status = json['status'];
    // approvedBy = json['approvedBy'];
    // approvedAt = json['approvedAt'];
    // rejectedBy = json['rejectedBy'];
    // rejectedAt = json['rejectedAt'];
    // rejectionReason = json['rejectionReason'];
    reviewsCount = json['reviewsCount'];
    averageRating = json['averageRating'];
    viewsCount = json['viewsCount'];
    favCount = json['favCount'];
    enquiriesCount = json['enquiriesCount'];
    isActive = json['isActive'];
    isArchived = json['isArchived'];
    isFeatured = json['isFeatured'];
    isTrending = json['isTrending'];
    purpose = json['purpose']?.toString();
    salePrice = json['salePrice']?.toString();
    currency = json['currency']?.toString();
    saleStatus = json['saleStatus']?.toString();
    sellerType = json['sellerType']?.toString();
    bedrooms = int.tryParse(json['bedrooms']?.toString() ?? '');
    landUseType = json['landUseType']?.toString();
    roadAccess = json['roadAccess']?.toString();
    utilities = ListingUtils.parseStringList(json['utilities']);
    titleSurveyInfo = json['titleSurveyInfo']?.toString();
    videoUrl = json['videoUrl']?.toString();
    isBoosted = json['isBoosted'];
    isActivelyBoosted = json['isActivelyBoosted'];
    boostStartedAt = json['boostStartedAt']?.toString();
    boostExpiresAt = json['boostExpiresAt']?.toString();
    boostPlanId = int.tryParse(json['boostPlanId']?.toString() ?? '');
    boostPlan = json['boostPlan'] != null ? BoostPlanInfo.fromJson(json['boostPlan']) : null;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    deletedAt = json['deletedAt']?.toString();
    if (json['images'] != null) {
      images = <Images>[];
      json['images'].forEach((v) {
        images!.add(new Images.fromJson(v));
      });
    }
    listingType = json['listingType'] != null
        ? new ListingType.fromJson(json['listingType'])
        : null;
    propertyType = json['propertyType'] != null
        ? new ListingType.fromJson(json['propertyType'])
        : null;
    owner = json['owner'] != null ? new Owner.fromJson(json['owner']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['listingId'] = this.listingId;
    data['userId'] = this.userId;
    data['propertyTypeId'] = this.propertyTypeId;
    data['listingTypeId'] = this.listingTypeId;
    data['title'] = this.title;
    data['about'] = this.about;
    data['address1'] = this.address1;
    data['latitude1'] = this.latitude1;
    data['longitude1'] = this.longitude1;
    data['address2'] = this.address2;
    data['latitude2'] = this.latitude2;
    data['longitude2'] = this.longitude2;
    data['city'] = this.city;
    data['state'] = this.state;
    data['pincode'] = this.pincode;
    data['country'] = this.country;
    data['roomDetails'] = this.roomDetails;
    data['bathrooms'] = this.bathrooms;
    data['furnishingStatus'] = this.furnishingStatus;
    data['propertyArea'] = this.propertyArea;
    data['propertyUnit'] = this.propertyUnit;
    data['rentPrice'] = this.rentPrice;
    data['rentPriceUnit'] = this.rentPriceUnit;
    data['securityDeposit'] = this.securityDeposit;
    data['availableFrom'] = this.availableFrom;
    // data['amenityIds'] = this.amenityIds;
    // data['amenityIds'] = amenityIds;
    data['status'] = this.status;

    // data['approvedBy'] = this.approvedBy;
    // data['approvedAt'] = this.approvedAt;
    // data['rejectedBy'] = this.rejectedBy;
    // data['rejectedAt'] = this.rejectedAt;
    // data['rejectionReason'] = this.rejectionReason;
    data['reviewsCount'] = this.reviewsCount;
    data['averageRating'] = this.averageRating;
    data['viewsCount'] = this.viewsCount;
    data['favCount'] = this.favCount;
    data['enquiriesCount'] = this.enquiriesCount;
    data['isActive'] = this.isActive;
    data['isArchived'] = this.isArchived;
    data['isFeatured'] = this.isFeatured;
    data['isTrending'] = this.isTrending;
    data['purpose'] = this.purpose;
    data['salePrice'] = this.salePrice;
    data['currency'] = this.currency;
    data['saleStatus'] = this.saleStatus;
    data['sellerType'] = this.sellerType;
    data['bedrooms'] = this.bedrooms;
    data['landUseType'] = this.landUseType;
    data['roadAccess'] = this.roadAccess;
    data['utilities'] = this.utilities;
    data['titleSurveyInfo'] = this.titleSurveyInfo;
    data['videoUrl'] = this.videoUrl;
    data['isBoosted'] = this.isBoosted;
    data['isActivelyBoosted'] = this.isActivelyBoosted;
    data['boostStartedAt'] = this.boostStartedAt;
    data['boostExpiresAt'] = this.boostExpiresAt;
    data['boostPlanId'] = this.boostPlanId;
    if (this.boostPlan != null) {
      data['boostPlan'] = this.boostPlan!.toJson();
    }
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['deletedAt'] = this.deletedAt;
    if (this.images != null) {
      data['images'] = this.images!.map((v) => v.toJson()).toList();
    }
    if (this.listingType != null) {
      data['listingType'] = this.listingType!.toJson();
    }
    if (this.propertyType != null) {
      data['propertyType'] = this.propertyType!.toJson();
    }
    if (this.owner != null) {
      data['owner'] = this.owner!.toJson();
    }
    return data;
  }
}

class Images {
  int? id;
  String? imageUrl;
  int? sortOrder;
  bool? isMain;

  Images({this.id, this.imageUrl, this.sortOrder, this.isMain});

  Images.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    imageUrl = json['imageUrl'];
    sortOrder = json['sortOrder'];
    isMain = json['isMain'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['imageUrl'] = this.imageUrl;
    data['sortOrder'] = this.sortOrder;
    data['isMain'] = this.isMain;
    return data;
  }
}

class ListingType {
  int? id;
  String? name;
  String? icon;

  ListingType({this.id, this.name, this.icon});

  ListingType.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    icon = json['icon'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['icon'] = this.icon;
    return data;
  }
}

class Owner {
  int? id;
  String? name;
  String? profilePicUrl;

  Owner({this.id, this.name, this.profilePicUrl});

  Owner.fromJson(Map<String, dynamic> json) {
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
