class TenantSubscriptionPlan {
  const TenantSubscriptionPlan({
    required this.id,
    required this.title,
    required this.durationLabel,
    required this.priceFrs,
    this.isPopular = false,
  });

  final String id;
  final String title;
  final String durationLabel;
  final int priceFrs;
  final bool isPopular;

  String get priceLabel => '${_formatPrice(priceFrs)} FRS';

  static String _formatPrice(int amount) {
    final s = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) buffer.write(',');
    }
    return buffer.toString();
  }

  static const List<TenantSubscriptionPlan> packages = [
    TenantSubscriptionPlan(
      id: '7_days',
      title: '7 Days Access',
      durationLabel: '7 days',
      priceFrs: 1000,
    ),
    TenantSubscriptionPlan(
      id: '1_month',
      title: 'Monthly Access',
      durationLabel: '1 month',
      priceFrs: 35000,
      isPopular: true,
    ),
    TenantSubscriptionPlan(
      id: '6_months',
      title: '6 Months Access',
      durationLabel: '6 months',
      priceFrs: 12000,
    ),
  ];
}
