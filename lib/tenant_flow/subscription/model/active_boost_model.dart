import 'package:stay_prime/utils/listing_utils.dart';

class ActiveBoostModel {
  int? id;
  int? userId;
  int? planId;
  int? listingId;
  String? startDate;
  String? endDate;
  String? status;
  BoostPlanInfo? plan;
  BoostedListingSummary? listing;

  ActiveBoostModel({
    this.id,
    this.userId,
    this.planId,
    this.listingId,
    this.startDate,
    this.endDate,
    this.status,
    this.plan,
    this.listing,
  });

  ActiveBoostModel.fromJson(Map<String, dynamic> json) {
    id = int.tryParse(json['id']?.toString() ?? '');
    userId = int.tryParse(json['userId']?.toString() ?? '');
    planId = int.tryParse(json['planId']?.toString() ?? '');
    listingId = int.tryParse(json['listingId']?.toString() ?? '');
    startDate = json['startDate']?.toString();
    endDate = json['endDate']?.toString();
    status = json['status']?.toString();
    plan = json['plan'] != null ? BoostPlanInfo.fromJson(json['plan']) : null;
    listing = json['listing'] != null
        ? BoostedListingSummary.fromJson(json['listing'])
        : null;
  }

  int get daysRemaining => ListingUtils.boostDaysRemaining(endDate);
}

class BoostedListingSummary {
  int? id;
  String? listingId;
  String? title;
  String? city;
  String? purpose;
  String? status;
  bool? isBoosted;
  String? boostStartedAt;
  String? boostExpiresAt;
  List<String> imageUrls = [];

  BoostedListingSummary({
    this.id,
    this.listingId,
    this.title,
    this.city,
    this.purpose,
    this.status,
    this.isBoosted,
    this.boostStartedAt,
    this.boostExpiresAt,
  });

  BoostedListingSummary.fromJson(Map<String, dynamic> json) {
    id = int.tryParse(json['id']?.toString() ?? '');
    listingId = json['listingId']?.toString();
    title = json['title']?.toString();
    city = json['city']?.toString();
    purpose = json['purpose']?.toString();
    status = json['status']?.toString();
    isBoosted = json['isBoosted'];
    boostStartedAt = json['boostStartedAt']?.toString();
    boostExpiresAt = json['boostExpiresAt']?.toString();
    if (json['images'] is List) {
      for (final img in json['images']) {
        if (img is Map && img['imageUrl'] != null) {
          imageUrls.add(img['imageUrl'].toString());
        } else if (img is String) {
          imageUrls.add(img);
        }
      }
    }
  }
}
