# API usage by screen and feature

These mappings describe the web application and backend source currently present; mobile screens may differ. All paths start with `/api/v1`. For per-route methods, authentication and source references, see the module endpoint files. `API-USAGE-INDEX.md` contains machine-generated frontend call-site hints; dynamic wrappers can be missed.

| Screen or feature | APIs / usage |
| --- | --- |
| Register, login and session | `POST /auth/register`, `POST /auth/login`, `GET /auth/me`, `POST /auth/logout`. Registration returns the token; attach bearer token for protected screens. |
| Forgot password | `POST /auth/forgot-password`, `/auth/resend-otp`, `/auth/verify-otp`, `/auth/reset-password`. |
| Profile and email | `GET/PUT/DELETE /auth/me`, `DELETE /auth/me/profile-pic`, `/auth/me/change-email/request`, `/resend`, `/verify`. |
| Browse Rent / Buy / Home Explore | `GET /tenant/listings`; set `purpose=sale` for Buy, `purpose=all` for mixed rent+sale (homepage Explore section uses `purpose=all&sort=random&limit=12`), omit for Rent. Actively boosted listings always sort first (do not show a `BOOSTED` badge on public cards). Supports `isBoosted=true`, `sort=random|newest|oldest|price_asc|price_desc`, and purpose-specific filters. `GET /tenant/listings/sale/filter-options` supplies sale filter choices. |
| Categories and amenities | `GET /tenant/property-types`, `/tenant/listing-types`, `/tenant/amenities`; categories and types are IDs in listing payloads. |
| Property detail | `GET /common/public-listing/{listingId}`; optional bearer enriches the response with active enquiry context. `POST /tenant/listings/{listingId}/views` records a view; an authenticated sale view may be listed under recent sale views. |
| Property gallery and map | Images and `latitude1`/`longitude1` come from listing data. Null coordinates mean the location is unavailable. The website map tiles and reverse-geocoding are third-party services, not StayPrime API endpoints. |
| Saved properties | `GET /common/favorites`, `/common/favorites/ids`; `POST /common/favorites` toggles a public listing ID. |
| Recently viewed and recommendations | `GET /tenant/listings/sale/recent-views` and `GET /tenant/listings/recommendations?purpose=sale&city=...`. |
| Sale contact | `POST /enquiries/sale` returns a conversation ID, then use `/enquiries/conversations` and `/enquiries/{id}/messages`. Buyer currently needs an active subscription. |
| Rental enquiry | `POST /enquiries` sends the initial enquiry, then use the same conversation/message APIs. Check open enquiry ID on property detail before creating a duplicate. |
| Conversation details | `GET /enquiries/conversations`, `GET/POST /enquiries/{id}/messages`, authenticated attachment download, and `PATCH/PUT /enquiries/{id}/status`. Socket.IO events supplement REST. |
| Sale report | `POST /common/sale-reports`; only valid sale listings can be reported through this route. |
| Landlord property form | `POST /landlord/listings` (free — no subscription required); `GET`, `PUT` or `PATCH /landlord/listings/{listingId}` for owner edits. Use multipart for images and authority documents. Seller dashboard uses `GET /landlord/listings` (`filter=boosted` supported) and sale-status patch. |
| Long-stay application | `POST /tenant/long-stay-bookings` with public listing reference; `GET /tenant/long-stay-bookings` lists applications. Landlord reviews with `/landlord/long-stay-bookings` and its status endpoint. |
| Short-stay reservation and payment | `POST /tenant/payments/initiate`, `GET /tenant/payments/status/{paymentId}`, `GET /tenant/payments/invoice/{paymentId}`, `GET /tenant/bookings`. These apply to rental payments, not sale checkout. |
| Plans, subscriptions & property boosts | `GET /common/subscriptions/plans`, `POST /common/subscriptions/create-intent` (landlords must pass `listingId`), `POST /common/subscriptions/purchase` (Stripe only; no `manual` bypass), `GET /common/subscriptions/active` (tenants), `GET /common/subscriptions/active-boosts` (landlords), and `/history`. Server-to-server webhook: `POST /api/v1/webhooks/stripe`. |
| Notifications | `GET /common/notifications`, `/unread-count`, `PATCH/PUT` read actions and `DELETE` actions. Register a push token with `POST /auth/fcm-token`. |
| Help and contact | Tenant/landlord FAQs, privacy policies, terms, and public common support/contact/social-link routes are listed in the corresponding module references. |
| Admin reporting, moderation & payment config | `/admin/listings` review actions (`status=boosted`/`isBoosted=true`), `/admin/sale-reports` filter/status actions, `/admin/subscriptions/*`, and `/admin/payment-config` (admin auth required). |

Filters for each listing request must be sent as query parameters, not JSON body. `page`/`limit` control the result page. The Buy website currently sends the applied filters alongside `purpose`, `sort`, `page`, and `limit`. The property results map uses the same current filtered page, so it cannot show pins for listings outside that page.
