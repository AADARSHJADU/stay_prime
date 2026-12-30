# StayPrime API — mobile developer handoff

This folder documents the backend source available in this workspace, updated on 28 December 2026 (including the voluntary landlord property boost system, `sort=random`, Stripe webhook, and payment security fixes). It is a source-code review, not a guarantee that any particular deployment has these changes or that every API has been exercised end-to-end. **Do not embed real secrets or tokens from environment files in an app.**

## Start here

1. [Mobile authentication and conventions](MOBILE-GETTING-STARTED.md)
2. [Property, sale, enquiry and chat flows](MOBILE-PROPERTY-CHAT.md)
3. [Socket.IO events](SOCKET-EVENTS.md)
   Also see [screen-to-API mapping](SCREEN-FLOWS.md), [rental booking and plans](MOBILE-BOOKINGS-AND-PLANS.md), and the [frontend call-site index](API-USAGE-INDEX.md).
4. Endpoint inventories: [Auth](AUTH-ENDPOINTS.md), [Tenant](TENANT-ENDPOINTS.md), [Landlord](LANDLORD-ENDPOINTS.md), [Common](COMMON-ENDPOINTS.md), [Enquiries](ENQUIRIES-ENDPOINTS.md), [Admin](ADMIN-ENDPOINTS.md), [Health](HEALTH-ENDPOINTS.md).
5. [Existing OpenAPI JSON](openapi-existing.json), importable into Swagger UI/Postman. The running backend also exposes `/api-docs` and `/swagger.json` outside `/api/v1`.
6. [Coverage gaps](COVERAGE-GAPS.md): routes without matching existing OpenAPI entries. **These endpoints are inventoried but their complete contracts have not yet been verified.** The generated files identify the route source and handler. Matched Swagger entries may also be stale; the code is authoritative.
   [Handler source excerpts](HANDLER-EXCERPTS.md) provide additional code evidence for many of these routes, but do not replace service, validation or runtime checks.

## Base URL

Use `{BASE_URL}/api/v1`. The backend Swagger configuration lists `http://localhost:<PORT>/api/v1` for local development and `https://navajowhite-cobra-823658.hostingersite.com/api/v1` for production; confirm the active production domain and environment with the backend team before use. On a physical phone, `localhost` refers to the phone, not the developer's computer.

**Security updates (28 Dec 2026):** Public `GET /common/stripe-key`, `/common/config`, `/common/payments/stripe-key`, and `/common/payments/config` now return **only** `stripePublicKey` / `publishableKey` (`stripeSecretKey` has been removed). `/admin/payment-config` now requires `admin` bearer auth, and `paymentMethod: "manual"` bypass has been removed from `/common/subscriptions/purchase`. If any secret key was exposed on an earlier deployment before this fix, rotate it in Stripe Dashboard.

**Stripe webhook (mounted directly in `backend/src/app.js`):** Server-to-server `POST /api/v1/webhooks/stripe` expects the raw JSON body and `Stripe-Signature` header (`checkout.session.completed` / `checkout.session.async_payment_succeeded`). This endpoint is mounted outside `index.routes.js` so it does not appear in the router-generated `route-inventory.json`.

## HTTP headers

For authenticated JSON calls:

```http
Authorization: Bearer <ACCESS_TOKEN>
Accept: application/json
Content-Type: application/json
```

For uploads use `multipart/form-data` and allow the HTTP client to set the boundary. File field names are endpoint-specific. Public routes do not require Authorization; optional authentication may add personalized data. Route middleware in the generated references is the authoritative access hint; roles are `tenant`, `landlord`, or `admin` where enforced.

## Response and errors

Many, but not all, endpoints use:

```json
{"success":true,"message":"Success","data":{}}
```

The global error handler usually returns:

```json
{"success":false,"message":"Validation error","errors":[{"field":"email","message":"Invalid email address"}]}
```

`errors` is present for validation/uniqueness errors, not every error. `stack` may appear in development. HTTP 400 means invalid request or business-rule failure; 401 authentication failure; 403 forbidden; 404 missing/inaccessible resource; 500 server error. These are common meanings, not a promise that every endpoint implements each status. Binary download endpoints return bytes rather than a JSON envelope. Some routes use their own response shape.

Common pagination data:

```json
{"items":[],"pagination":{"totalItems":0,"totalPages":0,"currentPage":1,"itemsPerPage":10,"hasNextPage":false,"hasPrevPage":false}}
```

Exceptions exist: for example admin sale reports return `items`, `totalItems`, `page`, and `limit` directly inside `data`.

## Regeneration and limitations

`route-inventory.json`, `HANDLER-EXCERPTS.md` and the `*-ENDPOINTS.md` files are generated from declared Express router methods and the checked-in Swagger specification. Run `node API_Documentation_App_Developer/generate-reference.cjs` from the repository root after refreshing `openapi-existing.json` from the backend, then run `node API_Documentation_App_Developer/generate-usage.cjs` to refresh the static call-site index. Generators require the existing client Babel parser dependency. Dynamic routes, indirect call sites, service logic and Swagger discrepancies require manual inspection. `openapi-existing.json` is the backend's existing Swagger output, **not** a newly validated complete contract. Handwritten mobile and screen-flow guides must also be reviewed after backend changes.
