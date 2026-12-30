import 'package:flutter_test/flutter_test.dart';
import 'package:stay_prime/landlord_flow/dashboard/model/landlord_overview_model.dart';
import 'package:stay_prime/landlord_flow/listing/model/view_listing_model.dart';
import 'package:stay_prime/tenant_flow/bottom_chat/model/get_chat_list_model.dart';
import 'package:stay_prime/tenant_flow/dashboard/model/tenant_listing_model.dart';
import 'package:stay_prime/tenant_flow/filter/model/sale_filter_options_model.dart';
import 'package:stay_prime/tenant_flow/property/model/tenant_listing_detail_model.dart';
import 'package:stay_prime/tenant_flow/subscription/model/active_boost_model.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/listing_utils.dart';

void main() {
  group('ListingUtils', () {
    test('parseStringList handles JSON array, List, and CSV strings', () {
      expect(
        ListingUtils.parseStringList('["Water","Electricity"]'),
        ['Water', 'Electricity'],
      );
      expect(
        ListingUtils.parseStringList(['Gas', ' Internet ']),
        ['Gas', 'Internet'],
      );
      expect(
        ListingUtils.parseStringList('Water, Sewage'),
        ['Water', 'Sewage'],
      );
      expect(ListingUtils.parseStringList(null), isEmpty);
    });

    test('parseIntList handles List, JSON array string, and CSV', () {
      expect(ListingUtils.parseIntList([1, '2', 3]), [1, 2, 3]);
      expect(ListingUtils.parseIntList('[4, 5]'), [4, 5]);
      expect(ListingUtils.parseIntList('6, 7'), [6, 7]);
      expect(ListingUtils.parseIntList(null), isEmpty);
    });

    test('formatPriceNumber formats whole numbers, decimals, and currency', () {
      expect(ListingUtils.formatPriceNumber(250000), '250,000');
      expect(
        ListingUtils.formatPriceNumber('250000.00', currency: 'usd'),
        'USD 250,000',
      );
      expect(
        ListingUtils.formatPriceNumber(1250.5, currency: 'XAF'),
        'XAF 1250.50',
      );
    });

    test('formatSaleStatus and formatSellerType format enums', () {
      expect(ListingUtils.formatSaleStatus('for_sale'), 'For Sale');
      expect(ListingUtils.formatSaleStatus('under_offer'), 'Under Offer');
      expect(ListingUtils.formatSaleStatus('sold'), 'Sold');

      expect(ListingUtils.formatSellerType('owner'), 'Owner');
      expect(ListingUtils.formatSellerType('agent'), 'Estate Agent');
      expect(ListingUtils.formatSellerType('developer'), 'Developer');
      expect(
        ListingUtils.formatSellerType('representative'),
        'Authorised Representative',
      );
    });

    test('resolveImageUrl handles full URLs and relative upload paths', () {
      expect(
        ListingUtils.resolveImageUrl('https://cdn.example.com/a.jpg'),
        'https://cdn.example.com/a.jpg',
      );
      expect(
        ListingUtils.resolveImageUrl('/uploads/img.jpg'),
        '${AppConstant.imageUrl}/uploads/img.jpg',
      );
      expect(ListingUtils.resolveImageUrl(''), '');
    });

    test('isBoostActive and boostDaysRemaining evaluate future vs past expiry', () {
      final future = DateTime.now().add(const Duration(days: 5)).toIso8601String();
      final past = DateTime.now().subtract(const Duration(days: 2)).toIso8601String();

      expect(ListingUtils.isBoostActive(true, future), isTrue);
      expect(ListingUtils.isBoostActive(false, future), isFalse);
      expect(ListingUtils.isBoostActive(null, future), isTrue);
      expect(ListingUtils.isBoostActive(null, past), isFalse);

      expect(ListingUtils.boostDaysRemaining(future), greaterThanOrEqualTo(4));
      expect(ListingUtils.boostDaysRemaining(past), 0);
    });

    test('isListingBoostActive and canBoostListing hide boost when already boosted or ineligible', () {
      final future = DateTime.now().add(const Duration(days: 5)).toIso8601String();
      final past = DateTime.now().subtract(const Duration(days: 2)).toIso8601String();

      // Expired boost (isBoosted=true historically, isActivelyBoosted=false / past expiry)
      expect(
        ListingUtils.isListingBoostActive(
          isActivelyBoosted: false,
          isBoosted: true,
          boostExpiresAt: past,
        ),
        isFalse,
      );
      expect(
        ListingUtils.isListingBoostActive(
          isActivelyBoosted: null,
          isBoosted: true,
          boostExpiresAt: past,
        ),
        isFalse,
      );
      expect(
        ListingUtils.isListingBoostActive(
          isActivelyBoosted: true,
          isBoosted: true,
          boostExpiresAt: future,
        ),
        isTrue,
      );

      // Eligible approved non-boosted rent & sale listings -> show Boost
      expect(
        ListingUtils.canBoostListing(
          status: 'approved',
          isArchived: false,
          purpose: 'rent',
          isBooked: false,
          saleStatus: null,
          isActivelyBoosted: false,
          isBoosted: false,
        ),
        isTrue,
      );
      expect(
        ListingUtils.canBoostListing(
          status: 'approved',
          isArchived: false,
          purpose: 'sale',
          isBooked: false,
          saleStatus: 'for_sale',
          isActivelyBoosted: false,
          isBoosted: false,
        ),
        isTrue,
      );

      // Already boosted -> hide Boost
      expect(
        ListingUtils.canBoostListing(
          status: 'approved',
          isArchived: false,
          purpose: 'rent',
          isBooked: false,
          saleStatus: null,
          isActivelyBoosted: true,
          isBoosted: true,
          boostExpiresAt: future,
        ),
        isFalse,
      );

      // Booked rent / Sold sale / Archived -> hide Boost
      expect(
        ListingUtils.canBoostListing(
          status: 'approved',
          isArchived: false,
          purpose: 'rent',
          isBooked: true,
          saleStatus: null,
        ),
        isFalse,
      );
      expect(
        ListingUtils.canBoostListing(
          status: 'approved',
          isArchived: false,
          purpose: 'sale',
          isBooked: false,
          saleStatus: 'sold',
        ),
        isFalse,
      );
    });
  });

  group('Buy & Boost Models', () {
    test('SaleFilterOptionsModel parses country, city, landUseType, beds & baths', () {
      final model = SaleFilterOptionsModel.fromJson({
        'country': ['Cameroon', 'Nigeria'],
        'city': ['Douala', 'Yaounde'],
        'landUseType': ['residential', 'commercial'],
        'bedrooms': ['1', '2', '3'],
        'bathrooms': ['1', '2'],
      });
      expect(model.country, ['Cameroon', 'Nigeria']);
      expect(model.city, ['Douala', 'Yaounde']);
      expect(model.landUseType, ['residential', 'commercial']);
      expect(model.bedrooms, ['1', '2', '3']);
      expect(model.bathrooms, ['1', '2']);
    });

    test('ActiveBoostModel parses plan, listing summary, and remaining days', () {
      final future = DateTime.now().add(const Duration(days: 7)).toIso8601String();
      final boost = ActiveBoostModel.fromJson({
        'id': 12,
        'userId': 9,
        'planId': 3,
        'listingId': 44,
        'endDate': future,
        'status': 'active',
        'plan': {
          'id': 3,
          'name': 'Plus Boost',
          'price': '29.99',
          'durationDays': 14,
        },
        'listing': {
          'id': 44,
          'listingId': 'LST-100',
          'title': 'Villa Oasis',
          'city': 'Douala',
          'purpose': 'sale',
          'status': 'approved',
          'isBoosted': true,
          'images': [
            {'imageUrl': '/uploads/villa.jpg'},
          ],
        },
      });

      expect(boost.id, 12);
      expect(boost.plan?.name, 'Plus Boost');
      expect(boost.listing?.listingId, 'LST-100');
      expect(boost.listing?.imageUrls, ['/uploads/villa.jpg']);
      expect(boost.daysRemaining, greaterThanOrEqualTo(6));
    });

    test('LandlordOverviewModel parses rentListings and saleListings counts', () {
      final model = LandlordOverviewModel.fromJson({
        'success': true,
        'data': {
          'totalListings': 10,
          'rentListings': 6,
          'saleListings': 4,
          'profileVisits': 120,
          'totalEnquiries': 15,
        },
      });
      expect(model.data?.totalListings, 10);
      expect(model.data?.rentListings, 6);
      expect(model.data?.saleListings, 4);
    });

    test('TenantListingModel parses sale fields and utilities array', () {
      final model = TenantListingModel.fromJson({
        'success': true,
        'data': {
          'items': [
            {
              'id': 5,
              'listingId': 'SP-SALE-1',
              'title': 'Beachfront Plot',
              'purpose': 'sale',
              'salePrice': '150000',
              'currency': 'USD',
              'saleStatus': 'for_sale',
              'sellerType': 'owner',
              'bedrooms': 0,
              'bathrooms': 0,
              'landUseType': 'residential',
              'roadAccess': 'paved',
              'utilities': '["Water","Electricity"]',
              'titleSurveyInfo': 'Freehold Title #99',
              'videoUrl': 'https://youtube.com/watch?v=test',
            }
          ],
        },
      });

      final item = model.data!.items!.first;
      expect(item.purpose, 'sale');
      expect(item.salePrice, '150000');
      expect(item.currency, 'USD');
      expect(item.saleStatus, 'for_sale');
      expect(item.utilities, ['Water', 'Electricity']);
      expect(item.titleSurveyInfo, 'Freehold Title #99');
    });

    test('TenantListingDetailModel parses sale fields and owner metadata', () {
      final detail = TenantListingDetailModel.fromJson({
        'success': true,
        'data': {
          'id': 8,
          'listingId': 'SP-SALE-8',
          'title': 'Commercial Lot',
          'purpose': 'sale',
          'salePrice': '420000',
          'currency': 'EUR',
          'saleStatus': 'under_offer',
          'sellerType': 'developer',
          'landUseType': 'commercial',
          'roadAccess': 'highway',
          'utilities': ['Water', 'Gas'],
        },
      });

      expect(detail.data?.purpose, 'sale');
      expect(detail.data?.salePrice, '420000');
      expect(detail.data?.currency, 'EUR');
      expect(detail.data?.saleStatus, 'under_offer');
      expect(detail.data?.sellerType, 'developer');
      expect(detail.data?.utilities, ['Water', 'Gas']);
    });

    test('ViewListingModel parses authority saleDocuments, boostPlan, rejectionReason', () {
      final view = ViewListingModel.fromJson({
        'success': true,
        'data': {
          'id': 9,
          'listingId': 'SP-9',
          'title': 'Heritage Villa',
          'purpose': 'sale',
          'salePrice': '320000',
          'currency': 'USD',
          'saleStatus': 'for_sale',
          'rejectionReason': 'Clearer deed needed',
          'isBoosted': true,
          'boostPlan': {
            'id': 2,
            'name': 'Starter Boost',
            'price': '15.00',
            'durationDays': 7,
          },
          'saleDocuments': [
            {
              'id': 77,
              'originalName': 'title_deed.pdf',
              'mimeType': 'application/pdf',
            }
          ],
        },
      });

      expect(view.data?.rejectionReason, 'Clearer deed needed');
      expect(view.data?.boostPlan?.name, 'Starter Boost');
      expect(view.data?.saleDocuments?.length, 1);
      expect(view.data?.saleDocuments?.first.originalName, 'title_deed.pdf');
    });

    test('GetChatListModel parses sale listing metadata in conversation list', () {
      final chats = GetChatListModel.fromJson({
        'success': true,
        'data': {
          'items': [
            {
              'id': 101,
              'status': 'open',
              'unreadCount': 2,
              'listing': {
                'id': 9,
                'listingId': 'SP-9',
                'title': 'Heritage Villa',
                'purpose': 'sale',
                'salePrice': '320000',
                'currency': 'USD',
                'city': 'Douala',
                'state': 'Littoral',
                'country': 'Cameroon',
                'listingCode': 'SP-9',
              },
            }
          ],
        },
      });

      final listing = chats.data!.items!.first.listing!;
      expect(listing.purpose, 'sale');
      expect(listing.salePrice, 320000.0);
      expect(listing.currency, 'USD');
      expect(listing.city, 'Douala');
      expect(listing.listingCode, 'SP-9');
    });
  });
}
