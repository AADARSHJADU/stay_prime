class GetNotificationToggleModel {
  bool? success;
  String? message;
  Data? data;

  GetNotificationToggleModel({this.success, this.message, this.data});

  GetNotificationToggleModel.fromJson(Map<String, dynamic> json) {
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
  int? userId;
  bool? latestUpdates;
  bool? futureOffers;
  bool? reviews;
  String? createdAt;
  String? updatedAt;

  Data(
      {this.id,
        this.userId,
        this.latestUpdates,
        this.futureOffers,
        this.reviews,
        this.createdAt,
        this.updatedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    latestUpdates = json['latestUpdates'];
    futureOffers = json['futureOffers'];
    reviews = json['reviews'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['userId'] = this.userId;
    data['latestUpdates'] = this.latestUpdates;
    data['futureOffers'] = this.futureOffers;
    data['reviews'] = this.reviews;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
