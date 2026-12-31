import 'dart:convert';

/*class SupportContactModel {
  bool? success;
  String? message;
  SupportContactData? data;

  SupportContactModel({
    this.success,
    this.message,
    this.data,
  });

  factory SupportContactModel.fromJson(Map<String, dynamic> json) {
    return SupportContactModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? SupportContactData.fromJson(json['data'])
          : null,
    );
  }
}

class SupportContactData {
  int? id;
  String? phoneHeaderTitle;
  String? phoneHeaderSubtitle;
  String? emailTitle;
  String? emailSubtitle;
  String? emailAddress;
  List<SupportPhone> phones;

  SupportContactData({
    this.id,
    this.phoneHeaderTitle,
    this.phoneHeaderSubtitle,
    this.emailTitle,
    this.emailSubtitle,
    this.emailAddress,
    this.phones = const [],
  });

  factory SupportContactData.fromJson(Map<String, dynamic> json) {
    List<SupportPhone> phoneList = [];

    if (json['phones'] != null) {
      final decoded = jsonDecode(json['phones']);
      phoneList = List<SupportPhone>.from(
        decoded.map((e) => SupportPhone.fromJson(e)),
      );
    }

    return SupportContactData(
      id: json['id'],
      phoneHeaderTitle: json['phoneHeaderTitle'],
      phoneHeaderSubtitle: json['phoneHeaderSubtitle'],
      emailTitle: json['emailTitle'],
      emailSubtitle: json['emailSubtitle'],
      emailAddress: json['emailAddress'],
      phones: phoneList,
    );
  }
}

class SupportPhone {
  String? number;
  String? label;

  SupportPhone({
    this.number,
    this.label,
  });

  factory SupportPhone.fromJson(Map<String, dynamic> json) {
    return SupportPhone(
      number: json['number'],
      label: json['label'],
    );
  }
}*/
class SupportContactModel {
  bool? success;
  String? message;
  SupportContactData? data;

  SupportContactModel({
    this.success,
    this.message,
    this.data,
  });

  factory SupportContactModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    SupportContactData? parsedData;
    if (rawData is Map<String, dynamic>) {
      parsedData = SupportContactData.fromJson(rawData);
    } else if (rawData is Map) {
      parsedData = SupportContactData.fromJson(
        Map<String, dynamic>.from(rawData),
      );
    }
    return SupportContactModel(
      success: json['success'] is bool ? json['success'] as bool : null,
      message: json['message']?.toString(),
      data: parsedData,
    );
  }
}

class SupportContactData {
  int? id;
  String? phoneHeaderTitle;
  String? phoneHeaderSubtitle;
  String? emailTitle;
  String? emailSubtitle;
  String? emailAddress;
  List<SupportPhone> phones;

  SupportContactData({
    this.id,
    this.phoneHeaderTitle,
    this.phoneHeaderSubtitle,
    this.emailTitle,
    this.emailSubtitle,
    this.emailAddress,
    this.phones = const [],
  });

  factory SupportContactData.fromJson(Map<String, dynamic> json) {
    return SupportContactData(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      phoneHeaderTitle: json['phoneHeaderTitle']?.toString(),
      phoneHeaderSubtitle: json['phoneHeaderSubtitle']?.toString(),
      emailTitle: json['emailTitle']?.toString(),
      emailSubtitle: json['emailSubtitle']?.toString(),
      emailAddress: json['emailAddress']?.toString(),
      phones: _parsePhones(json['phones']),
    );
  }

  static List<SupportPhone> _parsePhones(dynamic rawPhones) {
    if (rawPhones == null) return const [];

    dynamic decoded = rawPhones;
    if (rawPhones is String) {
      final trimmed = rawPhones.trim();
      if (trimmed.isEmpty) return const [];
      try {
        decoded = jsonDecode(trimmed);
      } catch (_) {
        return const [];
      }
    }

    if (decoded is! List) return const [];

    final result = <SupportPhone>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        result.add(SupportPhone.fromJson(item));
      } else if (item is Map) {
        result.add(SupportPhone.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return result;
  }
}

class SupportPhone {
  String? number;
  String? label;

  SupportPhone({
    this.number,
    this.label,
  });

  factory SupportPhone.fromJson(Map<String, dynamic> json) {
    return SupportPhone(
      number: json['number']?.toString(),
      label: json['label']?.toString(),
    );
  }
}
// class SupportContactModel {
//   bool? success;
//   String? message;
//   Data? data;
//
//   SupportContactModel({this.success, this.message, this.data});
//
//   SupportContactModel.fromJson(Map<String, dynamic> json) {
//     success = json['success'];
//     message = json['message'];
//     data = json['data'] != null ? new Data.fromJson(json['data']) : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['success'] = this.success;
//     data['message'] = this.message;
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     return data;
//   }
// }
//
// class Data {
//   int? id;
//   String? phoneHeaderTitle;
//   String? phoneHeaderSubtitle;
//   String? emailTitle;
//   String? emailSubtitle;
//   String? emailAddress;
//   String? phones;
//   String? createdAt;
//   String? updatedAt;
//
//   Data(
//       {this.id,
//         this.phoneHeaderTitle,
//         this.phoneHeaderSubtitle,
//         this.emailTitle,
//         this.emailSubtitle,
//         this.emailAddress,
//         this.phones,
//         this.createdAt,
//         this.updatedAt});
//
//   Data.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     phoneHeaderTitle = json['phoneHeaderTitle'];
//     phoneHeaderSubtitle = json['phoneHeaderSubtitle'];
//     emailTitle = json['emailTitle'];
//     emailSubtitle = json['emailSubtitle'];
//     emailAddress = json['emailAddress'];
//     phones = json['phones'];
//     createdAt = json['createdAt'];
//     updatedAt = json['updatedAt'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['phoneHeaderTitle'] = this.phoneHeaderTitle;
//     data['phoneHeaderSubtitle'] = this.phoneHeaderSubtitle;
//     data['emailTitle'] = this.emailTitle;
//     data['emailSubtitle'] = this.emailSubtitle;
//     data['emailAddress'] = this.emailAddress;
//     data['phones'] = this.phones;
//     data['createdAt'] = this.createdAt;
//     data['updatedAt'] = this.updatedAt;
//     return data;
//   }
// }
