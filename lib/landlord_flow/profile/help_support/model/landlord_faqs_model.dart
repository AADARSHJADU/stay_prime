class LandlordFaqsModel {
  bool? success;
  String? message;
  LandlordFaqsDataModel? data;

  LandlordFaqsModel({this.success, this.message, this.data});

  LandlordFaqsModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new LandlordFaqsDataModel.fromJson(json['data']) : null;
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

class LandlordFaqsDataModel {
  List<Account>? account;
  List<Payment>? payment;

  LandlordFaqsDataModel({this.account, this.payment});

  LandlordFaqsDataModel.fromJson(Map<String, dynamic> json) {
    if (json['Account'] != null) {
      account = <Account>[];
      json['Account'].forEach((v) {
        account!.add(new Account.fromJson(v));
      });
    }
    if (json['Payment'] != null) {
      payment = <Payment>[];
      json['Payment'].forEach((v) {
        payment!.add(new Payment.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.account != null) {
      data['Account'] = this.account!.map((v) => v.toJson()).toList();
    }
    if (this.payment != null) {
      data['Payment'] = this.payment!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Account {
  int? id;
  String? type;
  String? category;
  String? question;
  String? answer;
  bool? isActive;
  String? createdAt;
  String? updatedAt;

  Account(
      {this.id,
        this.type,
        this.category,
        this.question,
        this.answer,
        this.isActive,
        this.createdAt,
        this.updatedAt});

  Account.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    category = json['category'];
    question = json['question'];
    answer = json['answer'];
    isActive = json['isActive'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['type'] = this.type;
    data['category'] = this.category;
    data['question'] = this.question;
    data['answer'] = this.answer;
    data['isActive'] = this.isActive;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
class Payment {
  int? id;
  String? type;
  String? category;
  String? question;
  String? answer;
  bool? isActive;
  String? createdAt;
  String? updatedAt;

  Payment(
      {this.id,
        this.type,
        this.category,
        this.question,
        this.answer,
        this.isActive,
        this.createdAt,
        this.updatedAt});

  Payment.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    category = json['category'];
    question = json['question'];
    answer = json['answer'];
    isActive = json['isActive'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['type'] = this.type;
    data['category'] = this.category;
    data['question'] = this.question;
    data['answer'] = this.answer;
    data['isActive'] = this.isActive;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}
