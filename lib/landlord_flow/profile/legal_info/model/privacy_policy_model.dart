class PrivacyPolicyModel {
  bool? success;
  String? message;
  PrivacyPolicyDataModel? data;

  PrivacyPolicyModel({this.success, this.message, this.data});

  PrivacyPolicyModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new PrivacyPolicyDataModel.fromJson(json['data']) : null;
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

class PrivacyPolicyDataModel {
  int? id;
  String? type;
  String? content;
  int? version;
  String? updatedAt;

  PrivacyPolicyDataModel({this.id, this.type, this.content, this.version, this.updatedAt});

  PrivacyPolicyDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    content = json['content'];
    version = json['version'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['type'] = this.type;
    data['content'] = this.content;
    data['version'] = this.version;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
