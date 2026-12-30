# LANDLORD API reference

Base path: /api/v1. This file is generated from active Express route declarations. Headers, response envelopes and interpretation are in README.md.

## GET /api/v1/landlord/amenities

[Landlord] Get all Amenities

Returns the full list of available amenities ordered alphabetically by name. Intended for use in property listing forms (e.g. checkboxes/multi-select). Soft-deleted amenities are automatically excluded.


- Route source: backend/src/modules/landlord/routes/amenities.routes.js:11
- Handler: backend/src/modules/landlord/controllers/amenities.controller.js:getAmenities
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
              "type": "array",
              "items": {
                "$ref": "#/components/schemas/Amenity"
              }
            }
          }
        },
        "example": {
          "success": true,
          "message": "Amenities fetched successfully",
          "data": [
            {
              "id": 1,
              "name": "Air Conditioning",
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
            },
            {
              "id": 3,
              "name": "WiFi",
              "icon": "src/uploads/icons/icon-1718700100000-222.webp",
              "createdAt": "2026-06-18T05:20:00.000Z",
              "updatedAt": "2026-06-18T05:20:00.000Z"
            }
          ]
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized — missing or invalid token"
  },
  "403": {
    "description": "Forbidden — landlord role required"
  }
}
```

## GET /api/v1/landlord/bookings

Get all bookings for landlord's listings

Retrieves a paginated list of bookings made on properties owned by the currently authenticated landlord. Includes listing details, tenant contact info, and payment info.

- Route source: backend/src/modules/landlord/routes/booking.routes.js:12
- Handler: backend/src/modules/landlord/controllers/booking.controller.js:getListingBookings
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`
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
    "description": "Page number"
  },
  {
    "in": "query",
    "name": "limit",
    "schema": {
      "type": "integer",
      "default": 10
    },
    "description": "Number of records per page"
  },
  {
    "in": "query",
    "name": "stayType",
    "schema": {
      "type": "string",
      "enum": [
        "short_stay",
        "long_stay"
      ],
      "default": "short_stay"
    },
    "description": "Filter bookings by stay type (short_stay for digital payments, long_stay for manual property payments)"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Successfully retrieved bookings",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "status": {
              "type": "string",
              "example": "success"
            },
            "message": {
              "type": "string",
              "example": "Bookings fetched successfully"
            },
            "data": {
              "type": "object",
              "properties": {
                "totalItems": {
                  "type": "integer",
                  "example": 2
                },
                "items": {
                  "type": "array",
                  "items": {
                    "$ref": "#/components/schemas/Booking"
                  }
                },
                "totalPages": {
                  "type": "integer",
                  "example": 1
                },
                "currentPage": {
                  "type": "integer",
                  "example": 1
                }
              }
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized (Token missing or invalid)"
  }
}
```

## GET /api/v1/landlord/business-types

[Landlord] Get all Business Types

- Route source: backend/src/modules/landlord/routes/businessType.routes.js:7
- Handler: backend/src/modules/landlord/controllers/businessType.controller.js:getBusinessTypes
- Applied middleware (in declaration order): None declared in this router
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

## GET /api/v1/landlord/faqs

- Route source: backend/src/modules/landlord/routes/faq.routes.js:6
- Handler: backend/src/modules/landlord/controllers/faq.controller.js:getLandlordFaqs
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/landlord/listing-types

[Landlord] Get all Listing Types

Returns the full list of available listing types ordered alphabetically by name. Intended for use in property listing forms (e.g. dropdown/select). Soft-deleted records are automatically excluded.


- Route source: backend/src/modules/landlord/routes/listingType.routes.js:11
- Handler: backend/src/modules/landlord/controllers/listingType.controller.js:getListingTypes
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
              "type": "array",
              "items": {
                "$ref": "#/components/schemas/ListingType"
              }
            }
          }
        },
        "example": {
          "success": true,
          "message": "Listing types fetched successfully",
          "data": [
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
            },
            {
              "id": 3,
              "name": "Shared Room",
              "icon": "/uploads/icons/icon-1718700100000-222.webp",
              "createdAt": "2026-06-18T05:20:00.000Z",
              "updatedAt": "2026-06-18T05:20:00.000Z"
            }
          ]
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized — missing or invalid token"
  },
  "403": {
    "description": "Forbidden — landlord role required"
  }
}
```

## GET /api/v1/landlord/listings

[Landlord] Get my listings (paginated)

Returns paginated listings owned by the authenticated landlord. Each listing includes the main image (if any), `listingType` and `propertyType` (id, name, icon). Filter by status or archive status using the `filter` query parameter.

- Route source: backend/src/modules/landlord/routes/listing.routes.js:23
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:getListings
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`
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
  },
  {
    "in": "query",
    "name": "filter",
    "schema": {
      "type": "string",
      "enum": [
        "pending",
        "approved",
        "rejected",
        "archived"
      ]
    },
    "description": "Filter listings by status (pending, approved, rejected) or archive status (archived). If not provided, returns all listings."
  },
  {
    "in": "query",
    "name": "sort",
    "schema": {
      "type": "string",
      "enum": [
        "newest",
        "oldest"
      ],
      "default": "newest"
    },
    "description": "Sort listings by creation date (newest or oldest)."
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Listings fetched successfully",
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
              "example": "Listings fetched successfully"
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
                      "example": 35
                    },
                    "totalPages": {
                      "type": "integer",
                      "example": 4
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
                      "example": true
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
        },
        "example": {
          "success": true,
          "message": "Listings fetched successfully",
          "data": {
            "items": [
              {
                "id": 1,
                "listingId": "HL7A3KX9MPQ",
                "title": "Spacious 2 BHK apartment",
                "address1": "12 MG Road",
                "city": "Delhi",
                "state": "Delhi",
                "pincode": 110001,
                "roomDetails": 2,
                "bathrooms": 2,
                "enquiryId": {
                  "type": "integer",
                  "nullable": true,
                  "example": null
                },
                "stayType": "long_stay",
                "furnishingStatus": "furnished",
                "propertyArea": 1200.5,
                "rentPrice": 25000,
                "amenityIds": [
                  1,
                  2
                ],
                "isFeatured": false,
                "isTrending": false,
                "images": [
                  {
                    "id": 10,
                    "imageUrl": "/uploads/property_images/images-1718700000000-123456789.webp",
                    "sortOrder": 0,
                    "isMain": true
                  }
                ],
                "listingType": {
                  "id": 1,
                  "name": "Entire Place",
                  "icon": "/uploads/icons/icon-1718700000000-111.webp"
                },
                "propertyType": {
                  "id": 2,
                  "name": "Apartment",
                  "icon": "/uploads/icons/icon-1718700100000-222.webp"
                }
              }
            ],
            "pagination": {
              "totalItems": 35,
              "totalPages": 4,
              "currentPage": 1,
              "itemsPerPage": 10,
              "hasNextPage": true,
              "hasPrevPage": false
            }
          }
        }
      }
    }
  }
}
```

## POST /api/v1/landlord/listings

[Landlord] Create a new listing

Creates a new listing and uploads up to 20 property images in one request. The listing record is created first, then images are saved with the resulting listing ID.

- Route source: backend/src/modules/landlord/routes/listing.routes.js:14
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:createListing
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `upload.fields([{ name: 'images', maxCount: 20 }, { name: 'authority_document', maxCount: 1 }])`, `optimizeImage`, `validate(validateCreateListing)`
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
          "propertyTypeId",
          "listingTypeId",
          "address1",
          "latitude1",
          "longitude1",
          "city",
          "state",
          "pincode",
          "roomDetails",
          "bathrooms",
          "furnishingStatus",
          "propertyArea",
          "rentPrice",
          "availableFrom"
        ],
        "properties": {
          "title": {
            "type": "string"
          },
          "about": {
            "type": "string"
          },
          "propertyTypeId": {
            "type": "integer"
          },
          "listingTypeId": {
            "type": "integer"
          },
          "address1": {
            "type": "string"
          },
          "address2": {
            "type": "string"
          },
          "latitude1": {
            "type": "number",
            "format": "float"
          },
          "longitude1": {
            "type": "number",
            "format": "float"
          },
          "latitude2": {
            "type": "number",
            "format": "float"
          },
          "longitude2": {
            "type": "number",
            "format": "float"
          },
          "city": {
            "type": "string"
          },
          "state": {
            "type": "string"
          },
          "pincode": {
            "type": "string"
          },
          "country": {
            "type": "string"
          },
          "roomDetails": {
            "type": "string"
          },
          "bathrooms": {
            "type": "integer"
          },
          "enquiryId": {
            "type": "integer",
            "nullable": true,
            "example": null
          },
          "stayType": {
            "type": "string",
            "enum": [
              "long_stay",
              "short_stay"
            ]
          },
          "furnishingStatus": {
            "type": "string",
            "enum": [
              "furnished",
              "unfurnished",
              "semi-furnished"
            ]
          },
          "propertyArea": {
            "type": "number",
            "format": "float"
          },
          "propertyUnit": {
            "type": "string"
          },
          "rentPrice": {
            "type": "number",
            "format": "float"
          },
          "rentPriceUnit": {
            "type": "string",
            "enum": [
              "per_month",
              "per_year",
              "per_week",
              "per_day"
            ]
          },
          "securityDeposit": {
            "type": "number",
            "format": "float"
          },
          "availableFrom": {
            "type": "string",
            "format": "date"
          },
          "amenityIds": {
            "type": "array",
            "items": {
              "type": "integer"
            }
          },
          "images": {
            "type": "array",
            "items": {
              "type": "string",
              "format": "binary"
            },
            "description": "Upload up to 20 property images"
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
    "description": "Listing created successfully",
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
              "example": "Listing created successfully"
            },
            "data": {
              "$ref": "#/components/schemas/Listing"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Listing created successfully",
          "data": {
            "id": 1,
            "listingId": "HL7A3KX9MPQ",
            "title": "Spacious 2 BHK apartment",
            "about": "A fully furnished apartment near the metro.",
            "address1": "12 MG Road",
            "address2": "Near Central Mall",
            "latitude1": 28.7041,
            "longitude1": 77.1025,
            "city": "Delhi",
            "state": "Delhi",
            "pincode": 110001,
            "country": "India",
            "roomDetails": 2,
            "bathrooms": 2,
            "enquiryId": {
              "type": "integer",
              "nullable": true,
              "example": null
            },
            "stayType": "long_stay",
            "furnishingStatus": "furnished",
            "propertyArea": 1200.5,
            "propertyUnit": "sqft",
            "rentPrice": 25000,
            "rentPriceUnit": "per_month",
            "securityDeposit": 50000,
            "availableFrom": "2026-07-01",
            "amenityIds": [
              1,
              2,
              3
            ],
            "images": [
              {
                "id": 1,
                "imageUrl": "/uploads/property_images/images-1718700000000-123456789.webp",
                "sortOrder": 0,
                "isMain": true,
                "createdAt": "2026-06-18T05:30:00.000Z"
              }
            ],
            "isFeatured": false,
            "isTrending": false,
            "createdAt": "2026-06-18T05:30:00.000Z",
            "updatedAt": "2026-06-18T05:30:00.000Z"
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
  "403": {
    "description": "Forbidden"
  }
}
```

## GET /api/v1/landlord/listings/:listingId

[Landlord] Get single listing by listingId

Returns detailed listing information including all images, resolved amenities, `listingType`, `propertyType`, and owner info. Listing must belong to the authenticated landlord.

- Route source: backend/src/modules/landlord/routes/listing.routes.js:29
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:getListing
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `validate(validateGetListing)`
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
    "description": "Public listing ID (e.g. HL7A3KX9MPQ)"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Listing fetched successfully",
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
        },
        "example": {
          "success": true,
          "message": "Listing fetched successfully",
          "data": {
            "id": 1,
            "listingId": "HL7A3KX9MPQ",
            "title": "Spacious 2 BHK apartment",
            "about": "A fully furnished apartment near the metro.",
            "address1": "12 MG Road",
            "latitude1": 28.7041,
            "longitude1": 77.1025,
            "city": "Delhi",
            "state": "Delhi",
            "pincode": 110001,
            "roomDetails": 2,
            "bathrooms": 2,
            "enquiryId": {
              "type": "integer",
              "nullable": true,
              "example": null
            },
            "stayType": "long_stay",
            "furnishingStatus": "furnished",
            "propertyArea": 1200.5,
            "propertyUnit": "sqft",
            "rentPrice": 25000,
            "rentPriceUnit": "per_month",
            "securityDeposit": 50000,
            "availableFrom": "2026-07-01",
            "amenityIds": [
              1,
              2,
              3
            ],
            "isFeatured": false,
            "isTrending": false,
            "amenities": [
              {
                "id": 1,
                "name": "Parking",
                "icon": "/uploads/icons/parking.webp"
              }
            ],
            "images": [
              {
                "id": 10,
                "imageUrl": "/uploads/property_images/images-1718700000000-123456789.webp",
                "sortOrder": 0,
                "isMain": true,
                "createdAt": "2026-06-18T05:30:00.000Z"
              }
            ],
            "listingType": {
              "id": 1,
              "name": "Entire Place",
              "icon": "/uploads/icons/icon-1718700000000-111.webp"
            },
            "propertyType": {
              "id": 2,
              "name": "Apartment",
              "icon": "/uploads/icons/icon-1718700100000-222.webp"
            },
            "owner": {
              "id": 5,
              "name": "Rahul Sharma",
              "email": "rahul@example.com",
              "mobile": 9876543210,
              "profilePicUrl": "/uploads/profile_pics/user-5.webp"
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden"
  },
  "404": {
    "description": "Listing not found"
  }
}
```

## PATCH /api/v1/landlord/listings/:listingId

[Landlord] Update a listing

Allows a landlord to update their own listing and submit it for admin approval.

- Route source: backend/src/modules/landlord/routes/listing.routes.js:32
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:updateListing
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `upload.fields([{ name: 'images', maxCount: 20 }, { name: 'authority_document', maxCount: 1 }])`, `optimizeImage`, `validate(validateUpdateListing)`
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
    "description": "Public listing ID"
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
          "title": {
            "type": "string"
          },
          "about": {
            "type": "string"
          },
          "propertyTypeId": {
            "type": "integer"
          },
          "listingTypeId": {
            "type": "integer"
          },
          "address1": {
            "type": "string"
          },
          "address2": {
            "type": "string"
          },
          "latitude1": {
            "type": "number",
            "format": "float"
          },
          "longitude1": {
            "type": "number",
            "format": "float"
          },
          "latitude2": {
            "type": "number",
            "format": "float"
          },
          "longitude2": {
            "type": "number",
            "format": "float"
          },
          "city": {
            "type": "string"
          },
          "state": {
            "type": "string"
          },
          "pincode": {
            "type": "string"
          },
          "country": {
            "type": "string"
          },
          "roomDetails": {
            "type": "string"
          },
          "bathrooms": {
            "type": "integer"
          },
          "enquiryId": {
            "type": "integer",
            "nullable": true,
            "example": null
          },
          "stayType": {
            "type": "string",
            "enum": [
              "long_stay",
              "short_stay"
            ]
          },
          "furnishingStatus": {
            "type": "string",
            "enum": [
              "furnished",
              "unfurnished",
              "semi-furnished"
            ]
          },
          "propertyArea": {
            "type": "number",
            "format": "float"
          },
          "propertyUnit": {
            "type": "string"
          },
          "rentPrice": {
            "type": "number",
            "format": "float"
          },
          "rentPriceUnit": {
            "type": "string",
            "enum": [
              "per_month",
              "per_year",
              "per_week",
              "per_day"
            ]
          },
          "securityDeposit": {
            "type": "number",
            "format": "float"
          },
          "availableFrom": {
            "type": "string",
            "format": "date"
          },
          "amenityIds": {
            "type": "array",
            "items": {
              "type": "integer"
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
    "description": "Listing updated successfully",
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
              "$ref": "#/components/schemas/Listing"
            }
          }
        },
        "example": {
          "success": true,
          "message": "Listing updated successfully",
          "data": {
            "id": 1,
            "listingId": "HL7A3KX9MPQ",
            "propertyTypeId": 1,
            "listingTypeId": 1,
            "title": "Spacious 2 BHK apartment - updated",
            "isFeatured": false,
            "isTrending": false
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
  "403": {
    "description": "Only pending listings can be updated / Forbidden"
  },
  "404": {
    "description": "Listing not found"
  }
}
```

## PUT /api/v1/landlord/listings/:listingId

- Route source: backend/src/modules/landlord/routes/listing.routes.js:56
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:updateListing
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `upload.fields([{ name: 'images', maxCount: 20 }, { name: 'authority_document', maxCount: 1 }])`, `optimizeImage`, `validate(validateUpdateListing)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PATCH /api/v1/landlord/listings/:listingId/archive

[Landlord] Toggle archive status of a listing

Allows a landlord to toggle the isArchived status of their own listing.

- Route source: backend/src/modules/landlord/routes/listing.routes.js:41
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:toggleArchive
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `validate(require('../validators/listing.validator').validateToggleArchive)`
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
    "description": "Public listing ID"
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
          "isArchived"
        ],
        "properties": {
          "isArchived": {
            "type": "boolean",
            "example": true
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
    "description": "Listing archive status updated successfully",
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
              "$ref": "#/components/schemas/Listing"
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

## PUT /api/v1/landlord/listings/:listingId/archive

- Route source: backend/src/modules/landlord/routes/listing.routes.js:65
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:toggleArchive
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `validate(require('../validators/listing.validator').validateToggleArchive)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PATCH /api/v1/landlord/listings/:listingId/booked

- Route source: backend/src/modules/landlord/routes/listing.routes.js:48
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:toggleBooked
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PUT /api/v1/landlord/listings/:listingId/booked

- Route source: backend/src/modules/landlord/routes/listing.routes.js:72
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:toggleBooked
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/landlord/listings/:listingId/enquiries

[Landlord] Get all enquiries for a specific listing

Returns a paginated list of enquiries received for a specific listing owned by the landlord.

- Route source: backend/src/modules/landlord/routes/listing.routes.js:80
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:getListingEnquiries
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`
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
    "description": "Public listing ID"
  },
  {
    "in": "query",
    "name": "page",
    "schema": {
      "type": "integer",
      "default": 1
    }
  },
  {
    "in": "query",
    "name": "limit",
    "schema": {
      "type": "integer",
      "default": 10
    }
  },
  {
    "in": "query",
    "name": "status",
    "schema": {
      "type": "string",
      "enum": [
        "open",
        "resolved",
        "closed"
      ]
    }
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Enquiries fetched successfully"
  },
  "401": {
    "description": "Unauthorized"
  },
  "404": {
    "description": "Listing not found"
  }
}
```

## GET /api/v1/landlord/listings/:listingId/sale-documents/:documentId

- Route source: backend/src/modules/landlord/routes/listing.routes.js:26
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:getSaleDocument
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `validate(validateGetListing)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PATCH /api/v1/landlord/listings/:listingId/sale-status

- Route source: backend/src/modules/landlord/routes/listing.routes.js:53
- Handler: backend/src/modules/landlord/controllers/listing.controller.js:updateSaleStatus
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `validate(validateGetListing)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/landlord/long-stay-bookings

Get all long stay applications for the logged-in landlord

- Route source: backend/src/modules/landlord/routes/longStayBooking.routes.js:12
- Handler: backend/src/modules/landlord/controllers/longStayBooking.controller.js:getMyBookings
- Applied middleware (in declaration order): `requireAuth`, `requireRole('landlord')`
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
    }
  },
  {
    "in": "query",
    "name": "limit",
    "schema": {
      "type": "integer",
      "default": 10
    }
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "List of received long stay applications"
  }
}
```

## PATCH /api/v1/landlord/long-stay-bookings/:bookingId/status

Update the status of a long stay application

- Route source: backend/src/modules/landlord/routes/longStayBooking.routes.js:17
- Handler: backend/src/modules/landlord/controllers/longStayBooking.controller.js:updateBookingStatus
- Applied middleware (in declaration order): `requireAuth`, `requireRole('landlord')`, `validateRequest([ body('status').isIn(['confirmed', 'cancelled', 'completed']).withMessage('Invalid status'), ])`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "bookingId",
    "required": true,
    "schema": {
      "type": "string"
    },
    "description": "Unique string ID of the long stay booking (e.g. LSB-ABCDEFGH)"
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
              "confirmed",
              "cancelled",
              "completed"
            ]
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
    "description": "Booking status updated successfully"
  },
  "400": {
    "description": "Invalid status"
  },
  "404": {
    "description": "Booking not found"
  }
}
```

## PUT /api/v1/landlord/long-stay-bookings/:bookingId/status

- Route source: backend/src/modules/landlord/routes/longStayBooking.routes.js:26
- Handler: backend/src/modules/landlord/controllers/longStayBooking.controller.js:updateBookingStatus
- Applied middleware (in declaration order): `requireAuth`, `requireRole('landlord')`, `validateRequest([ body('status').isIn(['confirmed', 'cancelled', 'completed']).withMessage('Invalid status'), ])`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/landlord/onboarding

- Route source: backend/src/modules/landlord/routes/onboarding.routes.js:12
- Handler: backend/src/modules/landlord/controllers/onboarding.controller.js:getOnboarding
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## POST /api/v1/landlord/onboarding

[Landlord] Submit onboarding details

Uploads files and updates landlord details. Automatically marks `isFirstTime` as false on the User model.

- Route source: backend/src/modules/landlord/routes/onboarding.routes.js:14
- Handler: backend/src/modules/landlord/controllers/onboarding.controller.js:submitOnboarding
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`, `upload.fields([ { name: 'profile_pic', maxCount: 1 }, { name: 'governmentId', maxCount: 1 }, { name: 'proofOfAddress', maxCount: 1 } ])`, `optimizeImage`, `validate(validateSubmitOnboarding)`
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
          "fullName",
          "phoneNumber",
          "city",
          "businessName",
          "businessTypeId",
          "yearsInBusiness"
        ],
        "properties": {
          "profile_pic": {
            "type": "string",
            "format": "binary"
          },
          "fullName": {
            "type": "string"
          },
          "phoneNumber": {
            "type": "string"
          },
          "city": {
            "type": "string"
          },
          "aboutYou": {
            "type": "string"
          },
          "businessName": {
            "type": "string"
          },
          "businessTypeId": {
            "type": "integer"
          },
          "yearsInBusiness": {
            "type": "string"
          },
          "numberOfProperties": {
            "type": "string"
          },
          "governmentId": {
            "type": "string",
            "format": "binary"
          },
          "proofOfAddress": {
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
  "201": {
    "description": "Onboarding completed successfully"
  }
}
```

## GET /api/v1/landlord/overview

[Landlord] Get landlord dashboard overview

Returns the total number of listings, profile visits, and total enquiries for the logged-in landlord.

- Route source: backend/src/modules/landlord/routes/overview.routes.js:8
- Handler: backend/src/modules/landlord/controllers/overview.controller.js:getOverview
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Overview fetched successfully",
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
              "example": "Overview fetched successfully"
            },
            "data": {
              "$ref": "#/components/schemas/LandlordOverview"
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized"
  },
  "403": {
    "description": "Forbidden (only accessible to landlords)"
  }
}
```

## POST /api/v1/landlord/payment-config/stripe/onboard

Initiate Stripe Onboarding for Landlord

Creates a Stripe Connected Account and generates an onboarding link.

- Route source: backend/src/modules/landlord/routes/paymentConfig.routes.js:18
- Handler: backend/src/modules/landlord/controllers/paymentConfig.controller.js:initiateStripeOnboarding
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord', 'user')`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Onboarding link generated successfully",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "status": {
              "type": "string"
            },
            "data": {
              "type": "object",
              "properties": {
                "url": {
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

## GET /api/v1/landlord/payment-config/stripe/refresh

- Route source: backend/src/modules/landlord/routes/paymentConfig.routes.js:10
- Handler: (req, res) => res.send('Stripe Onboarding Expired. Please try again from the app.')
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/landlord/payment-config/stripe/return

- Route source: backend/src/modules/landlord/routes/paymentConfig.routes.js:9
- Handler: (req, res) => res.send('Stripe Onboarding Complete. You can close this window.')
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/landlord/payment-config/stripe/status

Check Stripe Account Status

Returns the status of the landlord's Stripe connected account.

- Route source: backend/src/modules/landlord/routes/paymentConfig.routes.js:20
- Handler: backend/src/modules/landlord/controllers/paymentConfig.controller.js:checkStripeStatus
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord', 'user')`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Account status",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "status": {
              "type": "string"
            },
            "data": {
              "type": "object",
              "properties": {
                "details_submitted": {
                  "type": "boolean"
                },
                "payouts_enabled": {
                  "type": "boolean"
                },
                "charges_enabled": {
                  "type": "boolean"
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

## POST /api/v1/landlord/payment-config/verify

Verify and save a landlord's mobile money payout number

This endpoint calls the MTN or Orange Money KYC/Name Enquiry API to verify if the provided mobile number is a valid registered account. If valid, it saves the number directly into the landlord's verified profile for payouts.

- Route source: backend/src/modules/landlord/routes/paymentConfig.routes.js:16
- Handler: backend/src/modules/landlord/controllers/paymentConfig.controller.js:verifyAndSavePaymentConfig
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord', 'user')`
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
          "mobileNumber",
          "gateway"
        ],
        "properties": {
          "mobileNumber": {
            "type": "string",
            "description": "The mobile money number to verify (e.g. 237671234567)"
          },
          "gateway": {
            "type": "string",
            "enum": [
              "mtn",
              "orange"
            ],
            "description": "The mobile money gateway Provider"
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
    "description": "Number verified and saved successfully",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "status": {
              "type": "string",
              "example": "success"
            },
            "message": {
              "type": "string",
              "example": "Payment configuration for MTN verified and saved successfully."
            },
            "data": {
              "type": "object",
              "properties": {
                "registeredName": {
                  "type": "string",
                  "example": "Mock MTN User"
                },
                "gateway": {
                  "type": "string",
                  "example": "mtn"
                },
                "mobileNumber": {
                  "type": "string",
                  "example": "237671234567"
                }
              }
            }
          }
        }
      }
    }
  },
  "400": {
    "description": "Bad request (e.g., number not registered, invalid gateway)"
  },
  "401": {
    "description": "Unauthorized (Token missing or invalid)"
  },
  "404": {
    "description": "User not found"
  }
}
```

## GET /api/v1/landlord/privacy-policy

- Route source: backend/src/modules/landlord/routes/privacyPolicy.routes.js:9
- Handler: getActivePolicy
- Applied middleware (in declaration order): `validate(validateGetPolicy)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/landlord/property-types

[Landlord] Get all Property Types

Returns the full list of available property types ordered alphabetically by name. Intended for use in property listing forms (e.g. dropdown/select). Soft-deleted records are automatically excluded.


- Route source: backend/src/modules/landlord/routes/propertyType.routes.js:11
- Handler: backend/src/modules/landlord/controllers/propertyType.controller.js:getPropertyTypes
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('landlord')`
- OpenAPI security: `[{"bearerAuth":[]}]`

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
              "type": "array",
              "items": {
                "$ref": "#/components/schemas/PropertyType"
              }
            }
          }
        },
        "example": {
          "success": true,
          "message": "Property types fetched successfully",
          "data": [
            {
              "id": 1,
              "name": "Apartment",
              "icon": "/uploads/icons/icon-1718700000000-111.webp",
              "createdAt": "2026-06-18T05:30:00.000Z",
              "updatedAt": "2026-06-18T05:30:00.000Z"
            },
            {
              "id": 2,
              "name": "Home",
              "icon": null,
              "createdAt": "2026-06-18T05:25:00.000Z",
              "updatedAt": "2026-06-18T05:25:00.000Z"
            },
            {
              "id": 3,
              "name": "Villa",
              "icon": "/uploads/icons/icon-1718700100000-222.webp",
              "createdAt": "2026-06-18T05:20:00.000Z",
              "updatedAt": "2026-06-18T05:20:00.000Z"
            }
          ]
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized — missing or invalid token"
  },
  "403": {
    "description": "Forbidden — landlord role required"
  }
}
```

## GET /api/v1/landlord/terms-conditions

- Route source: backend/src/modules/landlord/routes/termsCondition.routes.js:9
- Handler: getActiveTerms
- Applied middleware (in declaration order): `validate(validateGetTerms)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

