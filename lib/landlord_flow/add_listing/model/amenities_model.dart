class AmenitiesModel {
  bool? success;
  String? message;
  List<AmenitiesDataModel>? data;

  AmenitiesModel({this.success, this.message, this.data});

  AmenitiesModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <AmenitiesDataModel>[];
      json['data'].forEach((v) {
        data!.add(new AmenitiesDataModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AmenitiesDataModel {
  int? id;
  String? name;
  String? icon;
  String? createdAt;
  String? updatedAt;

  AmenitiesDataModel({this.id, this.name, this.icon, this.createdAt, this.updatedAt});

  AmenitiesDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    icon = json['icon'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['icon'] = this.icon;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
