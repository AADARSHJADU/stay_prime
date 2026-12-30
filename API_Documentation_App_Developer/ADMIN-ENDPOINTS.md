# ADMIN API reference

Base path: /api/v1. This file is generated from active Express route declarations. Headers, response envelopes and interpretation are in README.md.

## GET /api/v1/admin/activity-logs

- Route source: backend/src/modules/admin/routes/activityLog.routes.js:5
- Handler: backend/src/modules/admin/controllers/activityLog.controller.js:getActivityLogs
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/admin/activity-logs/:id

- Route source: backend/src/modules/admin/routes/activityLog.routes.js:7
- Handler: backend/src/modules/admin/controllers/activityLog.controller.js:deleteLog
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/admin/activity-logs/clear-all

- Route source: backend/src/modules/admin/routes/activityLog.routes.js:6
- Handler: backend/src/modules/admin/controllers/activityLog.controller.js:clearAllLogs
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/amenities

[Admin] Get all Amenities (paginated)

Returns a paginated list of amenities ordered by most recently created. Soft-deleted amenities are automatically excluded.


- Route source: backend/src/modules/admin/routes/amenities.routes.js:20
- Handler: backend/src/modules/admin/controllers/amenities.controller.js:getAmenities
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`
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
    "description": "Number of amenities per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Amenities fetched successfully",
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
              "example": "Amenities fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/AmenityPaginatedResponse"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Amenities fetched successfully",
          "data": {
            "items": [
              {
                "id": 1,
                "name": "WiFi",
                "icon": "src/uploads/icons/icon-1718700000000-111.webp",
                "createdAt": "2026-06-18T05:30:00.000Z",
                "updatedAt": "2026-06-18T05:30:00.000Z"
              },
              {
                "id": 2,
                "name": "Parking",
                "icon": null,
                "createdAt": "2026-06-18T05:25:00.000Z",
                "updatedAt": "2026-06-18T05:25:00.000Z"
              }
            ],
            "pagination": {
              "totalItems": 2,
              "totalPages": 1,
              "currentPage": 1,
              "itemsPerPage": 10,
              "hasNextPage": false,
              "hasPrevPage": false
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized — missing or invalid token"
  },
  "403": {
    "description": "Forbidden — admin role required"
  }
}
```

## POST /api/v1/admin/amenities

[Admin] Create a new Amenity

Creates a new amenity. Name must be unique (case-sensitive). Optionally upload an icon image (JPEG, PNG, WebP, SVG — max 5MB). The icon is automatically optimized and converted to WebP format.


- Route source: backend/src/modules/admin/routes/amenities.routes.js:26
- Handler: backend/src/modules/admin/controllers/amenities.controller.js:createAmenity
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('icon')`, `optimizeImage`, `validate(validateCreateAmenity)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "required": [
          "name"
        ],
        "properties": {
          "name": {
            "type": "string",
            "maxLength": 100,
            "example": "Swimming Pool"
          },
          "icon": {
            "type": "string",
            "format": "binary",
            "description": "Icon image file (JPEG, PNG, WebP, or SVG)"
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
    "description": "Amenity created successfully",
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
              "example": "Amenity created successfully"
            },
            "data": {
              "$ref": "#/components/schemas/Amenity"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Amenity created successfully",
          "data": {
            "id": 3,
            "name": "Swimming Pool",
            "icon": "src/uploads/icons/icon-1718700100000-999.webp",
            "createdAt": "2026-06-18T06:00:00.000Z",
            "updatedAt": "2026-06-18T06:00:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — name is required or too long"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "409": {
    "description": "Conflict — amenity with this name already exists"
  }
}
```

## DELETE /api/v1/admin/amenities/:id

[Admin] Soft-delete an Amenity

Soft-deletes the amenity by setting its `deletedAt` timestamp (paranoid mode). The record is retained in the database but excluded from all subsequent queries. This operation is irreversible through the API.


- Route source: backend/src/modules/admin/routes/amenities.routes.js:44
- Handler: backend/src/modules/admin/controllers/amenities.controller.js:deleteAmenity
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateDeleteAmenity)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The amenity ID to soft-delete",
    "example": 1
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Amenity deleted successfully",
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
              "example": "Amenity deleted successfully"
            },
            "data": {
              "nullable": true,
              "example": null
            }
          }
        },
        "example": {
          "success": true,
          "message": "Amenity deleted successfully",
          "data": null
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Amenity not found"
  }
}
```

## GET /api/v1/admin/amenities/:id

[Admin] Get a single Amenity by ID

Fetches one amenity by its primary key. Returns 404 if not found or soft-deleted.

- Route source: backend/src/modules/admin/routes/amenities.routes.js:23
- Handler: backend/src/modules/admin/controllers/amenities.controller.js:getAmenityById
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateGetAmenityById)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The amenity ID",
    "example": 1
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Amenity fetched successfully",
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
              "example": "Amenity fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/Amenity"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Amenity fetched successfully",
          "data": {
            "id": 1,
            "name": "WiFi",
            "icon": "src/uploads/icons/icon-1718700000000-111.webp",
            "createdAt": "2026-06-18T05:30:00.000Z",
            "updatedAt": "2026-06-18T05:30:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Amenity not found"
  }
}
```

## PUT /api/v1/admin/amenities/:id

[Admin] Update an existing Amenity

Updates name and/or icon of an existing amenity. All fields are optional — only supplied fields are updated. If a new icon is uploaded, the name conflict check is re-run.


- Route source: backend/src/modules/admin/routes/amenities.routes.js:35
- Handler: backend/src/modules/admin/controllers/amenities.controller.js:updateAmenity
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('icon')`, `optimizeImage`, `validate(validateUpdateAmenity)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The amenity ID to update",
    "example": 1
  }
]
```

**Request body from existing OpenAPI**

```json
{
  "content": {
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "properties": {
          "name": {
            "type": "string",
            "maxLength": 100,
            "example": "High-Speed WiFi"
          },
          "icon": {
            "type": "string",
            "format": "binary",
            "description": "New icon image file (JPEG, PNG, WebP, or SVG)"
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
    "description": "Amenity updated successfully",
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
              "example": "Amenity updated successfully"
            },
            "data": {
              "$ref": "#/components/schemas/Amenity"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Amenity updated successfully",
          "data": {
            "id": 1,
            "name": "High-Speed WiFi",
            "icon": "src/uploads/icons/icon-1718700200000-777.webp",
            "createdAt": "2026-06-18T05:30:00.000Z",
            "updatedAt": "2026-06-18T06:10:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer or name too long"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Amenity not found"
  },
  "409": {
    "description": "Conflict — another amenity with this name already exists"
  }
}
```

## GET /api/v1/admin/bookings/long-stay

- Route source: backend/src/modules/admin/routes/booking.routes.js:11
- Handler: backend/src/modules/admin/controllers/booking.controller.js:getLongStayBookings
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/bookings/payments/:paymentId/disburse

- Route source: backend/src/modules/admin/routes/booking.routes.js:12
- Handler: backend/src/modules/admin/controllers/booking.controller.js:retryLandlordPayout
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/bookings/short-stay

- Route source: backend/src/modules/admin/routes/booking.routes.js:10
- Handler: backend/src/modules/admin/controllers/booking.controller.js:getShortStayBookings
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/business-types

[Admin] Get all Business Types

- Route source: backend/src/modules/admin/routes/businessType.routes.js:19
- Handler: backend/src/modules/admin/controllers/businessType.controller.js:getBusinessTypes
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Business types fetched successfully",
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
              "type": "array",
              "items": {
                "$ref": "#/components/schemas/BusinessType"
              }
            }
          }
        }
      }
    }
  }
}
```

## POST /api/v1/admin/business-types

[Admin] Create a new Business Type

- Route source: backend/src/modules/admin/routes/businessType.routes.js:22
- Handler: backend/src/modules/admin/controllers/businessType.controller.js:createBusinessType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('icon')`, `optimizeImage`, `validate(validateCreateBusinessType)`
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
          "name"
        ],
        "properties": {
          "name": {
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
  "201": {
    "description": "Business type created successfully"
  }
}
```

## DELETE /api/v1/admin/business-types/:id

[Admin] Delete a Business Type

- Route source: backend/src/modules/admin/routes/businessType.routes.js:28
- Handler: backend/src/modules/admin/controllers/businessType.controller.js:deleteBusinessType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateDeleteBusinessType)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "id",
    "required": true,
    "schema": {
      "type": "integer"
    }
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Business type deleted successfully"
  }
}
```

## PUT /api/v1/admin/business-types/:id

[Admin] Update an existing Business Type

- Route source: backend/src/modules/admin/routes/businessType.routes.js:25
- Handler: backend/src/modules/admin/controllers/businessType.controller.js:updateBusinessType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('icon')`, `optimizeImage`, `validate(validateUpdateBusinessType)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "id",
    "required": true,
    "schema": {
      "type": "integer"
    }
  }
]
```

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "properties": {
          "name": {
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
    "description": "Business type updated successfully"
  }
}
```

## DELETE /api/v1/admin/contact-messages

- Route source: backend/src/modules/admin/routes/contactMessage.routes.js:29
- Handler: backend/src/modules/common/controllers/contact.controller.js:deleteBulkContactMessages
- Applied middleware (in declaration order): `auth`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/contact-messages

Get all contact messages (Admin Only)

Returns a sorted list of all contact inquiries submitted through the website.

- Route source: backend/src/modules/admin/routes/contactMessage.routes.js:8
- Handler: backend/src/modules/common/controllers/contact.controller.js:getContactMessages
- Applied middleware (in declaration order): `auth`, `roleMiddleware(roles.ADMIN)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Contact messages fetched successfully",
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
              "example": "Contact messages fetched successfully"
            },
            "data": {
              "type": "array",
              "items": {
                "$ref": "#/components/schemas/ContactMessage"
              }
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized (Token missing or invalid)"
  },
  "403": {
    "description": "Forbidden (User is not an Admin)"
  }
}
```

## DELETE /api/v1/admin/contact-messages/:id

- Route source: backend/src/modules/admin/routes/contactMessage.routes.js:22
- Handler: backend/src/modules/common/controllers/contact.controller.js:deleteContactMessage
- Applied middleware (in declaration order): `auth`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/contact-messages/:id/read

Mark a contact message as read (Admin Only)

- Route source: backend/src/modules/admin/routes/contactMessage.routes.js:15
- Handler: backend/src/modules/common/controllers/contact.controller.js:markMessageAsRead
- Applied middleware (in declaration order): `auth`, `roleMiddleware(roles.ADMIN)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The contact message ID"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Contact message marked as read",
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
              "example": "Contact message marked as read"
            },
            "data": {
              "$ref": "#/components/schemas/ContactMessage"
            }
          }
        }
      }
    }
  },
  "404": {
    "description": "Contact message not found"
  }
}
```

## GET /api/v1/admin/dashboard/stats

- Route source: backend/src/modules/admin/routes/dashboard.routes.js:10
- Handler: backend/src/modules/admin/controllers/dashboard.controller.js:getStats
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/faqs

- Route source: backend/src/modules/admin/routes/faq.routes.js:18
- Handler: backend/src/modules/admin/controllers/faq.controller.js:getFaqs
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateGetFaqs)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/faqs

- Route source: backend/src/modules/admin/routes/faq.routes.js:21
- Handler: backend/src/modules/admin/controllers/faq.controller.js:createFaq
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateCreateFaq)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/admin/faqs/:id

- Route source: backend/src/modules/admin/routes/faq.routes.js:27
- Handler: backend/src/modules/admin/controllers/faq.controller.js:deleteFaq
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateDeleteFaq)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/faqs/:id

- Route source: backend/src/modules/admin/routes/faq.routes.js:24
- Handler: backend/src/modules/admin/controllers/faq.controller.js:updateFaq
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateUpdateFaq)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/listing-types

[Admin] Get all Listing Types (paginated)

Returns a paginated list of listing types ordered by most recently created. Soft-deleted records are automatically excluded.


- Route source: backend/src/modules/admin/routes/listingType.routes.js:20
- Handler: backend/src/modules/admin/controllers/listingType.controller.js:getListingTypes
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`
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
    "description": "Number of items per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Listing types fetched successfully",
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
              "example": "Listing types fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/ListingTypePaginatedResponse"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Listing types fetched successfully",
          "data": {
            "items": [
              {
                "id": 1,
                "name": "Entire Place",
                "icon": "/uploads/icons/icon-1718700000000-111.webp",
                "createdAt": "2026-06-18T05:30:00.000Z",
                "updatedAt": "2026-06-18T05:30:00.000Z"
              },
              {
                "id": 2,
                "name": "Private Room",
                "icon": null,
                "createdAt": "2026-06-18T05:25:00.000Z",
                "updatedAt": "2026-06-18T05:25:00.000Z"
              }
            ],
            "pagination": {
              "totalItems": 2,
              "totalPages": 1,
              "currentPage": 1,
              "itemsPerPage": 10,
              "hasNextPage": false,
              "hasPrevPage": false
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized — missing or invalid token"
  },
  "403": {
    "description": "Forbidden — admin role required"
  }
}
```

## POST /api/v1/admin/listing-types

[Admin] Create a new Listing Type

Creates a new listing type. Name must be unique (case-sensitive). If a soft-deleted record with the same name exists, it will be restored instead of creating a new one. Optionally upload an icon image (JPEG, PNG, WebP, SVG — max 5MB). The icon is automatically optimized and converted to WebP format.


- Route source: backend/src/modules/admin/routes/listingType.routes.js:26
- Handler: backend/src/modules/admin/controllers/listingType.controller.js:createListingType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('icon')`, `optimizeImage`, `validate(validateCreateListingType)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "required": [
          "name"
        ],
        "properties": {
          "name": {
            "type": "string",
            "maxLength": 100,
            "example": "Shared Room"
          },
          "icon": {
            "type": "string",
            "format": "binary",
            "description": "Icon image file (JPEG, PNG, WebP, or SVG)"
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
    "description": "Listing type created successfully",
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
              "example": "Listing type created successfully"
            },
            "data": {
              "$ref": "#/components/schemas/ListingType"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Listing type created successfully",
          "data": {
            "id": 3,
            "name": "Shared Room",
            "icon": "/uploads/icons/icon-1718700100000-999.webp",
            "createdAt": "2026-06-18T06:00:00.000Z",
            "updatedAt": "2026-06-18T06:00:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — name is required or too long"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "409": {
    "description": "Conflict — listing type with this name already exists"
  }
}
```

## DELETE /api/v1/admin/listing-types/:id

[Admin] Soft-delete a Listing Type

Soft-deletes the listing type by setting its `deletedAt` timestamp (paranoid mode). The record is retained in the database but excluded from all subsequent queries. Creating a listing type with the same name later will restore this record.


- Route source: backend/src/modules/admin/routes/listingType.routes.js:44
- Handler: backend/src/modules/admin/controllers/listingType.controller.js:deleteListingType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateDeleteListingType)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The listing type ID to soft-delete",
    "example": 1
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Listing type deleted successfully",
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
              "example": "Listing type deleted successfully"
            },
            "data": {
              "nullable": true,
              "example": null
            }
          }
        },
        "example": {
          "success": true,
          "message": "Listing type deleted successfully",
          "data": null
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Listing type not found"
  }
}
```

## GET /api/v1/admin/listing-types/:id

[Admin] Get a single Listing Type by ID

Fetches one listing type by its primary key. Returns 404 if not found or soft-deleted.

- Route source: backend/src/modules/admin/routes/listingType.routes.js:23
- Handler: backend/src/modules/admin/controllers/listingType.controller.js:getListingTypeById
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateGetListingTypeById)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The listing type ID",
    "example": 1
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Listing type fetched successfully",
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
              "example": "Listing type fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/ListingType"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Listing type fetched successfully",
          "data": {
            "id": 1,
            "name": "Entire Place",
            "icon": "/uploads/icons/icon-1718700000000-111.webp",
            "createdAt": "2026-06-18T05:30:00.000Z",
            "updatedAt": "2026-06-18T05:30:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Listing type not found"
  }
}
```

## PUT /api/v1/admin/listing-types/:id

[Admin] Update an existing Listing Type

Updates name and/or icon of an existing listing type. All fields are optional — only supplied fields are updated. If a new icon is uploaded, the old icon file is automatically deleted from disk.


- Route source: backend/src/modules/admin/routes/listingType.routes.js:35
- Handler: backend/src/modules/admin/controllers/listingType.controller.js:updateListingType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('icon')`, `optimizeImage`, `validate(validateUpdateListingType)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The listing type ID to update",
    "example": 1
  }
]
```

**Request body from existing OpenAPI**

```json
{
  "content": {
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "properties": {
          "name": {
            "type": "string",
            "maxLength": 100,
            "example": "Private Room"
          },
          "icon": {
            "type": "string",
            "format": "binary",
            "description": "New icon image file (JPEG, PNG, WebP, or SVG)"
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
    "description": "Listing type updated successfully",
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
              "example": "Listing type updated successfully"
            },
            "data": {
              "$ref": "#/components/schemas/ListingType"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Listing type updated successfully",
          "data": {
            "id": 1,
            "name": "Private Room",
            "icon": "/uploads/icons/icon-1718700200000-777.webp",
            "createdAt": "2026-06-18T05:30:00.000Z",
            "updatedAt": "2026-06-18T06:10:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer or name too long"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Listing type not found"
  },
  "409": {
    "description": "Conflict — another listing type with this name already exists"
  }
}
```

## GET /api/v1/admin/listings

- Route source: backend/src/modules/admin/routes/listing.routes.js:25
- Handler: backend/src/modules/admin/controllers/listing.controller.js:getListings
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/listings

- Route source: backend/src/modules/admin/routes/listing.routes.js:16
- Handler: backend/src/modules/admin/controllers/listing.controller.js:createListing
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`, `upload.fields([{ name: 'images', maxCount: 20 }, { name: 'authority_document', maxCount: 1 }])`, `optimizeImage`, `validate(validateCreateListing)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/admin/listings/:id

- Route source: backend/src/modules/admin/routes/listing.routes.js:34
- Handler: backend/src/modules/admin/controllers/listing.controller.js:deleteListing
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/listings/:id

- Route source: backend/src/modules/admin/routes/listing.routes.js:28
- Handler: backend/src/modules/admin/controllers/listing.controller.js:getListingDetails
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/listings/:id/approve

- Route source: backend/src/modules/admin/routes/listing.routes.js:31
- Handler: backend/src/modules/admin/controllers/listing.controller.js:approveListing
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/listings/:id/featured

- Route source: backend/src/modules/admin/routes/listing.routes.js:29
- Handler: backend/src/modules/admin/controllers/listing.controller.js:toggleFeatured
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/listings/:id/reject

- Route source: backend/src/modules/admin/routes/listing.routes.js:32
- Handler: backend/src/modules/admin/controllers/listing.controller.js:rejectListing
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/listings/:id/sale-documents

- Route source: backend/src/modules/admin/routes/listing.routes.js:26
- Handler: backend/src/modules/admin/controllers/listing.controller.js:getSaleDocuments
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/listings/:id/sale-documents/:documentId

- Route source: backend/src/modules/admin/routes/listing.routes.js:27
- Handler: backend/src/modules/admin/controllers/listing.controller.js:getSaleDocument
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PATCH /api/v1/admin/listings/:id/sale-visibility

- Route source: backend/src/modules/admin/routes/listing.routes.js:33
- Handler: backend/src/modules/admin/controllers/listing.controller.js:setSaleVisibility
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/listings/:id/trending

- Route source: backend/src/modules/admin/routes/listing.routes.js:30
- Handler: backend/src/modules/admin/controllers/listing.controller.js:toggleTrending
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/listings/stats

- Route source: backend/src/modules/admin/routes/listing.routes.js:24
- Handler: backend/src/modules/admin/controllers/listing.controller.js:getListingStats
- Applied middleware (in declaration order): `protect`, `restrictTo('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/notifications

- Route source: backend/src/modules/admin/routes/notification.routes.js:10
- Handler: backend/src/modules/admin/controllers/notification.controller.js:getNotifications
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/notifications/:id/read

- Route source: backend/src/modules/admin/routes/notification.routes.js:12
- Handler: backend/src/modules/admin/controllers/notification.controller.js:markAsRead
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/admin/notifications/clear

- Route source: backend/src/modules/admin/routes/notification.routes.js:13
- Handler: backend/src/modules/admin/controllers/notification.controller.js:clearAll
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/notifications/read-all

- Route source: backend/src/modules/admin/routes/notification.routes.js:11
- Handler: backend/src/modules/admin/controllers/notification.controller.js:markAllAsRead
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/onboardings

[Admin] Get all landlord onboardings

- Route source: backend/src/modules/admin/routes/onboarding.routes.js:12
- Handler: backend/src/modules/admin/controllers/onboarding.controller.js:getAllOnboardings
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(getAllOnboardingsValidator)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "query",
    "name": "page",
    "schema": {
      "type": "integer"
    },
    "description": "Page number"
  },
  {
    "in": "query",
    "name": "limit",
    "schema": {
      "type": "integer"
    },
    "description": "Items per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Successful response"
  }
}
```

## GET /api/v1/admin/onboardings/:id

[Admin] Get landlord onboarding by ID

- Route source: backend/src/modules/admin/routes/onboarding.routes.js:14
- Handler: backend/src/modules/admin/controllers/onboarding.controller.js:getOnboardingById
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(getOnboardingByIdValidator)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "id",
    "required": true,
    "schema": {
      "type": "integer"
    }
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Successful response"
  },
  "404": {
    "description": "Not found"
  }
}
```

## GET /api/v1/admin/onboardings/:id/documents/:field

- Route source: backend/src/modules/admin/routes/onboarding.routes.js:13
- Handler: backend/src/modules/admin/controllers/onboarding.controller.js:getPrivateDocument
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(getOnboardingByIdValidator)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/onboardings/:id/status

[Admin] Update landlord onboarding status

- Route source: backend/src/modules/admin/routes/onboarding.routes.js:15
- Handler: backend/src/modules/admin/controllers/onboarding.controller.js:updateOnboardingStatus
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate([...getOnboardingByIdValidator, ...updateOnboardingStatusValidator])`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "id",
    "required": true,
    "schema": {
      "type": "integer"
    }
  }
]
```

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "required": [
          "status"
        ],
        "properties": {
          "status": {
            "type": "string",
            "enum": [
              "pending",
              "approved",
              "rejected"
            ],
            "example": "approved"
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
    "description": "Onboarding status updated successfully"
  },
  "400": {
    "description": "Validation error"
  },
  "404": {
    "description": "Not found"
  }
}
```

## GET /api/v1/admin/payment-config

- Route source: backend/src/modules/admin/routes/paymentConfig.routes.js:10
- Handler: backend/src/modules/admin/controllers/paymentConfig.controller.js:getConfig
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/payment-config

- Route source: backend/src/modules/admin/routes/paymentConfig.routes.js:11
- Handler: backend/src/modules/admin/controllers/paymentConfig.controller.js:updateConfig
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/payment-config/verify/campay

- Route source: backend/src/modules/admin/routes/paymentConfig.routes.js:15
- Handler: backend/src/modules/admin/controllers/paymentConfig.controller.js:verifyCampay
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/payment-config/verify/mtn

- Route source: backend/src/modules/admin/routes/paymentConfig.routes.js:13
- Handler: backend/src/modules/admin/controllers/paymentConfig.controller.js:verifyMtn
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/payment-config/verify/orange-pay

- Route source: backend/src/modules/admin/routes/paymentConfig.routes.js:14
- Handler: backend/src/modules/admin/controllers/paymentConfig.controller.js:verifyOrangePay
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/payment-config/verify/stripe

- Route source: backend/src/modules/admin/routes/paymentConfig.routes.js:12
- Handler: backend/src/modules/admin/controllers/paymentConfig.controller.js:verifyStripe
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/privacy-policies

- Route source: backend/src/modules/admin/routes/privacyPolicy.routes.js:15
- Handler: createNewVersion
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`, `validate(validateCreatePolicy)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/admin/privacy-policies/:type

- Route source: backend/src/modules/admin/routes/privacyPolicy.routes.js:12
- Handler: getHistory
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`, `validate(validateGetHistory)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/admin/profile/me

- Route source: backend/src/modules/admin/routes/profile.routes.js:10
- Handler: backend/src/modules/admin/controllers/profile.controller.js:getAdminProfile
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/profile/me

- Route source: backend/src/modules/admin/routes/profile.routes.js:11
- Handler: backend/src/modules/admin/controllers/profile.controller.js:updateAdminProfile
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/property-types

[Admin] Get all Property Types (paginated)

Returns a paginated list of property types ordered by most recently created. Soft-deleted records are automatically excluded.


- Route source: backend/src/modules/admin/routes/propertyType.routes.js:20
- Handler: backend/src/modules/admin/controllers/propertyType.controller.js:getPropertyTypes
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`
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
    "description": "Number of items per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Property types fetched successfully",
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
              "example": "Property types fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/PropertyTypePaginatedResponse"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Property types fetched successfully",
          "data": {
            "items": [
              {
                "id": 1,
                "name": "Apartment",
                "icon": "/uploads/icons/icon-1718700000000-111.webp",
                "createdAt": "2026-06-18T05:30:00.000Z",
                "updatedAt": "2026-06-18T05:30:00.000Z"
              },
              {
                "id": 2,
                "name": "Villa",
                "icon": null,
                "createdAt": "2026-06-18T05:25:00.000Z",
                "updatedAt": "2026-06-18T05:25:00.000Z"
              }
            ],
            "pagination": {
              "totalItems": 2,
              "totalPages": 1,
              "currentPage": 1,
              "itemsPerPage": 10,
              "hasNextPage": false,
              "hasPrevPage": false
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized — missing or invalid token"
  },
  "403": {
    "description": "Forbidden — admin role required"
  }
}
```

## POST /api/v1/admin/property-types

[Admin] Create a new Property Type

Creates a new property type. Name must be unique (case-sensitive). If a soft-deleted record with the same name exists, it will be restored instead of creating a new one. Optionally upload an icon image (JPEG, PNG, WebP, SVG — max 5MB). The icon is automatically optimized and converted to WebP format.


- Route source: backend/src/modules/admin/routes/propertyType.routes.js:26
- Handler: backend/src/modules/admin/controllers/propertyType.controller.js:createPropertyType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('icon')`, `optimizeImage`, `validate(validateCreatePropertyType)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "required": [
          "name"
        ],
        "properties": {
          "name": {
            "type": "string",
            "maxLength": 100,
            "example": "Studio"
          },
          "icon": {
            "type": "string",
            "format": "binary",
            "description": "Icon image file (JPEG, PNG, WebP, or SVG)"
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
    "description": "Property type created successfully",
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
              "example": "Property type created successfully"
            },
            "data": {
              "$ref": "#/components/schemas/PropertyType"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Property type created successfully",
          "data": {
            "id": 3,
            "name": "Studio",
            "icon": "/uploads/icons/icon-1718700100000-999.webp",
            "createdAt": "2026-06-18T06:00:00.000Z",
            "updatedAt": "2026-06-18T06:00:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — name is required or too long"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "409": {
    "description": "Conflict — property type with this name already exists"
  }
}
```

## DELETE /api/v1/admin/property-types/:id

[Admin] Soft-delete a Property Type

Soft-deletes the property type by setting its `deletedAt` timestamp (paranoid mode). The record is retained in the database but excluded from all subsequent queries. Creating a property type with the same name later will restore this record.


- Route source: backend/src/modules/admin/routes/propertyType.routes.js:44
- Handler: backend/src/modules/admin/controllers/propertyType.controller.js:deletePropertyType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateDeletePropertyType)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The property type ID to soft-delete",
    "example": 1
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Property type deleted successfully",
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
              "example": "Property type deleted successfully"
            },
            "data": {
              "nullable": true,
              "example": null
            }
          }
        },
        "example": {
          "success": true,
          "message": "Property type deleted successfully",
          "data": null
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Property type not found"
  }
}
```

## GET /api/v1/admin/property-types/:id

[Admin] Get a single Property Type by ID

Fetches one property type by its primary key. Returns 404 if not found or soft-deleted.

- Route source: backend/src/modules/admin/routes/propertyType.routes.js:23
- Handler: backend/src/modules/admin/controllers/propertyType.controller.js:getPropertyTypeById
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `validate(validateGetPropertyTypeById)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The property type ID",
    "example": 1
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Property type fetched successfully",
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
              "example": "Property type fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/PropertyType"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Property type fetched successfully",
          "data": {
            "id": 1,
            "name": "Apartment",
            "icon": "/uploads/icons/icon-1718700000000-111.webp",
            "createdAt": "2026-06-18T05:30:00.000Z",
            "updatedAt": "2026-06-18T05:30:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Property type not found"
  }
}
```

## PUT /api/v1/admin/property-types/:id

[Admin] Update an existing Property Type

Updates name and/or icon of an existing property type. All fields are optional — only supplied fields are updated. If a new icon is uploaded, the old icon file is automatically deleted from disk.


- Route source: backend/src/modules/admin/routes/propertyType.routes.js:35
- Handler: backend/src/modules/admin/controllers/propertyType.controller.js:updatePropertyType
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('icon')`, `optimizeImage`, `validate(validateUpdatePropertyType)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
    "description": "The property type ID to update",
    "example": 1
  }
]
```

**Request body from existing OpenAPI**

```json
{
  "content": {
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "properties": {
          "name": {
            "type": "string",
            "maxLength": 100,
            "example": "Luxury Apartment"
          },
          "icon": {
            "type": "string",
            "format": "binary",
            "description": "New icon image file (JPEG, PNG, WebP, or SVG)"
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
    "description": "Property type updated successfully",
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
              "example": "Property type updated successfully"
            },
            "data": {
              "$ref": "#/components/schemas/PropertyType"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Property type updated successfully",
          "data": {
            "id": 1,
            "name": "Luxury Apartment",
            "icon": "/uploads/icons/icon-1718700200000-777.webp",
            "createdAt": "2026-06-18T05:30:00.000Z",
            "updatedAt": "2026-06-18T06:10:00.000Z"
          }
        }
      }
    }
  },
  "400": {
    "description": "Validation error — id must be an integer or name too long"
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden — admin role required"
  },
  "404": {
    "description": "Property type not found"
  },
  "409": {
    "description": "Conflict — another property type with this name already exists"
  }
}
```

## DELETE /api/v1/admin/recent-activities

- Route source: backend/src/modules/admin/routes/recentActivity.routes.js:10
- Handler: backend/src/modules/admin/controllers/recentActivity.controller.js:clearAllActivities
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/recent-activities

- Route source: backend/src/modules/admin/routes/recentActivity.routes.js:9
- Handler: backend/src/modules/admin/controllers/recentActivity.controller.js:getRecentActivities
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/sale-reports

- Route source: backend/src/modules/admin/routes/saleReport.routes.js:11
- Handler: asyncHandler(async (req, res) => { const where = ['open', 'reviewed', 'dismissed'].includes(req.query.status) ? { status: req.query.status } : {}; if (req.query.listingKind) { if (!['sale', 'rent', 'short_stay', 'long_stay'].includes(req.query.listingKind)) throw new ApiError(400, 'Invalid listing type'); where['$listing.purpose$'] = req.query.listingKind === 'sale' ? 'sale' : 'rent'; if (['short_stay', 'long_stay'].includes(req.query.listingKind)) where['$listing.stayType$'] = req.query.listingKind; } if (req.query.propertyTypeId) { const propertyTypeId = Number(req.query.propertyTypeId); if (!Number.isSafeInteger(propertyTypeId) || propertyTypeId < 1) throw new ApiError(400, 'Invalid property type'); where['$listing.propertyTypeId$'] = propertyTypeId; } const search = typeof req.query.search === 'string' ? req.query.search.trim().slice(0, 100) : ''; if (search) { const pattern = `%${search}%`; where[Op.or] = [ { reason: { [Op.like]: pattern } }, { details: { [Op.like]: pattern } }, { '$listing.title$': { [Op.like]: pattern } }, { '$listing.listingId$': { [Op.like]: pattern } }, { '$reporter.name$': { [Op.like]: pattern } }, ]; } const page = Math.max(1, Number.parseInt(req.query.page, 10) || 1); const limit = Math.min(100, Math.max(1, Number.parseInt(req.query.limit, 10) || 20)); const direction = req.query.sort === 'oldest' ? 'ASC' : 'DESC'; const result = await SaleListingReport.findAndCountAll({ where, include: [{ association: 'listing', attributes: ['id', 'listingId', 'title', 'purpose', 'isActive'] }, { association: 'reporter', attributes: ['id', 'name'] }], order: [['createdAt', direction], ['id', direction]], limit, offset: (page - 1) * limit, subQuery: false }); res.json({ success: true, data: { items: result.rows, totalItems: result.count, page, limit } }); })
- Applied middleware (in declaration order): `protect`, `role('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## PATCH /api/v1/admin/sale-reports/:id

- Route source: backend/src/modules/admin/routes/saleReport.routes.js:40
- Handler: asyncHandler(async (req, res) => { if (!['reviewed', 'dismissed'].includes(req.body.status)) throw new ApiError(400, 'Invalid report status'); const report = await SaleListingReport.findByPk(req.params.id); if (!report) throw new ApiError(404, 'Report not found'); await report.update({ status: req.body.status }); res.json({ success: true, data: report }); })
- Applied middleware (in declaration order): `protect`, `role('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/admin/social-links

- Route source: backend/src/modules/admin/routes/socialLink.routes.js:8
- Handler: backend/src/modules/admin/controllers/socialLink.controller.js:getSocialLinks
- Applied middleware (in declaration order): `auth`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/social-links

- Route source: backend/src/modules/admin/routes/socialLink.routes.js:9
- Handler: backend/src/modules/admin/controllers/socialLink.controller.js:updateSocialLinks
- Applied middleware (in declaration order): `auth`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/subscriptions

[Admin] Get all subscription plans

- Route source: backend/src/modules/admin/routes/subscription.routes.js:11
- Handler: backend/src/modules/admin/controllers/subscription.controller.js:getAllPlans
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`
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
    "description": "Subscription plans fetched successfully",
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

## POST /api/v1/admin/subscriptions

[Admin] Create a new subscription plan

- Route source: backend/src/modules/admin/routes/subscription.routes.js:12
- Handler: backend/src/modules/admin/controllers/subscription.controller.js:createPlan
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`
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
          "name",
          "price",
          "durationDays"
        ],
        "properties": {
          "name": {
            "type": "string"
          },
          "description": {
            "type": "string"
          },
          "price": {
            "type": "number"
          },
          "durationDays": {
            "type": "integer"
          },
          "userType": {
            "type": "string",
            "enum": [
              "tenant",
              "landlord",
              "both"
            ],
            "default": "both"
          },
          "isActive": {
            "type": "boolean",
            "default": true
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
    "description": "Subscription plan created successfully"
  }
}
```

## DELETE /api/v1/admin/subscriptions/:id

[Admin] Delete/Deactivate a subscription plan

- Route source: backend/src/modules/admin/routes/subscription.routes.js:14
- Handler: backend/src/modules/admin/controllers/subscription.controller.js:deletePlan
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "id",
    "required": true,
    "schema": {
      "type": "integer"
    }
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Subscription plan deleted successfully"
  }
}
```

## PUT /api/v1/admin/subscriptions/:id

[Admin] Update an existing subscription plan

- Route source: backend/src/modules/admin/routes/subscription.routes.js:13
- Handler: backend/src/modules/admin/controllers/subscription.controller.js:updatePlan
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "id",
    "required": true,
    "schema": {
      "type": "integer"
    }
  }
]
```

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "properties": {
          "name": {
            "type": "string"
          },
          "description": {
            "type": "string"
          },
          "price": {
            "type": "number"
          },
          "durationDays": {
            "type": "integer"
          },
          "userType": {
            "type": "string",
            "enum": [
              "tenant",
              "landlord",
              "both"
            ]
          },
          "isActive": {
            "type": "boolean"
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
    "description": "Subscription plan updated successfully"
  }
}
```

## GET /api/v1/admin/subscriptions/stats

- Route source: backend/src/modules/admin/routes/subscription.routes.js:17
- Handler: backend/src/modules/admin/controllers/subscription.controller.js:getStats
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/subscriptions/transactions

- Route source: backend/src/modules/admin/routes/subscription.routes.js:20
- Handler: backend/src/modules/admin/controllers/subscription.controller.js:getAllTransactions
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/subscriptions/transactions/:id

- Route source: backend/src/modules/admin/routes/subscription.routes.js:21
- Handler: backend/src/modules/admin/controllers/subscription.controller.js:getTransactionById
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/subscriptions/user-subscriptions

- Route source: backend/src/modules/admin/routes/subscription.routes.js:24
- Handler: backend/src/modules/admin/controllers/subscription.controller.js:getAllUserSubscriptions
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/support-contacts

Get support contacts

- Route source: backend/src/modules/admin/routes/supportContact.routes.js:14
- Handler: backend/src/modules/admin/controllers/supportContact.controller.js:getSupportContacts
- Applied middleware (in declaration order): `auth`, `roleMiddleware(roles.ADMIN)`
- OpenAPI security: `[{"bearerAuth":[]}]`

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

## PUT /api/v1/admin/support-contacts

Update support contacts

- Route source: backend/src/modules/admin/routes/supportContact.routes.js:21
- Handler: backend/src/modules/admin/controllers/supportContact.controller.js:updateSupportContacts
- Applied middleware (in declaration order): `auth`, `roleMiddleware(roles.ADMIN)`, `validate(validateSupportContacts)`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "application/json": {
      "schema": {
        "type": "object",
        "properties": {
          "phoneHeaderTitle": {
            "type": "string"
          },
          "phoneHeaderSubtitle": {
            "type": "string"
          },
          "emailTitle": {
            "type": "string"
          },
          "emailSubtitle": {
            "type": "string"
          },
          "emailAddress": {
            "type": "string"
          },
          "phones": {
            "type": "array",
            "items": {
              "type": "object",
              "properties": {
                "number": {
                  "type": "string"
                },
                "label": {
                  "type": "string"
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

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Support contacts updated successfully",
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
              "example": "Support contacts updated successfully"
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

## POST /api/v1/admin/terms-conditions

- Route source: backend/src/modules/admin/routes/termsCondition.routes.js:15
- Handler: createNewVersion
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`, `validate(validateCreateTerms)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/admin/terms-conditions/:type

- Route source: backend/src/modules/admin/routes/termsCondition.routes.js:12
- Handler: getHistory
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware(roles.ADMIN)`, `validate(validateGetHistory)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/admin/users

- Route source: backend/src/modules/admin/routes/user.routes.js:13
- Handler: backend/src/modules/admin/controllers/user.controller.js:getUsers
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/admin/users

- Route source: backend/src/modules/admin/routes/user.routes.js:15
- Handler: backend/src/modules/admin/controllers/user.controller.js:createUser
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('profile_pic')`, `optimizeImage`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## DELETE /api/v1/admin/users/:id

- Route source: backend/src/modules/admin/routes/user.routes.js:18
- Handler: backend/src/modules/admin/controllers/user.controller.js:deleteUser
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/admin/users/:id

- Route source: backend/src/modules/admin/routes/user.routes.js:14
- Handler: backend/src/modules/admin/controllers/user.controller.js:getUser
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/users/:id

- Route source: backend/src/modules/admin/routes/user.routes.js:16
- Handler: backend/src/modules/admin/controllers/user.controller.js:updateUser
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`, `upload.single('profile_pic')`, `optimizeImage`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/admin/users/:id/reset-password

- Route source: backend/src/modules/admin/routes/user.routes.js:17
- Handler: backend/src/modules/admin/controllers/user.controller.js:resetPassword
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('admin')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

