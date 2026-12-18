import 'package:flutter/material.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/data/legal_document_content.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/widgets/legal_document_widgets.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          legalBlueHeader('Privacy Policies'),
          Expanded(
            child: legalDocumentBody(
              mainTitle: 'Privacy Policy',
              sections: LegalDocumentContent.privacySections,
            ),
          ),
        ],
      ),
    );
  }
}
