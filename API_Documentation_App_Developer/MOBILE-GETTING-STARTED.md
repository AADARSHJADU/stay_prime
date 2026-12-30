# Authentication and mobile conventions

All paths below are relative to `{BASE_URL}/api/v1`. JSON examples use illustrative values; error text may vary. Apply the headers described in README.

## Register

`POST /auth/register` — public, JSON. Validator requires name (2–100 characters), valid email, mobile (10–15 characters), password (at least 6 characters), and role. Check supported role constants with the backend team before exposing account creation choices.

```json
{"name":"Example User","email":"user@example.com","mobile":"1234567890","password":"example-password","role":"tenant"}
```

Success: HTTP 201, `{"success":true,"message":"...","data":{"user":{},"token":"<TOKEN>"}}`; exact user fields depend on the authentication DTO. Validation error: HTTP 400 with the common error envelope. Login/register also set a token cookie; mobile clients may use the returned bearer token.

## Login

`POST /auth/login` — public, JSON.

```json
{"email":"user@example.com","password":"example-password"}
```

Success: HTTP 200 with `success`, `message`, and `data` containing `user` and `token`. Invalid credentials or inactive accounts return an error response; use the actual HTTP status and server message. Store tokens in platform secure storage, not source code or logs.

## Current user, logout and push registration

- `GET /auth/me`: bearer token; 200 returns user DTO and `hasActiveSubscription` in `data`.
- `POST /auth/logout`: clears the server cookie. The route does not require auth; client should also remove its locally stored token. Do not assume server-side JWT revocation without checking deployment behavior.
- `POST /auth/fcm-token`: bearer token, JSON body `{"token":"<FCM_TOKEN>","deviceType":"android","deviceId":"optional-device-id"}`; `deviceType` is `ios`, `android`, or `web`.
- `PUT /auth/me`: bearer token, multipart with optional profile fields and `profile_pic`; email, password and role are not accepted here.

## Password recovery

1. `POST /auth/forgot-password` with `{"email":"user@example.com"}`; 200 returns success/message.
2. Optional `POST /auth/resend-otp` with the same body.
3. `POST /auth/verify-otp` with `{"email":"user@example.com","otp":"123456"}`; 200 returns `data.resetToken`.
4. `POST /auth/reset-password` with `{"email":"user@example.com","resetToken":"<RESET_TOKEN>","newPassword":"new-password"}`. Password minimum 6 characters.

Do not persist or log OTPs or reset tokens. Additional account/email-change endpoints are listed in AUTH-ENDPOINTS.md.

## Notifications

All notification endpoints require a bearer token. `GET /common/notifications?page=1&limit=10` returns notifications and pagination. `GET /common/notifications/unread-count` returns 200 with `data: {"count":0}`. `PATCH /common/notifications/{id}/read` marks one read; `PATCH /common/notifications/read-all` marks all read (PUT is also supported for both). `DELETE /common/notifications/{id}` deletes one and `DELETE /common/notifications/all` deletes all. No request body is required for these actions; 200 uses the common envelope. Missing or inaccessible notifications can return errors; don't assume every error response includes a `data` field.
