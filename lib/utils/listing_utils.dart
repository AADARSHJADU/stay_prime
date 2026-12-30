import 'dart:convert';
import 'package:stay_prime/utils/app_constant.dart';

/// Shared parsing and formatting helpers for rent & sale property listings.
class ListingUtils {
  /// Parses a dynamic JSON value (List, JSON-encoded string, or CSV) into a list of strings.
  static List<String> parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return [];
      if (trimmed.startsWith('[')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) {
            return decoded
                .map((e) => e?.toString().trim() ?? '')
                .where((e) => e.isNotEmpty)
                .toList();
          }
        } catch (_) {}
      }
      return trimmed
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  /// Parses amenity IDs whether sent as a list of ints, dynamic list, or JSON string.
  static List<int> parseIntList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value
          .map((e) => int.tryParse(e.toString()))
          .whereType<int>()
          .toList();
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return [];
      if (trimmed.startsWith('[')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) {
            return decoded
                .map((e) => int.tryParse(e.toString()))
                .whereType<int>()
                .toList();
          }
        } catch (_) {}
      }
      return trimmed
          .split(',')
          .map((e) => int.tryParse(e.trim()))
          .whereType<int>()
          .toList();
    }
    return [];
  }

  /// Formats a numeric price string or number without trailing `.00`.
  /// When [currency] is provided and non-empty, prefixes it (e.g. `USD 250,000`).
  static String formatPriceNumber(dynamic rawPrice, {String? currency}) {
    if (rawPrice == null) return '0';
    final parsed = double.tryParse(rawPrice.toString());
    String formatted;
    if (parsed == null) {
      formatted = rawPrice.toString();
    } else if (parsed == parsed.toInt()) {
      final str = parsed.toInt().toString();
      formatted = str.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
    } else {
      formatted = parsed.toStringAsFixed(2);
    }
    if (currency != null && currency.trim().isNotEmpty) {
      return '${currency.trim().toUpperCase()} $formatted';
    }
    return formatted;
  }

  /// Formats a sale status enum value (`for_sale`, `under_offer`, `sold`) for display.
  static String formatSaleStatus(String? status) {
    switch ((status ?? 'for_sale').toLowerCase()) {
      case 'under_offer':
        return 'Under Offer';
      case 'sold':
        return 'Sold';
      case 'for_sale':
      default:
        return 'For Sale';
    }
  }

  /// Formats a seller type (`owner`, `agent`, `developer`, `representative`) for display.
  static String formatSellerType(String? sellerType) {
    switch ((sellerType ?? 'owner').toLowerCase()) {
      case 'agent':
        return 'Estate Agent';
      case 'developer':
        return 'Developer';
      case 'representative':
        return 'Authorised Representative';
      case 'owner':
      default:
        return 'Owner';
    }
  }

  /// Resolves relative `/uploads/...` or full HTTP image URLs safely.
  static String resolveImageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    final url = rawUrl.trim();
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    return '${AppConstant.imageUrl}${url.startsWith('/') ? '' : '/'}$url';
  }

  /// Checks whether a boost is currently active from flag or `boostExpiresAt`.
  static bool isBoostActive(bool? isActivelyBoosted, String? boostExpiresAt) {
    if (isActivelyBoosted != null) return isActivelyBoosted;
    if (boostExpiresAt == null || boostExpiresAt.isEmpty) return false;
    final dt = DateTime.tryParse(boostExpiresAt);
    if (dt == null) return false;
    return dt.isAfter(DateTime.now());
  }

  /// Remaining boost days (minimum 1 if active).
  static int boostDaysRemaining(String? boostExpiresAt) {
    if (boostExpiresAt == null || boostExpiresAt.isEmpty) return 0;
    final dt = DateTime.tryParse(boostExpiresAt);
    if (dt == null) return 0;
    final diff = dt.difference(DateTime.now()).inHours;
    if (diff <= 0) return 0;
    return (diff / 24).ceil();
  }

  /// Evaluates whether a listing currently has an active boost.
  /// Prefers [isActivelyBoosted] when provided by backend, otherwise checks
  /// [boostExpiresAt] against current time, falling back to [isBoosted] only
  /// when no expiry timestamp is present.
  static bool isListingBoostActive({
    bool? isActivelyBoosted,
    bool? isBoosted,
    String? boostExpiresAt,
  }) {
    if (isActivelyBoosted != null) return isActivelyBoosted;
    if (boostExpiresAt != null && boostExpiresAt.trim().isNotEmpty) {
      final dt = DateTime.tryParse(boostExpiresAt);
      if (dt != null) return dt.isAfter(DateTime.now());
    }
    return isBoosted == true;
  }

  /// Evaluates whether a landlord listing is eligible for a new boost.
  static bool canBoostListing({
    required String? status,
    required bool? isArchived,
    required String? purpose,
    required bool? isBooked,
    required String? saleStatus,
    bool? isActivelyBoosted,
    bool? isBoosted,
    String? boostExpiresAt,
  }) {
    if ((status ?? '').toLowerCase() != 'approved') return false;
    if (isArchived == true) return false;
    if (isListingBoostActive(
      isActivelyBoosted: isActivelyBoosted,
      isBoosted: isBoosted,
      boostExpiresAt: boostExpiresAt,
    )) {
      return false;
    }
    if ((purpose ?? '').toLowerCase() == 'sale') {
      return (saleStatus ?? '').toLowerCase() != 'sold';
    }
    return isBooked != true;
  }
}

class BoostPlanInfo {
  int? id;
  String? name;
  String? price;
  int? durationDays;

  BoostPlanInfo({this.id, this.name, this.price, this.durationDays});

  BoostPlanInfo.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price']?.toString();
    durationDays = json['durationDays'];
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'durationDays': durationDays,
      };
}

class SaleDocumentItem {
  int? id;
  String? originalName;
  String? mimeType;
  String? createdAt;

  SaleDocumentItem({this.id, this.originalName, this.mimeType, this.createdAt});

  SaleDocumentItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    originalName = json['originalName']?.toString();
    mimeType = json['mimeType']?.toString();
    createdAt = json['createdAt']?.toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'originalName': originalName,
        'mimeType': mimeType,
        'createdAt': createdAt,
      };
}
