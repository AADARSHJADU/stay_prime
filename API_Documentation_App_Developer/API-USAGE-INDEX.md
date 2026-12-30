# API usage cross-reference

Static search of frontend `api` calls. A match shows a possible call site, not proof that the button works. Dynamic constants, wrapper helpers, indirect routes and mobile apps may not be detected. No match does not mean an API is unused. Screen-level workflows are in SCREEN-FLOWS.md.

## GET /api/v1/admin/activity-logs

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## DELETE /api/v1/admin/activity-logs/:id

- Frontend call: client/src/api/services/activityLogService.js:17

## DELETE /api/v1/admin/activity-logs/clear-all

- Frontend call: client/src/api/services/activityLogService.js:20

## GET /api/v1/admin/amenities

- Frontend call: client/src/api/services/amenitiesService.js:6

## POST /api/v1/admin/amenities

- Frontend call: client/src/api/services/amenitiesService.js:12

## DELETE /api/v1/admin/amenities/:id

- Frontend call: client/src/api/services/amenitiesService.js:18

## GET /api/v1/admin/amenities/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/admin/amenities/:id

- Frontend call: client/src/api/services/amenitiesService.js:15

## GET /api/v1/admin/bookings/long-stay

- Frontend call: client/src/api/services/adminBookingService.js:8

## POST /api/v1/admin/bookings/payments/:paymentId/disburse

- Frontend call: client/src/pages/admin/BookingsManagement.jsx:69

## GET /api/v1/admin/bookings/short-stay

- Frontend call: client/src/api/services/adminBookingService.js:5

## GET /api/v1/admin/business-types

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/admin/business-types

- Frontend call: client/src/api/services/businessTypeService.js:12

## DELETE /api/v1/admin/business-types/:id

- Frontend call: client/src/api/services/businessTypeService.js:14

## PUT /api/v1/admin/business-types/:id

- Frontend call: client/src/api/services/businessTypeService.js:13

## DELETE /api/v1/admin/contact-messages

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/contact-messages

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## DELETE /api/v1/admin/contact-messages/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/admin/contact-messages/:id/read

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/dashboard/stats

- Frontend call: client/src/api/services/dashboardService.js:5

## GET /api/v1/admin/faqs

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/admin/faqs

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## DELETE /api/v1/admin/faqs/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/admin/faqs/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/listing-types

- Frontend call: client/src/api/services/listingTypeService.js:6

## POST /api/v1/admin/listing-types

- Frontend call: client/src/api/services/listingTypeService.js:12

## DELETE /api/v1/admin/listing-types/:id

- Frontend call: client/src/api/services/listingTypeService.js:18

## GET /api/v1/admin/listing-types/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/admin/listing-types/:id

- Frontend call: client/src/api/services/listingTypeService.js:15

## GET /api/v1/admin/listings

- Frontend call: client/src/api/services/adminListingService.js:5

## POST /api/v1/admin/listings

- Frontend call: client/src/api/services/adminListingService.js:10

## DELETE /api/v1/admin/listings/:id

- Frontend call: client/src/api/services/adminListingService.js:42

## GET /api/v1/admin/listings/:id

- Frontend call: client/src/api/services/adminListingService.js:22

## PUT /api/v1/admin/listings/:id/approve

- Frontend call: client/src/api/services/adminListingService.js:34

## PUT /api/v1/admin/listings/:id/featured

- Frontend call: client/src/api/services/adminListingService.js:26

## PUT /api/v1/admin/listings/:id/reject

- Frontend call: client/src/api/services/adminListingService.js:38

## GET /api/v1/admin/listings/:id/sale-documents

- Frontend call: client/src/pages/admin/PropertyListing.jsx:14

## GET /api/v1/admin/listings/:id/sale-documents/:documentId

- Frontend call: client/src/pages/admin/PropertyListing.jsx:19

## PATCH /api/v1/admin/listings/:id/sale-visibility

- Frontend call: client/src/pages/admin/PropertyListing.jsx:881

## PUT /api/v1/admin/listings/:id/trending

- Frontend call: client/src/api/services/adminListingService.js:30

## GET /api/v1/admin/listings/stats

- Frontend call: client/src/api/services/adminListingService.js:18

## GET /api/v1/admin/notifications

- Frontend call: client/src/pages/admin/adminlayout/AdminHeader.jsx:74
- Frontend call: client/src/pages/admin/Notifications.jsx:17

## PUT /api/v1/admin/notifications/:id/read

- Frontend call: client/src/pages/admin/adminlayout/AdminHeader.jsx:203
- Frontend call: client/src/pages/admin/Notifications.jsx:77

## DELETE /api/v1/admin/notifications/clear

- Frontend call: client/src/pages/admin/adminlayout/AdminHeader.jsx:223
- Frontend call: client/src/pages/admin/Notifications.jsx:97

## PUT /api/v1/admin/notifications/read-all

- Frontend call: client/src/pages/admin/adminlayout/AdminHeader.jsx:213
- Frontend call: client/src/pages/admin/Notifications.jsx:87

## GET /api/v1/admin/onboardings

- Frontend call: client/src/api/services/adminOnboardingService.js:5

## GET /api/v1/admin/onboardings/:id

- Frontend call: client/src/api/services/adminOnboardingService.js:9

## GET /api/v1/admin/onboardings/:id/documents/:field

- Frontend call: client/src/pages/admin/LandlordVerification.jsx:312

## PUT /api/v1/admin/onboardings/:id/status

- Frontend call: client/src/api/services/adminOnboardingService.js:13

## GET /api/v1/admin/payment-config

- Frontend call: client/src/pages/admin/Settings.jsx:78

## PUT /api/v1/admin/payment-config

- Frontend call: client/src/pages/admin/Settings.jsx:145

## POST /api/v1/admin/payment-config/verify/campay

- Frontend call: client/src/pages/admin/Settings.jsx:209

## POST /api/v1/admin/payment-config/verify/mtn

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/admin/payment-config/verify/orange-pay

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/admin/payment-config/verify/stripe

- Frontend call: client/src/pages/admin/Settings.jsx:190

## POST /api/v1/admin/privacy-policies

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/privacy-policies/:type

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/profile/me

- Frontend call: client/src/pages/admin/Settings.jsx:70

## PUT /api/v1/admin/profile/me

- Frontend call: client/src/pages/admin/Settings.jsx:128

## GET /api/v1/admin/property-types

- Frontend call: client/src/api/services/propertyTypeService.js:6

## POST /api/v1/admin/property-types

- Frontend call: client/src/api/services/propertyTypeService.js:12

## DELETE /api/v1/admin/property-types/:id

- Frontend call: client/src/api/services/propertyTypeService.js:18

## GET /api/v1/admin/property-types/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/admin/property-types/:id

- Frontend call: client/src/api/services/propertyTypeService.js:15

## DELETE /api/v1/admin/recent-activities

- Frontend call: client/src/api/services/recentActivityService.js:9

## GET /api/v1/admin/recent-activities

- Frontend call: client/src/api/services/recentActivityService.js:5

## GET /api/v1/admin/sale-reports

- Frontend call: client/src/pages/admin/SaleReports.jsx:75

## PATCH /api/v1/admin/sale-reports/:id

- Frontend call: client/src/pages/admin/SaleReports.jsx:89

## GET /api/v1/admin/social-links

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/admin/social-links

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/subscriptions

- Frontend call: client/src/api/services/userService.js:24

## POST /api/v1/admin/subscriptions

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## DELETE /api/v1/admin/subscriptions/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/admin/subscriptions/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/subscriptions/stats

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/subscriptions/transactions

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/subscriptions/transactions/:id

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/subscriptions/user-subscriptions

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/support-contacts

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/admin/support-contacts

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/admin/terms-conditions

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/terms-conditions/:type

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/admin/users

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/admin/users

- Frontend call: client/src/api/services/userService.js:18

## DELETE /api/v1/admin/users/:id

- Frontend call: client/src/api/services/userService.js:22

## GET /api/v1/admin/users/:id

- Frontend call: client/src/api/services/userService.js:16

## PUT /api/v1/admin/users/:id

- Frontend call: client/src/api/services/userService.js:20

## PUT /api/v1/admin/users/:id/reset-password

- Frontend call: client/src/api/services/userService.js:26

## POST /api/v1/auth/fcm-token

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/forgot-password

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/login

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/logout

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## DELETE /api/v1/auth/me

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/auth/me

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/auth/me

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/me/change-email/request

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/me/change-email/resend

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/me/change-email/verify

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## DELETE /api/v1/auth/me/profile-pic

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/register

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/resend-otp

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/reset-password

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/users/:id/views

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/auth/verify-otp

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/common/config

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/common/contact

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/common/favorites

- Frontend call: client/src/api/services/favoriteService.js:13

## POST /api/v1/common/favorites

- Frontend call: client/src/api/services/favoriteService.js:8

## GET /api/v1/common/favorites/ids

- Frontend call: client/src/api/services/favoriteService.js:4

## GET /api/v1/common/notifications

- Frontend call: client/src/api/services/notificationService.js:5

## DELETE /api/v1/common/notifications/:id

- Frontend call: client/src/api/services/notificationService.js:30

## PATCH /api/v1/common/notifications/:id/read

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/common/notifications/:id/read

- Frontend call: client/src/api/services/notificationService.js:25

## DELETE /api/v1/common/notifications/all

- Frontend call: client/src/api/services/notificationService.js:34

## PATCH /api/v1/common/notifications/read-all

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/common/notifications/read-all

- Frontend call: client/src/api/services/notificationService.js:21

## GET /api/v1/common/notifications/unread-count

- Frontend call: client/src/api/services/notificationService.js:9

## GET /api/v1/common/payments/config

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/common/payments/stripe-key

- Frontend call: client/src/pages/website/Reserve.jsx:70

## GET /api/v1/common/public-listing/:listingId

- Frontend call: client/src/api/services/listingService.js:9

## POST /api/v1/common/sale-reports

- Frontend call: client/src/pages/website/SalePropertyDetail.jsx:107

## GET /api/v1/common/settings

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PATCH /api/v1/common/settings/toggle

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/common/social-links

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/common/stripe-key

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/common/subscriptions/active

- Frontend call: client/src/api/services/subscriptionService.js:76

## GET /api/v1/common/subscriptions/active-boosts

- Frontend call: client/src/api/services/subscriptionService.js:81

## POST /api/v1/common/subscriptions/create-intent

- Frontend call: client/src/api/services/subscriptionService.js:22

## GET /api/v1/common/subscriptions/history

- Frontend call: client/src/api/services/subscriptionService.js:71

## GET /api/v1/common/subscriptions/plans

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/common/subscriptions/purchase

- Frontend call: client/src/api/services/subscriptionService.js:28

## GET /api/v1/common/support-contacts

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/enquiries

- Frontend call: client/src/api/services/enquiryService.js:13
- Frontend call: client/src/api/services/listingService.js:38

## POST /api/v1/enquiries

- Frontend call: client/src/api/services/enquiryService.js:37

## GET /api/v1/enquiries/:enquiryId/messages

- Frontend call: client/src/api/services/enquiryService.js:18

## POST /api/v1/enquiries/:enquiryId/messages

- Frontend call: client/src/api/services/enquiryService.js:23

## GET /api/v1/enquiries/:enquiryId/messages/:messageId/attachment

- Frontend call: client/src/api/services/enquiryService.js:5

## PATCH /api/v1/enquiries/:enquiryId/status

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/enquiries/:enquiryId/status

- Frontend call: client/src/api/services/enquiryService.js:33

## GET /api/v1/enquiries/conversations

- Frontend call: client/src/api/services/enquiryService.js:8

## POST /api/v1/enquiries/sale

- Frontend call: client/src/api/services/enquiryService.js:4

## GET /api/v1/health

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/amenities

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/bookings

- Frontend call: client/src/api/services/bookingService.js:23

## GET /api/v1/landlord/business-types

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/faqs

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/listing-types

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/listings

- Frontend call: client/src/api/services/listingService.js:15

## POST /api/v1/landlord/listings

- Frontend call: client/src/api/services/listingService.js:56

## GET /api/v1/landlord/listings/:listingId

- Frontend call: client/src/api/services/listingService.js:19

## PATCH /api/v1/landlord/listings/:listingId

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/landlord/listings/:listingId

- Frontend call: client/src/api/services/listingService.js:66

## PATCH /api/v1/landlord/listings/:listingId/archive

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/landlord/listings/:listingId/archive

- Frontend call: client/src/api/services/listingService.js:28

## PATCH /api/v1/landlord/listings/:listingId/booked

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/landlord/listings/:listingId/booked

- Frontend call: client/src/api/services/listingService.js:31

## GET /api/v1/landlord/listings/:listingId/enquiries

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/listings/:listingId/sale-documents/:documentId

- Frontend call: client/src/api/services/listingService.js:17

## PATCH /api/v1/landlord/listings/:listingId/sale-status

- Frontend call: client/src/api/services/listingService.js:4

## GET /api/v1/landlord/long-stay-bookings

- Frontend call: client/src/api/services/bookingService.js:19

## PATCH /api/v1/landlord/long-stay-bookings/:bookingId/status

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/landlord/long-stay-bookings/:bookingId/status

- Frontend call: client/src/api/services/bookingService.js:30

## GET /api/v1/landlord/onboarding

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## POST /api/v1/landlord/onboarding

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/overview

- Frontend call: client/src/api/services/listingService.js:35

## POST /api/v1/landlord/payment-config/stripe/onboard

- Frontend call: client/src/api/services/paymentConfigService.js:5

## GET /api/v1/landlord/payment-config/stripe/refresh

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/payment-config/stripe/return

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/payment-config/stripe/status

- Frontend call: client/src/api/services/paymentConfigService.js:9

## POST /api/v1/landlord/payment-config/verify

- Frontend call: client/src/api/services/paymentConfigService.js:13

## GET /api/v1/landlord/privacy-policy

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/property-types

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/landlord/terms-conditions

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/tenant/amenities

- Frontend call: client/src/api/services/amenitiesService.js:10

## GET /api/v1/tenant/bookings

- Frontend call: client/src/api/services/bookingService.js:14

## GET /api/v1/tenant/business-types

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/tenant/faqs

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/tenant/listing-types

- Frontend call: client/src/api/services/listingTypeService.js:10

## GET /api/v1/tenant/listings

- Frontend call: client/src/api/services/listingService.js:6

## GET /api/v1/tenant/listings/:listingId

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/tenant/listings/:listingId/reviews

- Frontend call: client/src/api/services/listingService.js:41

## POST /api/v1/tenant/listings/:listingId/reviews

- Frontend call: client/src/api/services/listingService.js:44

## POST /api/v1/tenant/listings/:listingId/views

- Frontend call: client/src/api/services/listingService.js:12

## GET /api/v1/tenant/listings/nearby

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/tenant/listings/recommendations

- Frontend call: client/src/components/website/RecommendedSection.jsx:21

## DELETE /api/v1/tenant/listings/reviews/:reviewId

- Frontend call: client/src/api/services/listingService.js:53

## PATCH /api/v1/tenant/listings/reviews/:reviewId

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## PUT /api/v1/tenant/listings/reviews/:reviewId

- Frontend call: client/src/api/services/listingService.js:50

## GET /api/v1/tenant/listings/sale/filter-options

- Frontend call: client/src/pages/website/BuyPage.jsx:46

## GET /api/v1/tenant/listings/sale/recent-views

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/tenant/long-stay-bookings

- Frontend call: client/src/api/services/bookingService.js:10

## POST /api/v1/tenant/long-stay-bookings

- Frontend call: client/src/api/services/bookingService.js:6

## POST /api/v1/tenant/payments/initiate

- Frontend call: client/src/pages/website/Reserve.jsx:221

## GET /api/v1/tenant/payments/invoice/:paymentId

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/tenant/payments/status/:paymentId

- Frontend call: client/src/pages/website/Reserve.jsx:155

## GET /api/v1/tenant/privacy-policy

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

## GET /api/v1/tenant/property-types

- Frontend call: client/src/api/services/propertyTypeService.js:10

## GET /api/v1/tenant/terms-conditions

No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.

