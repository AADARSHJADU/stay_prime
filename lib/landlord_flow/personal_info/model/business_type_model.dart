class BusinessTypesModel {
  bool? success;
  String? message;
  List<BusinessTypesDataModel>? data;

  BusinessTypesModel({this.success, this.message, this.data});

  BusinessTypesModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <BusinessTypesDataModel>[];
      json['data'].forEach((v) {
        data!.add(new BusinessTypesDataModel.fromJson(v));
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

class BusinessTypesDataModel {
  int? id;
  String? name;
  String? createdAt;
  String? updatedAt;

  BusinessTypesDataModel({this.id, this.name, this.createdAt, this.updatedAt});

  BusinessTypesDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
