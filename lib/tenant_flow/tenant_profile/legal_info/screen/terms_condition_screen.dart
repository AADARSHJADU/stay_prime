import 'package:flutter/material.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/data/legal_document_content.dart';
import 'package:stay_prime/landlord_flow/profile/legal_info/widgets/legal_document_widgets.dart';

class TermsConditionScreen extends StatelessWidget {
  const TermsConditionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          legalBlueHeader('Terms and Condition'),
          Expanded(
            child: legalDocumentBody(
              mainTitle: 'Terms and Conditions – Stay Prime',
              sections: LegalDocumentContent.termsSections,
            ),
          ),
        ],
      ),
    );
  }
}
