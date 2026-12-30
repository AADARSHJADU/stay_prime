# Rental booking, payment, plans, and property boosts

All requests use `{BASE_URL}/api/v1`; bearer auth is required unless marked public. Amounts and booking rules must be confirmed against the server response; examples are illustrative and are not payment instructions.

## Long-stay rental application

**Screen:** long-stay property Reserve / Apply. `POST /tenant/long-stay-bookings` requires the tenant role and JSON:

```json
{"listingId":"HL123"}
```

201 response shape:

```json
{"success":true,"message":"Long stay application submitted successfully","data":{"bookingId":"<booking-reference>","status":"pending","enquiryId":12,"message":"Application submitted successfully. The landlord will contact you."}}
```

Missing listing ID causes validation error. The service rejects an existing pending application (400) and accepts only eligible long-stay rental listings; unavailable listings can return 404. `GET /tenant/long-stay-bookings?page=1&limit=10` lists the tenant's applications. For landlord management use `GET /landlord/long-stay-bookings?page=1&limit=10` and `PUT /landlord/long-stay-bookings/{bookingId}/status`, body `{"status":"confirmed"}`. Accepted status values are `confirmed`, `cancelled`, and `completed`; invalid values and disallowed transitions return 400, and a booking not belonging to this landlord returns 404. The current service allows confirmed/cancelled only from pending; `completed` is treated differently. On confirmation the listing is marked booked.

## Short-stay rental payment

**Screen:** short-stay Reserve, payment and payment-status screens. `POST /tenant/payments/initiate` requires tenant bearer and JSON:

```json
{"listingId":"HL123","amount":10000,"currency":"XAF","paymentGateway":"stripe","payerMobileNumber":"optional-for-card"}
```

Gateway is `stripe`, `mtn`, or `orange`; mobile number is relevant to mobile money. Stripe response includes a client secret to finish the payment; do not log it. The success response is **not** the standard success envelope:

```json
{"status":"success","data":{"paymentId":"PAY-EXAMPLE","status":"pending","clientSecret":"<CLIENT_SECRET_OR_NULL>","message":"..."}}
```

The backend checks listing eligibility, approval, booking status, payout configuration and amount ceiling. Business-rule failures return 400; missing listing returns 404. Do not use rental payment endpoints for sale listings. After initiating, poll `GET /tenant/payments/status/{paymentId}` as appropriate; use `GET /tenant/payments/invoice/{paymentId}` for the invoice and `GET /tenant/bookings?page=1&limit=10&stayType=short_stay` for short-stay bookings. `stayType=long_stay` selects long-stay applications, and omitting it returns a combined page (the implementation reads at most 1,000 records per type before combining). Exact gateway behaviour and production confirmation require end-to-end payment tests.

## Stripe publishable key

Public `GET /common/stripe-key` (aliases: `/common/config`, `/common/payments/stripe-key`, `/common/payments/config`) returns **only** the publishable key:

```json
{"success":true,"message":"Stripe publishable key fetched successfully","data":{"stripePublicKey":"pk_test_...","publishableKey":"pk_test_..."}}
```

`stripeSecretKey` is no longer returned on public routes. `/admin/payment-config` routes now require `admin` bearer auth.

## Plans & Landlord Property Boosts (Updated 28 Dec 2026)

### Key behavior change
- **Tenants:** Unchanged — 1 active subscription at a time (`listingId: null`), used for rental contact/chat/reservation gating and sale seller enquiries.
- **Landlords:** **Listing properties is now completely free** (no subscription required to call `POST /landlord/listings`). Landlords only pay **voluntarily per property** when boosting an individual listing to appear first on website/app results.
- Old landlord plans were soft-deleted (`deletedAt` set, `isActive = false`; preserved via `paranoid: false` in history/transaction queries). Current active landlord booster plans (`userType: "landlord"`, currency `XAF`):
  - **Starter Boost** (ID `7`): `3,500 XAF` / `7 days`
  - **Plus Boost** (ID `8`): `6,000 XAF` / `14 days`
  - **Max Boost** (ID `9`): `10,000 XAF` / `30 days`
- **Multiple boosts allowed:** A landlord can boost multiple different properties simultaneously.
- **Re-boost blocked:** Buying another boost on a property that already has an active boost (`boostExpiresAt > NOW()` or active `user_subscriptions` row for that listing) returns HTTP `400`.
- **Eligible properties only:** Only the landlord's own **approved**, non-archived, non-booked (`purpose: "rent"`), and non-sold (`purpose: "sale"`) listings can be boosted.
- **Landlord messaging:** Do **not** lock landlord conversations behind `GET /common/subscriptions/active` (it returns `null` for landlords because boosts are per-property).
- **Public UI rule:** Public browse/search/home cards must **not** display a `BOOSTED` badge; boosted properties simply sort first. Show boost status/expiry only on Landlord and Admin screens.

### Endpoints

#### 1. List available plans (Public)
`GET /common/subscriptions/plans?userType=landlord&page=1&limit=10` (or `userType=tenant`)

Case-insensitive `userType` returns active plans matching that role (or `both`).

#### 2. Create Stripe Checkout session
`POST /common/subscriptions/create-intent` (Bearer auth required; landlords must have `isVerified === "approved"`).

- **Tenant request:**
  ```json
  {"planId": 3}
  ```
- **Landlord boost request (`listingId` is required, public listing ID like `HL...`):**
  ```json
  {"planId": 7, "listingId": "HL123ABC456"}
  ```
- **201 response shape:**
  ```json
  {
    "success": true,
    "message": "Payment session created successfully",
    "data": {
      "checkoutUrl": "https://checkout.stripe.com/...",
      "stripePublicKey": "pk_test_...",
      "plan": {"id": 7, "name": "Starter Boost", "price": "3500.00", "durationDays": 7, "userType": "landlord"},
      "listing": {"id": 26, "listingId": "HL123ABC456", "title": "Sample Property"}
    }
  }
  ```
  (`data.listing` is present only for landlord boost requests.)

Despite the endpoint name, this creates a **Stripe Checkout Session** (`mode: "payment"`, `currency: "XAF"`, zero-decimal amount). Redirect URLs use the request `Origin` header (falling back to `FRONTEND_URL` or `http://localhost:5173`):
- Tenant success: `/pricing?tab=renters&session_id={CHECKOUT_SESSION_ID}&plan_id={planId}`
- Landlord success: `/pricing?tab=landlords&session_id={CHECKOUT_SESSION_ID}&plan_id={planId}&listing_id={listingId}`

Confirm mobile deep-link / WebView return URL handling before release.

#### 3. Verify & activate purchase (Stripe only)
`POST /common/subscriptions/purchase` (Bearer auth required; landlords must have `isVerified === "approved"`).

- **Tenant request:**
  ```json
  {"planId": 3, "transactionId": "cs_test_...", "paymentMethod": "stripe"}
  ```
- **Landlord boost request:**
  ```json
  {"planId": 7, "transactionId": "cs_test_...", "paymentMethod": "stripe", "listingId": "HL123ABC456"}
  ```

Accepted `transactionId` formats: Stripe Checkout Session (`cs_...`) or PaymentIntent (`pi_...`).
- **Only `paymentMethod: "stripe"` is accepted**; `manual`, `mtn`, and `orange` return HTTP `400` (`manual` bypass has been removed).
- Server strictly verifies `payment_status === "paid"` (or `status === "succeeded"`), `metadata.userId`, `metadata.planId`, `metadata.purpose` (`"subscription"` or `"property_boost"`), `metadata.listingId` (for boosts), `currency === "XAF"`, and `amount_total === Math.round(plan.price)`.
- `subscription_transactions.transactionId` has a `UNIQUE` index. Repeated confirmation calls for the **same** user, plan, and listing are **idempotent** and return the already-created subscription; attempting to reuse a transaction for another user/plan/listing returns HTTP `400`.
- On success (201), creates `UserSubscription` (with `listingId` for boosts) and `SubscriptionTransaction` atomically, updates `listings.isBoosted`, `boostStartedAt`, `boostExpiresAt`, and `boostPlanId`, and notifies the user and admins.

#### 4. Stripe Webhook (Server-to-server)
`POST /api/v1/webhooks/stripe` (mounted directly in `backend/src/app.js` with `express.raw({ type: "application/json" })` before `express.json()`).
- Requires `Stripe-Signature` header verified against `payment_configs.stripeWebhookSecret` or `STRIPE_WEBHOOK_SECRET`.
- Handles `checkout.session.completed` and `checkout.session.async_payment_succeeded` for `metadata.purpose` `"subscription"` or `"property_boost"`, using the same idempotent fulfillment logic as `/purchase`.
- Returns `200` on success (and ignores permanent `4xx` validation/metadata errors with `200 { received: true, ignored: true }` to avoid infinite Stripe retries), `400` on missing/invalid signature, `500` on transient server errors.

#### 5. Active tenant subscription
`GET /common/subscriptions/active` (Bearer auth) — returns the logged-in user's active non-boost subscription (`listingId IS NULL`, `status: "active"`, `endDate > NOW()`), or `null`. For landlords using property boosts, use `/active-boosts` instead.

#### 6. Active landlord property boosts (New)
`GET /common/subscriptions/active-boosts` (Bearer auth) — returns all active property boosts for the logged-in user (`listingId IS NOT NULL`, `status: "active"`, `endDate > NOW()`), ordered by `endDate DESC`.

Each item includes `plan` (`SubscriptionPlan`) and `listing` (`id`, `listingId`, `title`, `city`, `purpose`, `status`, `isBoosted`, `boostStartedAt`, `boostExpiresAt`, plus main `images`).

#### 7. Purchase & boost history
`GET /common/subscriptions/history?page=1&limit=10` (Bearer auth) — paginated `UserSubscription` history including `plan` (with `paranoid: false` so soft-deleted historical plan names remain visible), `transaction`, and `listing` (`null` for tenant plans).

### Listing & Admin Boost Fields / Filters

- **Public listings `GET /tenant/listings`:**
  - Always sorts actively boosted listings **first** (`CASE WHEN boostExpiresAt > NOW() THEN 1 ELSE 0 END DESC`, then `boostStartedAt DESC`, then requested sort).
  - Supports `purpose=all` (rent + sale combined), `sort=random` (boosted properties randomly first, then non-boosted randomly), and `isBoosted=true`.
  - Each listing includes `isBoosted`, `boostStartedAt`, `boostExpiresAt`, `boostPlanId`, and computed boolean `isActivelyBoosted`.
- **Recommendations `GET /tenant/listings/recommendations`:**
  - Uses the same boost-first primary ordering before `averageRating DESC`, and includes `isActivelyBoosted`.
- **Public detail `GET /common/public-listing/{listingId}`:**
  - Includes `boostPlan` and computed boolean `isActivelyBoosted`.
- **Landlord listings `GET /landlord/listings` & `GET /landlord/listings/{listingId}`:**
  - Supports `filter=boosted`. Returns `boostPlan` and `isActivelyBoosted`.
- **Admin listings `GET /admin/listings` & `GET /admin/listings/stats`:**
  - Supports `isBoosted=true` or `status=boosted`; stats include `boosted` count.
  - Returns `boostPlan`, `isActivelyBoosted`, and `owner.subscription` (shows active boost count e.g. `"2 Active Boosts"` when applicable).
- **Admin subscriptions/transactions `GET /admin/subscriptions/transactions`, `/:id`, `/user-subscriptions`:**
  - Includes `listing` on boost rows and uses `paranoid: false` on `SubscriptionPlan` so soft-deleted historical plan names are preserved.
  - `activeUsers` and `activeSubscriptions` counts filter `endDate > NOW()`.
