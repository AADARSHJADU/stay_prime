class LegalSection {
  LegalSection({
    required this.title,
    this.paragraph,
    this.bullets,
  });

  final String title;
  final String? paragraph;
  final List<String>? bullets;
}

class LegalDocumentContent {
  static const String updatedDate = 'Updated on Oct 16, 2025';

  static  List<LegalSection> privacySections = [
    LegalSection(
      title: 'Introduction',
      paragraph:
          'Welcome to Stay Prime. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application and related services. Please read this policy carefully. If you do not agree with the terms of this privacy policy, please do not access the application.',
    ),
    LegalSection(
      title: 'How We Use Your Information',
      paragraph: 'We may use the information we collect about you to:',
      bullets: [
        'Process and manage your bookings and reservations',
        'Send booking confirmations, updates, and reminders',
        'Improve our services and user experience',
        'Communicate with you about your account or inquiries',
        'Send promotional communications (with your consent)',
        'Detect and prevent fraud or unauthorized activity',
      ],
    ),
    LegalSection(
      title: 'Sharing Your Information',
      paragraph: 'We may share your information in the following situations:',
      bullets: [
        'Service Providers — with third parties who perform services on our behalf',
        'Business Transfers — in connection with a merger, sale, or acquisition',
        'Legal Authorities — when required by law or to protect our rights',
        'With Your Consent — when you have given us permission to share',
      ],
    ),
    LegalSection(
      title: 'Your Choices',
      bullets: [
        'You can update your account information in Profile settings',
        'You can opt out of marketing emails via notification preferences',
        'You may request access to or deletion of your personal data',
        'You can disable location services in your device settings',
      ],
    ),
    LegalSection(
      title: 'Data Security',
      paragraph:
          'We use administrative, technical, and physical security measures to protect your personal information. While we strive to protect your data, no method of transmission over the Internet or electronic storage is 100% secure, and we cannot guarantee absolute security.',
    ),
    LegalSection(
      title: 'Changes to This Privacy Policy',
      paragraph:
          'We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Updated on" date. You are advised to review this Privacy Policy periodically for any changes.',
    ),
  ];

  static  List<LegalSection> termsSections = [
    LegalSection(
      title: 'Acceptance of Terms',
      paragraph:
          'By accessing or using the Stay Prime application, you agree to be bound by these Terms and Conditions. If you disagree with any part of these terms, you may not access or use our services.',
    ),
    LegalSection(
      title: 'Eligibility',
      paragraph:
          'You must be at least 18 years of age to use Stay Prime. By using the app, you represent and warrant that you meet this age requirement and have the legal capacity to enter into these terms.',
    ),
    LegalSection(
      title: 'User Accounts',
      bullets: [
        'You must provide accurate and complete information when creating an account',
        'You are responsible for maintaining the confidentiality of your login credentials',
        'You must notify us immediately of any unauthorized use of your account',
        'We reserve the right to suspend or terminate accounts that violate these terms',
      ],
    ),
    LegalSection(
      title: 'Booking and Payments',
      bullets: [
        'All bookings are subject to availability and confirmation',
        'Prices displayed are subject to change without prior notice',
        'Payment must be completed at the time of booking unless otherwise stated',
        'Cancellation and refund policies vary by listing and are shown at checkout',
      ],
    ),
    LegalSection(
      title: 'User Responsibilities',
      bullets: [
        'Use the app only for lawful purposes',
        'Do not post false, misleading, or offensive content',
        'Respect other users and property owners',
        'Comply with all applicable local laws and regulations',
      ],
    ),
    LegalSection(
      title: 'Intellectual Property',
      paragraph:
          'All content, trademarks, logos, and materials on Stay Prime are owned by us or our licensors. You may not copy, modify, distribute, or create derivative works without our prior written consent.',
    ),
    LegalSection(
      title: 'Limitation of Liability',
      paragraph:
          'Stay Prime is not responsible for the quality, safety, or legality of listed properties. To the fullest extent permitted by law, we shall not be liable for any indirect, incidental, or consequential damages arising from your use of the app.',
    ),
    LegalSection(
      title: 'Termination',
      paragraph:
          'We may suspend or terminate your access to Stay Prime at any time, without notice, for conduct that we believe violates these Terms or is harmful to other users, us, or third parties.',
    ),
    LegalSection(
      title: 'Changes to Terms',
      paragraph:
          'We reserve the right to modify these Terms at any time. Continued use of the app after changes constitutes acceptance of the revised Terms. The updated date will be reflected at the top of this page.',
    ),
    LegalSection(
      title: 'Termination',
      paragraph:
      'We may suspend or terminate your access to Stay Prime at any time, without notice, for conduct that we believe violates these Terms or is harmful to other users, us, or third parties.',
    ),
  ];
}
