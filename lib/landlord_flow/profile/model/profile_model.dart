class ProfileModel {
  bool? success;
  String? message;
  Data? data;

  ProfileModel({this.success, this.message, this.data});

  ProfileModel.fromJson(Map<String, dynamic> json) {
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
  int? id;
  String? name;
  String? email;
  String? mobile;
  String? role;
  String? address;
  String? city;
  String? postcode;
  String? country;
  bool? isActive;
  String? isVerified;
  String? profilePicUrl;
  String? lastLogin;
  String? createdAt;
  String? updatedAt;
  bool? hasActiveSubscription;

  Data(
      {this.id,
        this.name,
        this.email,
        this.mobile,
        this.role,
        this.address,
        this.city,
        this.postcode,
        this.country,
        this.isActive,
        this.isVerified,
        this.profilePicUrl,
        this.lastLogin,
        this.createdAt,
        this.updatedAt,
        this.hasActiveSubscription,

      });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    mobile = json['mobile'];
    role = json['role'];
    address = json['address'];
    city = json['city'];
    postcode = json['postcode'];
    country = json['country'];
    isActive = json['isActive'];
    isVerified = json['isVerified'];
    profilePicUrl = json['profilePicUrl'];
    lastLogin = json['lastLogin'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    hasActiveSubscription = json['hasActiveSubscription'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['mobile'] = this.mobile;
    data['role'] = this.role;
    data['address'] = this.address;
    data['city'] = this.city;
    data['postcode'] = this.postcode;
    data['country'] = this.country;
    data['isActive'] = this.isActive;
    data['isVerified'] = this.isVerified;
    data['profilePicUrl'] = this.profilePicUrl;
    data['lastLogin'] = this.lastLogin;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['hasActiveSubscription'] = this.hasActiveSubscription;
    return data;
  }
}
