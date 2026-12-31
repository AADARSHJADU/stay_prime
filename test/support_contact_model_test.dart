import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stay_prime/landlord_flow/profile/help_support/model/support_contact_model.dart';

void main() {
  group('SupportContactModel', () {
    test('parses phones when returned as JSON-encoded string by API', () {
      const rawBody =
          '{"success":true,"message":"Support contacts fetched successfully","data":{"id":1,"phoneHeaderTitle":"Call Support","phoneHeaderSubtitle":"Talk to our support team","emailTitle":"Send us an Email","emailSubtitle":"We usually reply within a few hours","emailAddress":"contact@stayprime.net","phones":"[{\\"number\\":\\"+1 (415) 987 - 6543\\",\\"label\\":\\"General Support\\"},{\\"number\\":\\"+1 (415) 987 - 6543\\",\\"label\\":\\"Booking Payment\\"},{\\"number\\":\\"+1 (415) 987 - 6543\\",\\"label\\":\\"Property & Move - in Support\\"}]","createdAt":"2026-12-21T12:29:34.000Z","updatedAt":"2026-12-21T12:29:34.000Z"}}';

      final model = SupportContactModel.fromJson(
        jsonDecode(rawBody) as Map<String, dynamic>,
      );

      expect(model.success, isTrue);
      expect(model.data?.id, 1);
      expect(model.data?.phoneHeaderTitle, 'Call Support');
      expect(model.data?.emailAddress, 'contact@stayprime.net');
      expect(model.data?.phones.length, 3);
      expect(model.data?.phones[0].number, '+1 (415) 987 - 6543');
      expect(model.data?.phones[0].label, 'General Support');
      expect(model.data?.phones[2].label, 'Property & Move - in Support');
    });

    test('parses phones when returned as List or handles null/malformed strings safely', () {
      final listModel = SupportContactModel.fromJson({
        'success': true,
        'data': {
          'id': 2,
          'phones': [
            {'number': '+1 555 0100', 'label': 'Helpdesk'},
          ],
        },
      });
      expect(listModel.data?.phones.length, 1);
      expect(listModel.data?.phones.first.label, 'Helpdesk');

      final invalidModel = SupportContactModel.fromJson({
        'success': true,
        'data': {
          'id': 3,
          'phones': 'not-json',
        },
      });
      expect(invalidModel.data?.phones, isEmpty);

      final nullModel = SupportContactModel.fromJson({
        'success': true,
        'data': {
          'id': 4,
          'phones': null,
        },
      });
      expect(nullModel.data?.phones, isEmpty);
    });
  });
}
