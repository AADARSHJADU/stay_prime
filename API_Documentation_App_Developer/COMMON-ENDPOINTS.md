# COMMON API reference

Base path: /api/v1. This file is generated from active Express route declarations. Headers, response envelopes and interpretation are in README.md.

## GET /api/v1/common/config

- Route source: backend/src/modules/common/routes/stripeKey.routes.js:8
- Handler: asyncHandler(async (req, res) => { const config = await PaymentConfig.findOne(); return successResponse( res, { stripePublicKey: config?.stripePublicKey || null, publishableKey: config?.stripePublicKey || null, // Alias for Flutter / React Native Stripe SDK }, 'Stripe publishable key fetched successfully', 200 ); })
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## POST /api/v1/common/contact

Submit a new contact message

Submit name, email, phone (optional), and query message. Triggers an automated thank you email confirmation.

- Route source: backend/src/modules/common/routes/contact.routes.js:6
- Handler: backend/src/modules/common/controllers/contact.controller.js:submitContactMessage
- Applied middleware (in declaration order): None declared in this router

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
          "message"
        ],
        "properties": {
          "name": {
            "type": "string",
            "example": "Jane Doe"
          },
          "email": {
            "type": "string",
            "format": "email",
            "example": "jane@example.com"
          },
          "phone": {
            "type": "string",
            "example": "+1 415-987-6543"
          },
          "message": {
            "type": "string",
            "example": "Hello, I am interested in leasing a property."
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
    "description": "Contact message submitted successfully. A confirmation email has been sent.",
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
              "example": "Contact message submitted successfully. A confirmation email has been sent."
            },
            "data": {
              "$ref": "#/components/schemas/ContactMessage"
            }
          }
        }
      }
    }
  },
  "400": {
    "description": "Bad Request (missing required fields)"
  }
}
```

## GET /api/v1/common/favorites

Get user's favorite listings (paginated)

Returns a paginated list of active, approved, and non-archived listings that have been favorited by the authenticated user.

- Route source: backend/src/modules/common/routes/favorite.routes.js:17
- Handler: backend/src/modules/common/controllers/favorite.controller.js:getFavorites
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "query",
    "name": "page",
    "schema": {
      "type": "integer",
      "default": 1
    },
    "description": "Page number (1-based)"
  },
  {
    "in": "query",
    "name": "limit",
    "schema": {
      "type": "integer",
      "default": 10
    },
    "description": "Items per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Favorite listings fetched successfully",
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
              "example": "Favorite listings fetched successfully"
            },
            "data": {
              "type": "object",
              "properties": {
                "items": {
                  "type": "array",
                  "items": {
                    "$ref": "#/components/schemas/Listing"
                  }
                },
                "pagination": {
                  "type": "object",
                  "properties": {
                    "totalItems": {
                      "type": "integer",
                      "example": 5
                    },
                    "totalPages": {
                      "type": "integer",
                      "example": 1
                    },
                    "currentPage": {
                      "type": "integer",
                      "example": 1
                    },
                    "itemsPerPage": {
                      "type": "integer",
                      "example": 10
                    },
                    "hasNextPage": {
                      "type": "boolean",
                      "example": false
                    },
                    "hasPrevPage": {
                      "type": "boolean",
                      "example": false
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## POST /api/v1/common/favorites

Toggle favorite status of a property listing

Adds the listing to the user's favorites if it is not already favorited, or removes it if it is. Automatically increments or decrements the listing's favCount.

- Route source: backend/src/modules/common/routes/favorite.routes.js:13
- Handler: backend/src/modules/common/controllers/favorite.controller.js:toggleFavorite
- Applied middleware (in declaration order): `authMiddleware`, `validate(validateToggleFavorite)`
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
          "listingId"
        ],
        "properties": {
          "listingId": {
            "type": "string",
            "description": "Public listingId of the property (e.g. HLBZ6QC7CBG)",
            "example": "HLBZ6QC7CBG"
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
    "description": "Status toggled successfully",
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
              "example": "Property added to favorites"
            },
            "data": {
              "type": "object",
              "properties": {
                "isFavorited": {
                  "type": "boolean",
                  "example": true
                },
                "message": {
                  "type": "string",
                  "example": "Property added to favorites"
                }
              }
            }
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error"
  },
  "401": {
    "description": "Unauthorized"
  },
  "404": {
    "description": "Listing not found"
  }
}
```

## GET /api/v1/common/favorites/ids

- Route source: backend/src/modules/common/routes/favorite.routes.js:16
- Handler: backend/src/modules/common/controllers/favorite.controller.js:getFavoriteIds
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/common/notifications

- Route source: backend/src/modules/common/routes/notification.routes.js:9
- Handler: backend/src/modules/common/controllers/notification.controller.js:getMyNotifications
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/common/notifications/:id

- Route source: backend/src/modules/common/routes/notification.routes.js:32
- Handler: backend/src/modules/common/controllers/notification.controller.js:deleteNotification
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PATCH /api/v1/common/notifications/:id/read

- Route source: backend/src/modules/common/routes/notification.routes.js:18
- Handler: backend/src/modules/common/controllers/notification.controller.js:markAsRead
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/common/notifications/:id/read

- Route source: backend/src/modules/common/routes/notification.routes.js:25
- Handler: backend/src/modules/common/controllers/notification.controller.js:markAsRead
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/common/notifications/all

- Route source: backend/src/modules/common/routes/notification.routes.js:29
- Handler: backend/src/modules/common/controllers/notification.controller.js:deleteAllNotifications
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PATCH /api/v1/common/notifications/read-all

- Route source: backend/src/modules/common/routes/notification.routes.js:15
- Handler: backend/src/modules/common/controllers/notification.controller.js:markAllAsRead
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/common/notifications/read-all

- Route source: backend/src/modules/common/routes/notification.routes.js:22
- Handler: backend/src/modules/common/controllers/notification.controller.js:markAllAsRead
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/common/notifications/unread-count

- Route source: backend/src/modules/common/routes/notification.routes.js:12
- Handler: backend/src/modules/common/controllers/notification.controller.js:getUnreadCount
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/common/payments/config

- Route source: backend/src/modules/common/routes/stripeKey.routes.js:8
- Handler: asyncHandler(async (req, res) => { const config = await PaymentConfig.findOne(); return successResponse( res, { stripePublicKey: config?.stripePublicKey || null, publishableKey: config?.stripePublicKey || null, // Alias for Flutter / React Native Stripe SDK }, 'Stripe publishable key fetched successfully', 200 ); })
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/common/payments/stripe-key

Fetch Stripe Publishable Key (Alias)

Alias endpoint for retrieving the Stripe publishable key from the database.

- Route source: backend/src/modules/common/routes/stripeKey.routes.js:8
- Handler: asyncHandler(async (req, res) => { const config = await PaymentConfig.findOne(); return successResponse( res, { stripePublicKey: config?.stripePublicKey || null, publishableKey: config?.stripePublicKey || null, // Alias for Flutter / React Native Stripe SDK }, 'Stripe publishable key fetched successfully', 200 ); })
- Applied middleware (in declaration order): None declared in this router

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Stripe publishable key fetched successfully",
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
              "example": "Stripe publishable key fetched successfully"
            },
            "data": {
              "type": "object",
              "properties": {
                "stripePublicKey": {
                  "type": "string",
                  "example": "pk_test_51MockedStayPrimePublicKey"
                },
                "publishableKey": {
                  "type": "string",
                  "example": "pk_test_51MockedStayPrimePublicKey"
                }
              }
            }
          }
        }
      }
    }
  }
}
```

## GET /api/v1/common/public-listing/:listingId

Get details of a listing by its ID

Retrieve all details of a listing, regardless of its approval, booking, or rejection status. If an Authorization token is provided, it will also return the `enquiryId` if the logged-in user has an active enquiry for this listing.

- Route source: backend/src/modules/common/routes/publicListing.routes.js:9
- Handler: backend/src/modules/common/controllers/publicListing.controller.js:getPublicListing
- Applied middleware (in declaration order): `optionalAuthMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "listingId",
    "required": true,
    "schema": {
      "type": "string"
    },
    "description": "The unique listing ID"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Listing details retrieved successfully",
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
              "example": "Listing fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/Listing"
            }
          }
        }
      }
    }
  },
  "404": {
    "description": "Listing not found",
    "content": {
      "application/json": {
        "schema": {
          "$ref": "#/components/schemas/Error"
        }
      }
    }
  },
  "500": {
    "description": "Server error",
    "content": {
      "application/json": {
        "schema": {
          "$ref": "#/components/schemas/Error"
        }
      }
    }
  }
}
```

## POST /api/v1/common/sale-reports

- Route source: backend/src/modules/common/routes/saleReport.routes.js:9
- Handler: asyncHandler(async (req, res) => { const { listingId, reason, details } = req.body; if (typeof reason !== 'string' || !reason.trim() || reason.length > 255 || (details != null && (typeof details !== 'string' || details.length > 5000))) throw new ApiError(400, 'A valid report reason is required'); const listing = await Listing.findOne({ where: { listingId, purpose: 'sale', status: 'approved', isActive: true, isArchived: false } }); if (!listing) throw new ApiError(404, 'Sale listing not found'); if (listing.userId === req.user.id) throw new ApiError(400, 'You cannot report your own listing'); const report = await SaleListingReport.create({ listingId: listing.id, reporterId: req.user.id, reason: reason.trim(), details: details?.trim() || null }); res.status(201).json({ success: true, data: { id: report.id } }); })
- Applied middleware (in declaration order): `protect`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/common/settings

Get my app settings

Returns the application/notification settings for the authenticated user. If settings do not exist yet, a default row is created and returned.

- Route source: backend/src/modules/common/routes/appSetting.routes.js:12
- Handler: backend/src/modules/common/controllers/appSetting.controller.js:getSettings
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Settings fetched successfully",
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
              "example": "App settings fetched successfully"
            },
            "data": {
              "type": "object",
              "properties": {
                "id": {
                  "type": "integer",
                  "example": 1
                },
                "userId": {
                  "type": "integer",
                  "example": 2
                },
                "latestUpdates": {
                  "type": "boolean",
                  "example": false
                },
                "futureOffers": {
                  "type": "boolean",
                  "example": false
                },
                "reviews": {
                  "type": "boolean",
                  "example": false
                },
                "createdAt": {
                  "type": "string",
                  "format": "date-time"
                },
                "updatedAt": {
                  "type": "string",
                  "format": "date-time"
                }
              }
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## PATCH /api/v1/common/settings/toggle

Toggle a specific setting key

Toggles the boolean state of a setting key (latestUpdates, futureOffers, reviews) for the authenticated user.

- Route source: backend/src/modules/common/routes/appSetting.routes.js:15
- Handler: backend/src/modules/common/controllers/appSetting.controller.js:toggleSetting
- Applied middleware (in declaration order): `authMiddleware`, `validate(validateToggleSetting)`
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
          "settingKey"
        ],
        "properties": {
          "settingKey": {
            "type": "string",
            "enum": [
              "latestUpdates",
              "futureOffers",
              "reviews"
            ],
            "example": "latestUpdates"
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
    "description": "Setting toggled successfully",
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
              "example": "Setting toggled successfully"
            },
            "data": {
              "type": "object",
              "properties": {
                "id": {
                  "type": "integer"
                },
                "userId": {
                  "type": "integer"
                },
                "latestUpdates": {
                  "type": "boolean"
                },
                "futureOffers": {
                  "type": "boolean"
                },
                "reviews": {
                  "type": "boolean"
                }
              }
            }
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error or invalid key"
  },
  "401": {
    "description": "Unauthorized"
  }
}
```

## GET /api/v1/common/social-links

- Route source: backend/src/modules/common/routes/socialLink.routes.js:8
- Handler: asyncHandler(async (req, res) => { let socialLinks = await SocialLink.findOne(); if (!socialLinks) { socialLinks = {}; } return successResponse(res, socialLinks, 'Social links fetched', 200); })
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/common/stripe-key

Fetch Stripe Publishable Key

Retrieves the admin-configured Stripe Public (Publishable) Key from the database payment configuration. Secret keys are never exposed publicly.

- Route source: backend/src/modules/common/routes/stripeKey.routes.js:8
- Handler: asyncHandler(async (req, res) => { const config = await PaymentConfig.findOne(); return successResponse( res, { stripePublicKey: config?.stripePublicKey || null, publishableKey: config?.stripePublicKey || null, // Alias for Flutter / React Native Stripe SDK }, 'Stripe publishable key fetched successfully', 200 ); })
- Applied middleware (in declaration order): None declared in this router

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Stripe publishable key fetched successfully",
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
              "example": "Stripe publishable key fetched successfully"
            },
            "data": {
              "type": "object",
              "properties": {
                "stripePublicKey": {
                  "type": "string",
                  "example": "pk_test_51MockedStayPrimePublicKey"
                },
                "publishableKey": {
                  "type": "string",
                  "example": "pk_test_51MockedStayPrimePublicKey"
                }
              }
            }
          }
        }
      }
    }
  }
}
```

## GET /api/v1/common/subscriptions/active

[Common] Get logged-in user's currently active subscription

- Route source: backend/src/modules/common/routes/subscription.routes.js:15
- Handler: backend/src/modules/common/controllers/subscription.controller.js:getMyActiveSubscription
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Active subscription fetched successfully",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "message": {
              "type": "string"
            },
            "data": {
              "$ref": "#/components/schemas/UserSubscription"
            }
          }
        }
      }
    }
  }
}
```

## GET /api/v1/common/subscriptions/active-boosts

- Route source: backend/src/modules/common/routes/subscription.routes.js:16
- Handler: backend/src/modules/common/controllers/subscription.controller.js:getMyActiveBoosts
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/common/subscriptions/create-intent

- Route source: backend/src/modules/common/routes/subscription.routes.js:12
- Handler: backend/src/modules/common/controllers/subscription.controller.js:createPaymentIntent
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/common/subscriptions/history

[Common] Get logged-in user's subscription purchase history

- Route source: backend/src/modules/common/routes/subscription.routes.js:14
- Handler: backend/src/modules/common/controllers/subscription.controller.js:getMySubscriptionHistory
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "query",
    "name": "page",
    "schema": {
      "type": "integer",
      "default": 1
    },
    "description": "Page number for pagination"
  },
  {
    "in": "query",
    "name": "limit",
    "schema": {
      "type": "integer",
      "default": 10
    },
    "description": "Number of items per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Subscription history fetched successfully",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "message": {
              "type": "string"
            },
            "data": {
              "allOf": [
                {
                  "$ref": "#/components/schemas/PaginatedResponse"
                },
                {
                  "type": "object",
                  "properties": {
                    "items": {
                      "type": "array",
                      "items": {
                        "$ref": "#/components/schemas/UserSubscription"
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
  }
}
```

## GET /api/v1/common/subscriptions/plans

[Common] Get all available subscription plans for the user role

- Route source: backend/src/modules/common/routes/subscription.routes.js:7
- Handler: backend/src/modules/common/controllers/subscription.controller.js:getAvailablePlans
- Applied middleware (in declaration order): None declared in this router
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "query",
    "name": "userType",
    "schema": {
      "type": "string",
      "enum": [
        "tenant",
        "landlord",
        "both"
      ]
    },
    "description": "Filter plans by user type"
  },
  {
    "in": "query",
    "name": "page",
    "schema": {
      "type": "integer",
      "default": 1
    },
    "description": "Page number for pagination"
  },
  {
    "in": "query",
    "name": "limit",
    "schema": {
      "type": "integer",
      "default": 10
    },
    "description": "Number of items per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Available plans fetched successfully",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "message": {
              "type": "string"
            },
            "data": {
              "allOf": [
                {
                  "$ref": "#/components/schemas/PaginatedResponse"
                },
                {
                  "type": "object",
                  "properties": {
                    "items": {
                      "type": "array",
                      "items": {
                        "$ref": "#/components/schemas/SubscriptionPlan"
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
  }
}
```

## POST /api/v1/common/subscriptions/purchase

[Common] Purchase a subscription plan

- Route source: backend/src/modules/common/routes/subscription.routes.js:13
- Handler: backend/src/modules/common/controllers/subscription.controller.js:purchasePlan
- Applied middleware (in declaration order): `authMiddleware`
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
          "planId"
        ],
        "properties": {
          "planId": {
            "type": "integer",
            "description": "The ID of the plan to purchase"
          },
          "transactionId": {
            "type": "string",
            "description": "Payment gateway transaction ID"
          },
          "paymentMethod": {
            "type": "string",
            "description": "E.g., momo, stripe, admin_manual"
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
    "description": "Subscription plan purchased successfully"
  },
  "400": {
    "description": "User already has an active subscription plan"
  }
}
```

## GET /api/v1/common/support-contacts

Get public support contacts

- Route source: backend/src/modules/common/routes/supportContact.routes.js:5
- Handler: backend/src/modules/admin/controllers/supportContact.controller.js:getSupportContacts
- Applied middleware (in declaration order): None declared in this router

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Support contacts fetched successfully",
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
              "example": "Support contacts fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/SupportContact"
            }
          }
        }
      }
    }
  }
}
```

