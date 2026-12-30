import 'package:flutter_test/flutter_test.dart';
import 'package:stay_prime/common/model/get_notification_model.dart';

void main() {
  group('GetNotificationListModel', () {
    test('parses notifications when item.data is a JSON-encoded string, Map, null, or invalid string', () {
      final json = {
        'success': true,
        'message': 'Notifications fetched successfully',
        'data': {
          'items': [
            {
              'id': 247,
              'userId': 3,
              'title': 'Booking Confirmed',
              'message': 'Your booking for testing was successful!',
              'type': 'booking',
              'isRead': false,
              'data': '{"bookingId":"BKG-FMA9E914K4"}',
              'createdAt': '2026-12-30T06:43:18.000Z',
              'updatedAt': '2026-12-30T06:43:18.000Z',
            },
            {
              'id': 241,
              'userId': 3,
              'title': 'Long Stay Application Submitted',
              'message': 'Your application for balaji has been sent to the landlord.',
              'type': 'booking',
              'isRead': false,
              'data': '{"bookingId":"LSB-JUEJ5PPQUA","enquiryId":22,"listingId":"HL6ZL5QURP7"}',
              'createdAt': '2026-12-30T06:38:17.000Z',
              'updatedAt': '2026-12-30T06:38:17.000Z',
            },
            {
              'id': 240,
              'userId': 3,
              'title': 'Plan Activated',
              'message': 'Your plan is active.',
              'type': 'subscription',
              'isRead': true,
              'data': {'planId': 4, 'type': 'boost'},
              'createdAt': '2026-12-30T06:30:00.000Z',
              'updatedAt': '2026-12-30T06:30:00.000Z',
            },
            {
              'id': 239,
              'userId': 3,
              'title': 'Plain Notification',
              'message': 'No structured data.',
              'type': 'system',
              'isRead': false,
              'data': 'not-valid-json',
            },
            {
              'id': 238,
              'userId': 3,
              'title': 'Empty Data',
              'message': 'Null data field.',
              'type': 'system',
              'isRead': false,
              'data': null,
            },
          ],
          'pagination': {
            'totalItems': 5,
            'totalPages': 1,
            'currentPage': 1,
            'itemsPerPage': 10,
            'hasNextPage': false,
            'hasPrevPage': false,
          },
        },
      };

      final model = GetNotificationListModel.fromJson(json);
      final items = model.data?.items ?? [];

      expect(model.success, isTrue);
      expect(items.length, 5);

      expect(items[0].id, 247);
      expect(items[0].data?.bookingId, 'BKG-FMA9E914K4');

      expect(items[1].data?.bookingId, 'LSB-JUEJ5PPQUA');
      expect(items[1].data?.enquiryId, 22);
      expect(items[1].data?.listingId, 'HL6ZL5QURP7');

      expect(items[2].data?.planId, 4);
      expect(items[2].data?.type, 'boost');

      expect(items[3].data, isNull);
      expect(items[4].data, isNull);
    });
  });
}
