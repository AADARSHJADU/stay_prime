class GetTenantBookingInvoiceModel {
  String? status;
  GetTenantBookingInvoiceDataModel? data;

  GetTenantBookingInvoiceModel({this.status, this.data});

  GetTenantBookingInvoiceModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? new GetTenantBookingInvoiceDataModel.fromJson(json['data']) : null;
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

class GetTenantBookingInvoiceDataModel {
  String? bookingId;
  String? dateIssued;
  GuestDetail? guestDetail;
  PropertyDetails? propertyDetails;
  PaymentSummary? paymentSummary;

  GetTenantBookingInvoiceDataModel(
      {this.bookingId,
        this.dateIssued,
        this.guestDetail,
        this.propertyDetails,
        this.paymentSummary});

  GetTenantBookingInvoiceDataModel.fromJson(Map<String, dynamic> json) {
    bookingId = json['bookingId'];
    dateIssued = json['dateIssued'];
    guestDetail = json['guestDetail'] != null
        ? new GuestDetail.fromJson(json['guestDetail'])
        : null;
    propertyDetails = json['propertyDetails'] != null
        ? new PropertyDetails.fromJson(json['propertyDetails'])
        : null;
    paymentSummary = json['paymentSummary'] != null
        ? new PaymentSummary.fromJson(json['paymentSummary'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['bookingId'] = this.bookingId;
    data['dateIssued'] = this.dateIssued;
    if (this.guestDetail != null) {
      data['guestDetail'] = this.guestDetail!.toJson();
    }
    if (this.propertyDetails != null) {
      data['propertyDetails'] = this.propertyDetails!.toJson();
    }
    if (this.paymentSummary != null) {
      data['paymentSummary'] = this.paymentSummary!.toJson();
    }
    return data;
  }
}

class GuestDetail {
  String? name;
  String? phone;
  String? email;

  GuestDetail({this.name, this.phone, this.email});

  GuestDetail.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    phone = json['phone'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['phone'] = this.phone;
    data['email'] = this.email;
    return data;
  }
}

class PropertyDetails {
  String? hotelName;
  String? location;
  String? stayDate;
  String? roomType;

  PropertyDetails(
      {this.hotelName, this.location, this.stayDate, this.roomType});

  PropertyDetails.fromJson(Map<String, dynamic> json) {
    hotelName = json['hotelName'];
    location = json['location'];
    stayDate = json['stayDate'];
    roomType = json['roomType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['hotelName'] = this.hotelName;
    data['location'] = this.location;
    data['stayDate'] = this.stayDate;
    data['roomType'] = this.roomType;
    return data;
  }
}

class PaymentSummary {
  int? roomCharges;
  int? securityDeposit;
  int? totalPaid;
  String? paymentMethod;
  String? transactionId;

  PaymentSummary(
      {this.roomCharges,
        this.securityDeposit,
        this.totalPaid,
        this.paymentMethod,
        this.transactionId});

  PaymentSummary.fromJson(Map<String, dynamic> json) {
    roomCharges = json['roomCharges'];
    securityDeposit = json['securityDeposit'];
    totalPaid = json['totalPaid'];
    paymentMethod = json['paymentMethod'];
    transactionId = json['transactionId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['roomCharges'] = this.roomCharges;
    data['securityDeposit'] = this.securityDeposit;
    data['totalPaid'] = this.totalPaid;
    data['paymentMethod'] = this.paymentMethod;
    data['transactionId'] = this.transactionId;
    return data;
  }
}
