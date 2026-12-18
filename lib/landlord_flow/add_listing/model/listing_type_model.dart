class ListingTypeModel {
  bool? success;
  String? message;
  List<ListingTypeDataModel>? data;

  ListingTypeModel({this.success, this.message, this.data});

  ListingTypeModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <ListingTypeDataModel>[];
      json['data'].forEach((v) {
        data!.add(new ListingTypeDataModel.fromJson(v));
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

class ListingTypeDataModel {
  int? id;
  String? name;
  String? icon;
  String? createdAt;
  String? updatedAt;

  ListingTypeDataModel({this.id, this.name, this.icon, this.createdAt, this.updatedAt});

  ListingTypeDataModel.fromJson(Map<String, dynamic> json) {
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
