class SaleFilterOptionsModel {
  final List<String> country;
  final List<String> city;
  final List<String> landUseType;
  final List<String> bedrooms;
  final List<String> bathrooms;

  SaleFilterOptionsModel({
    this.country = const [],
    this.city = const [],
    this.landUseType = const [],
    this.bedrooms = const [],
    this.bathrooms = const [],
  });

  factory SaleFilterOptionsModel.fromJson(Map<String, dynamic> json) {
    List<String> parseList(dynamic val) {
      if (val is List) {
        return val
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return [];
    }

    return SaleFilterOptionsModel(
      country: parseList(json['country']),
      city: parseList(json['city']),
      landUseType: parseList(json['landUseType']),
      bedrooms: parseList(json['bedrooms']),
      bathrooms: parseList(json['bathrooms']),
    );
  }
}
