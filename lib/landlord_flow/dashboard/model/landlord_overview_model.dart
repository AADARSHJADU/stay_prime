class LandlordOverviewModel {
  bool? success;
  String? message;
  LandlordOverviewDataModel? data;

  LandlordOverviewModel({this.success, this.message, this.data});

  LandlordOverviewModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new LandlordOverviewDataModel.fromJson(json['data']) : null;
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

class LandlordOverviewDataModel {
  int? totalListings;
  int? profileVisits;
  int? totalEnquiries;

  LandlordOverviewDataModel({this.totalListings, this.profileVisits, this.totalEnquiries});

  LandlordOverviewDataModel.fromJson(Map<String, dynamic> json) {
    totalListings = json['totalListings'];
    profileVisits = json['profileVisits'];
    totalEnquiries = json['totalEnquiries'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalListings'] = this.totalListings;
    data['profileVisits'] = this.profileVisits;
    data['totalEnquiries'] = this.totalEnquiries;
    return data;
  }
}
