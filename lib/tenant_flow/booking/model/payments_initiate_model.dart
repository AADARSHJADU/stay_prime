class PaymentsInitiateModel {
  String? status;
  PaymentsInitiateDataModel? data;

  PaymentsInitiateModel({this.status, this.data});

  PaymentsInitiateModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? new PaymentsInitiateDataModel.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class PaymentsInitiateDataModel {
  String? paymentId;
  String? status;
  String? clientSecret;
  String? message;

  PaymentsInitiateDataModel({this.paymentId, this.status, this.clientSecret, this.message});

  PaymentsInitiateDataModel.fromJson(Map<String, dynamic> json) {
    paymentId = json['paymentId'];
    status = json['status'];
    clientSecret = json['clientSecret'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['paymentId'] = this.paymentId;
    data['status'] = this.status;
    data['clientSecret'] = this.clientSecret;
    data['message'] = this.message;
    return data;
  }
}
