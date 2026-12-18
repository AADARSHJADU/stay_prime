class TenantBookingArgs {
  TenantBookingArgs({
    required this.title,
    required this.listingId,
    required this.address,
    required this.beds,
    required this.baths,
    required this.sqft,
    required this.furnished,
    required this.imageAsset,
    required this.totalAmount,
    this.monthlyRent = 120,
    this.securityDeposit = 120,
    this.serviceFee = 120,
    this.checkInLabel = '24 April 2024',
    this.checkOutLabel = '27 April 2024',
    this.moveInDate = '24 April 2024',
    this.minimumStay = '3 Months',
    this.leaseType = 'Monthly',
    this.landlordName = 'Steve Austin',
    this.bookingId,
    this.stayType,
  });

  final String title;
  final String listingId;
  final String address;
  final String beds;
  final String baths;
  final String sqft;
  final String furnished;
  final String imageAsset;
  final double totalAmount;
  final int monthlyRent;
  final int securityDeposit;
  final int serviceFee;
  final String checkInLabel;
  final String checkOutLabel;
  final String moveInDate;
  final String minimumStay;
  final String leaseType;
  final String landlordName;
  final String? bookingId;
  final String? stayType;

  Map<String, dynamic> toMap() => {
        'listingId': listingId,
        'title': title,
        'address': address,
        'beds': beds,
        'baths': baths,
        'sqft': sqft,
        'furnished': furnished,
        'imageAsset': imageAsset,
        'totalAmount': totalAmount,
        'monthlyRent': monthlyRent,
        'securityDeposit': securityDeposit,
        'serviceFee': serviceFee,
        'checkInLabel': checkInLabel,
        'checkOutLabel': checkOutLabel,
        'moveInDate': moveInDate,
        'minimumStay': minimumStay,
        'leaseType': leaseType,
        'landlordName': landlordName,
        'bookingId': bookingId,
        'stayType': stayType,
      };

  static TenantBookingArgs fromMap(Map<String, dynamic> map) {
    return TenantBookingArgs(
      listingId: map['listingId'] as String? ?? '',
      title: map['title'] as String? ?? 'Modern Room Near 75 Howard Street',
      address: map['address'] as String? ?? '75 Howard St, San Francisco',
      beds: map['beds'] as String? ?? '1 Bed',
      baths: map['baths'] as String? ?? '1 Bath',
      sqft: map['sqft'] as String? ?? '250 Sqft',
      furnished: map['furnished'] as String? ?? 'Furnished',
      imageAsset: map['imageAsset'] as String? ?? '',
      totalAmount: map['totalAmount'] as double? ?? 360,
      monthlyRent: map['monthlyRent'] as int? ?? 120,
      securityDeposit: map['securityDeposit'] as int? ?? 120,
      serviceFee: map['serviceFee'] as int? ?? 120,
      checkInLabel: map['checkInLabel'] as String? ?? '24 April 2024',
      checkOutLabel: map['checkOutLabel'] as String? ?? '27 April 2024',
      moveInDate: map['moveInDate'] as String? ?? '24 April 2024',
      minimumStay: map['minimumStay'] as String? ?? '3 Months',
      leaseType: map['leaseType'] as String? ?? 'Monthly',
      landlordName: map['landlordName'] as String? ?? 'Steve Austin',
      bookingId: map['bookingId'] as String?,
      stayType: map['stayType'] as String?,
    );
  }
}
