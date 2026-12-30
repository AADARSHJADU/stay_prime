# AUTH API reference

Base path: /api/v1. This file is generated from active Express route declarations. Headers, response envelopes and interpretation are in README.md.

## POST /api/v1/auth/fcm-token

Save or update FCM push notification token for the user

- Route source: backend/src/modules/auth/auth.routes.js:44
- Handler: backend/src/modules/auth/auth.controller.js:saveFcmToken
- Applied middleware (in declaration order): `authMiddleware`, `validate(require('./auth.validator').saveFcmTokenValidator)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "token",
          "deviceType"
        ],
        "properties": {
          "token": {
            "type": "string",
            "example": "fcm_token_string_here"
          },
          "deviceType": {
            "type": "string",
            "enum": [
              "ios",
              "android",
              "web"
            ],
            "example": "ios"
          },
          "deviceId": {
            "type": "string",
            "example": "unique_device_uuid_here",
            "description": "Unique identifier for the device to replace old tokens for the same device"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "FCM token saved successfully",
    "content": {
      "application/json": {
        "schema": {
          "allOf": [
            {
              "$ref": "#/components/schemas/AuthResponse"
            }
          ]
        }
      }
    }
  },
  "400": {
    "description": "Validation error"
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## POST /api/v1/auth/forgot-password

[Forgot Password] Send OTP

- Route source: backend/src/modules/auth/auth.routes.js:27
- Handler: backend/src/modules/auth/auth.controller.js:forgotPassword
- Applied middleware (in declaration order): `validate(forgotPasswordValidator)`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "email"
        ],
        "properties": {
          "email": {
            "type": "string",
            "format": "email"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "OTP sent successfully"
  }
}
```

## POST /api/v1/auth/login

Login an existing user

- Route source: backend/src/modules/auth/auth.routes.js:22
- Handler: backend/src/modules/auth/auth.controller.js:login
- Applied middleware (in declaration order): `validate(loginValidator)`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "email",
          "password"
        ],
        "properties": {
          "email": {
            "type": "string",
            "format": "email",
            "example": "john@example.com"
          },
          "password": {
            "type": "string",
            "format": "password",
            "example": "password123"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Login successful",
    "content": {
      "application/json": {
        "schema": {
          "allOf": [
            {
              "$ref": "#/components/schemas/AuthResponse"
            },
            {
              "type": "object",
              "properties": {
                "data": {
                  "type": "object",
                  "properties": {
                    "user": {
                      "$ref": "#/components/schemas/User"
                    },
                    "token": {
                      "type": "string"
                    }
                  }
                }
              }
            }
          ]
        },
        "example": {
          "success": true,
          "message": "Login successful",
          "data": {
            "user": {
              "id": 1,
              "name": "John Doe",
              "email": "john@example.com",
              "mobile": "1111111111",
              "role": "tenant",
              "isActive": true,
              "isVerified": "pending",
              "isFirstTime": true,
              "hasActiveSubscription": false,
              "profilePicUrl": null,
              "lastLogin": null,
              "createdAt": "2026-06-16T06:16:58.200Z"
            },
            "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
          }
        }
      }
    }
  },
  "401": {
    "description": "Invalid email or password, or account inactive"
  }
}
```

## POST /api/v1/auth/logout

- Route source: backend/src/modules/auth/auth.routes.js:23
- Handler: backend/src/modules/auth/auth.controller.js:logout
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/auth/me

Soft delete current logged in user profile

This will soft delete the user's profile without affecting related data.

- Route source: backend/src/modules/auth/auth.routes.js:35
- Handler: backend/src/modules/auth/auth.controller.js:deleteProfile
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Profile deleted successfully"
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## GET /api/v1/auth/me

Get current logged in user profile

- Route source: backend/src/modules/auth/auth.routes.js:33
- Handler: backend/src/modules/auth/auth.controller.js:getProfile
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Profile fetched successfully",
    "content": {
      "application/json": {
        "schema": {
          "allOf": [
            {
              "$ref": "#/components/schemas/AuthResponse"
            },
            {
              "type": "object",
              "properties": {
                "data": {
                  "$ref": "#/components/schemas/User"
                }
              }
            }
          ]
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## PUT /api/v1/auth/me

Update current logged in user profile

You can update your profile details here. Email, password, and role cannot be updated through this endpoint.

- Route source: backend/src/modules/auth/auth.routes.js:34
- Handler: backend/src/modules/auth/auth.controller.js:updateProfile
- Applied middleware (in declaration order): `authMiddleware`, `upload.single('profile_pic')`, `optimizeImage`, `validate(updateProfileValidator)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "properties": {
          "name": {
            "type": "string"
          },
          "mobile": {
            "type": "string"
          },
          "address": {
            "type": "string"
          },
          "city": {
            "type": "string"
          },
          "postcode": {
            "type": "string"
          },
          "country": {
            "type": "string"
          },
          "profile_pic": {
            "type": "string",
            "format": "binary"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Profile updated successfully",
    "content": {
      "application/json": {
        "schema": {
          "allOf": [
            {
              "$ref": "#/components/schemas/AuthResponse"
            },
            {
              "type": "object",
              "properties": {
                "data": {
                  "$ref": "#/components/schemas/User"
                }
              }
            }
          ]
        }
      }
    }
  },
  "400": {
    "description": "Validation error"
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## POST /api/v1/auth/me/change-email/request

[Email Change] Request to change email

Sends an OTP to the new email address to verify it.

- Route source: backend/src/modules/auth/auth.routes.js:39
- Handler: backend/src/modules/auth/auth.controller.js:requestEmailChange
- Applied middleware (in declaration order): `authMiddleware`, `validate(requestEmailChangeValidator)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "newEmail"
        ],
        "properties": {
          "newEmail": {
            "type": "string",
            "format": "email"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "OTP sent to new email"
  },
  "400": {
    "description": "Validation error or email already in use"
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## POST /api/v1/auth/me/change-email/resend

[Email Change] Resend OTP

Resends the OTP to the pending new email address.

- Route source: backend/src/modules/auth/auth.routes.js:40
- Handler: backend/src/modules/auth/auth.controller.js:resendEmailChangeOtp
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "OTP resent successfully"
  },
  "400": {
    "description": "No pending email change found"
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## POST /api/v1/auth/me/change-email/verify

[Email Change] Verify and update email

Verifies the OTP sent to the new email and updates the user's email address.

- Route source: backend/src/modules/auth/auth.routes.js:41
- Handler: backend/src/modules/auth/auth.controller.js:verifyEmailChange
- Applied middleware (in declaration order): `authMiddleware`, `validate(verifyEmailChangeValidator)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "otp"
        ],
        "properties": {
          "otp": {
            "type": "string"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Email changed successfully"
  },
  "400": {
    "description": "Invalid or expired OTP"
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## DELETE /api/v1/auth/me/profile-pic

Delete current logged in user profile picture

This will remove the user's profile picture and delete the file from the server.

- Route source: backend/src/modules/auth/auth.routes.js:36
- Handler: backend/src/modules/auth/auth.controller.js:deleteProfilePic
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Profile picture deleted successfully"
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## POST /api/v1/auth/register

Register a new user

- Route source: backend/src/modules/auth/auth.routes.js:21
- Handler: backend/src/modules/auth/auth.controller.js:register
- Applied middleware (in declaration order): `validate(registerValidator)`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "name",
          "email",
          "password",
          "mobile",
          "role"
        ],
        "properties": {
          "name": {
            "type": "string",
            "example": "John Doe"
          },
          "email": {
            "type": "string",
            "format": "email",
            "example": "john@example.com"
          },
          "mobile": {
            "type": "string",
            "example": "1111111111"
          },
          "password": {
            "type": "string",
            "format": "password",
            "example": "password123"
          },
          "role": {
            "type": "string",
            "enum": [
              "tenant",
              "landlord",
              "admin"
            ],
            "example": "tenant"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "201": {
    "description": "User registered successfully",
    "content": {
      "application/json": {
        "schema": {
          "allOf": [
            {
              "$ref": "#/components/schemas/AuthResponse"
            },
            {
              "type": "object",
              "properties": {
                "data": {
                  "$ref": "#/components/schemas/User"
                }
              }
            }
          ]
        },
        "example": {
          "success": true,
          "message": "Registration successful",
          "data": {
            "id": 1,
            "name": "John Doe",
            "email": "john@example.com",
            "mobile": "1234567890",
            "role": "tenant",
            "isActive": true,
            "isVerified": "pending",
            "isFirstTime": true,
            "hasActiveSubscription": false,
            "profilePicUrl": null,
            "lastLogin": null,
            "createdAt": "2026-06-16T06:16:58.200Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error or Email/Mobile already exists"
  }
}
```

## POST /api/v1/auth/resend-otp

[Forgot Password] Resend OTP

- Route source: backend/src/modules/auth/auth.routes.js:28
- Handler: backend/src/modules/auth/auth.controller.js:resendOtp
- Applied middleware (in declaration order): `validate(forgotPasswordValidator)`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "email"
        ],
        "properties": {
          "email": {
            "type": "string",
            "format": "email"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "OTP sent successfully"
  }
}
```

## POST /api/v1/auth/reset-password

[Forgot Password] Reset password

- Route source: backend/src/modules/auth/auth.routes.js:30
- Handler: backend/src/modules/auth/auth.controller.js:resetPassword
- Applied middleware (in declaration order): `validate(resetPasswordValidator)`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "email",
          "resetToken",
          "newPassword"
        ],
        "properties": {
          "email": {
            "type": "string",
            "format": "email"
          },
          "resetToken": {
            "type": "string"
          },
          "newPassword": {
            "type": "string"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Password has been reset successfully"
  }
}
```

## POST /api/v1/auth/users/:id/views

Increment user view count

- Route source: backend/src/modules/auth/auth.routes.js:24
- Handler: backend/src/modules/auth/auth.controller.js:incrementViewsCount
- Applied middleware (in declaration order): None declared in this router

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "id",
    "required": true,
    "schema": {
      "type": "integer"
    },
    "description": "User ID"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "User view count incremented successfully",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean",
              "example": true
            },
            "message": {
              "type": "string",
              "example": "User view count incremented successfully"
            }
          }
        }
      }
    }
  },
  "400": {
    "description": "User not found"
  }
}
```

## POST /api/v1/auth/verify-otp

[Forgot Password] Verify OTP

- Route source: backend/src/modules/auth/auth.routes.js:29
- Handler: backend/src/modules/auth/auth.controller.js:verifyOtp
- Applied middleware (in declaration order): `validate(verifyOtpValidator)`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "email",
          "otp"
        ],
        "properties": {
          "email": {
            "type": "string",
            "format": "email"
          },
          "otp": {
            "type": "string"
          }
        }
      }
    }
  }
}
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "OTP verified successfully, returns reset token",
    "content": {
      "application/json": {
        "schema": {
          "allOf": [
            {
              "$ref": "#/components/schemas/AuthResponse"
            },
            {
              "type": "object",
              "properties": {
                "data": {
                  "type": "object",
                  "properties": {
                    "resetToken": {
                      "type": "string"
                    }
                  }
                }
              }
            }
          ]
        }
      }
    }
  }
}
```

