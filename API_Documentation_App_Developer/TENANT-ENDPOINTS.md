# TENANT API reference

Base path: /api/v1. This file is generated from active Express route declarations. Headers, response envelopes and interpretation are in README.md.

## GET /api/v1/tenant/amenities

[Tenant] Get all Amenities

Returns the full list of available amenities ordered alphabetically by name. Public endpoint accessible without a token.


- Route source: backend/src/modules/tenant/routes/amenities.routes.js:7
- Handler: backend/src/modules/landlord/controllers/amenities.controller.js:getAmenities
- Applied middleware (in declaration order): None declared in this router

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
        }
      }
    }
  }
}
```

## GET /api/v1/tenant/bookings

Get all bookings made by the tenant

Retrieves a paginated list of properties booked by the currently authenticated tenant. Includes basic listing details and payment info.

- Route source: backend/src/modules/tenant/routes/booking.routes.js:12
- Handler: backend/src/modules/tenant/controllers/booking.controller.js:getMyBookings
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('tenant')`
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
                  "example": 5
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

## GET /api/v1/tenant/business-types

[Tenant] Get all Business Types

Returns the full list of available business types. Public endpoint accessible without a token.


- Route source: backend/src/modules/tenant/routes/businessType.routes.js:7
- Handler: backend/src/modules/landlord/controllers/businessType.controller.js:getBusinessTypes
- Applied middleware (in declaration order): None declared in this router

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
              "type": "boolean",
              "example": true
            },
            "message": {
              "type": "string",
              "example": "Business types fetched successfully"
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

## GET /api/v1/tenant/faqs

- Route source: backend/src/modules/tenant/routes/faq.routes.js:6
- Handler: backend/src/modules/tenant/controllers/faq.controller.js:getTenantFaqs
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/tenant/listing-types

[Tenant] Get all Listing Types

Returns the full list of available listing types ordered alphabetically by name. Public endpoint accessible without a token.


- Route source: backend/src/modules/tenant/routes/listingType.routes.js:7
- Handler: backend/src/modules/landlord/controllers/listingType.controller.js:getListingTypes
- Applied middleware (in declaration order): None declared in this router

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
        }
      }
    }
  }
}
```

## GET /api/v1/tenant/listings

[Tenant] Get all approved listings (paginated & filterable)

Returns a paginated list of all active, approved, and non-archived listings across all landlords.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:16
- Handler: backend/src/modules/tenant/controllers/listing.controller.js:getListings
- Applied middleware (in declaration order): None declared in this router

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
  },
  {
    "in": "query",
    "name": "sort",
    "schema": {
      "type": "string",
      "enum": [
        "newest",
        "oldest",
        "price_asc",
        "price_desc"
      ],
      "default": "newest"
    }
  },
  {
    "in": "query",
    "name": "search",
    "schema": {
      "type": "string"
    },
    "description": "Search keyword matching title, about, address, city, state, or pincode"
  },
  {
    "in": "query",
    "name": "city",
    "schema": {
      "type": "string"
    }
  },
  {
    "in": "query",
    "name": "state",
    "schema": {
      "type": "string"
    }
  },
  {
    "in": "query",
    "name": "furnishingStatus",
    "schema": {
      "type": "string",
      "enum": [
        "furnished",
        "unfurnished",
        "semi-furnished"
      ]
    }
  },
  {
    "in": "query",
    "name": "roomDetails",
    "schema": {
      "type": "string"
    },
    "description": "Number of rooms / BHK"
  },
  {
    "in": "query",
    "name": "bathrooms",
    "schema": {
      "type": "integer"
    },
    "description": "Number of bathrooms"
  },
  {
    "in": "query",
    "name": "duration",
    "schema": {
      "type": "string",
      "enum": [
        "per_month",
        "per_year",
        "per_week",
        "per_day"
      ]
    },
    "description": "Rent price unit (e.g. per_month)"
  },
  {
    "in": "query",
    "name": "availableFrom",
    "schema": {
      "type": "string"
    },
    "description": "Filter by availability date. For a single date, pass YYYY-MM-DD. For a date range, pass two comma-separated dates (e.g. 2026-08-16,2026-08-22)."
  },
  {
    "in": "query",
    "name": "listingTypeId",
    "schema": {
      "type": "integer"
    }
  },
  {
    "in": "query",
    "name": "propertyTypeId",
    "schema": {
      "type": "integer"
    }
  },
  {
    "in": "query",
    "name": "isFeatured",
    "schema": {
      "type": "boolean"
    }
  },
  {
    "in": "query",
    "name": "isTrending",
    "schema": {
      "type": "boolean"
    }
  },
  {
    "in": "query",
    "name": "minPrice",
    "schema": {
      "type": "number"
    }
  },
  {
    "in": "query",
    "name": "maxPrice",
    "schema": {
      "type": "number"
    }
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
              "type": "boolean"
            },
            "message": {
              "type": "string"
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
                  "type": "object"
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
              "totalItems": 1,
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
  }
}
```

## GET /api/v1/tenant/listings/:listingId

[Tenant] Get single listing details by listingId

Returns detailed listing information for an approved, active, and non-archived listing.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:27
- Handler: backend/src/modules/tenant/controllers/listing.controller.js:getListing
- Applied middleware (in declaration order): `optionalAuthMiddleware`
- OpenAPI security: `[{},{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "listingId",
    "required": true,
    "schema": {
      "type": "string"
    }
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
  "404": {
    "description": "Listing not found"
  }
}
```

## GET /api/v1/tenant/listings/:listingId/reviews

[Tenant] Get reviews for a listing

Fetch paginated reviews for a specific property listing.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:43
- Handler: backend/src/modules/tenant/controllers/review.controller.js:getReviews
- Applied middleware (in declaration order): None declared in this router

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
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Reviews fetched successfully",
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
              "example": "Reviews fetched successfully"
            },
            "data": {
              "type": "object",
              "properties": {
                "items": {
                  "type": "array",
                  "items": {
                    "$ref": "#/components/schemas/Review"
                  }
                },
                "pagination": {
                  "type": "object",
                  "properties": {
                    "totalItems": {
                      "type": "integer",
                      "example": 10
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
                },
                "reviewsCount": {
                  "type": "integer",
                  "example": 15
                },
                "averageRating": {
                  "type": "number",
                  "format": "float",
                  "example": 4.5
                }
              }
            }
          }
        }
      }
    }
  },
  "404": {
    "description": "Listing not found"
  }
}
```

## POST /api/v1/tenant/listings/:listingId/reviews

[Tenant] Add a review to a listing

Allows a tenant to add a rating and an optional comment to a property listing.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:33
- Handler: backend/src/modules/tenant/controllers/review.controller.js:addReview
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('tenant')`, `upload.array('review_images', 3)`, `optimizeImage`, `validate(reviewValidationRules())`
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
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "required": [
          "rating"
        ],
        "properties": {
          "rating": {
            "type": "number",
            "format": "float",
            "example": 4.5,
            "description": "Rating from 0 to 5"
          },
          "comment": {
            "type": "string",
            "example": "Very nice apartment.",
            "description": "Optional text review"
          },
          "review_images": {
            "type": "array",
            "items": {
              "type": "string",
              "format": "binary"
            },
            "description": "Up to 3 review photo files (JPEG, PNG, JPG, WEBP, or SVG)",
            "maxItems": 3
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
    "description": "Review added successfully",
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
              "example": "Review added successfully"
            },
            "data": {
              "$ref": "#/components/schemas/Review"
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

## POST /api/v1/tenant/listings/:listingId/views

[Public/Tenant] Increment listing view count

Increments the view count (`viewsCount`) for a specific listing by 1. Should be called whenever a user views the listing details.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:30
- Handler: backend/src/modules/tenant/controllers/listing.controller.js:incrementViewsCount
- Applied middleware (in declaration order): `optionalAuthMiddleware`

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
    "description": "View count incremented successfully",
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
              "example": "View count incremented successfully"
            }
          }
        }
      }
    }
  },
  "404": {
    "description": "Listing not found"
  }
}
```

## GET /api/v1/tenant/listings/nearby

[Tenant] Get nearest approved listing

Returns the nearest active, approved, and non-archived listing based on provided latitude and longitude.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:22
- Handler: backend/src/modules/tenant/controllers/listing.controller.js:getNearestListing
- Applied middleware (in declaration order): None declared in this router

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "query",
    "name": "latitude",
    "required": true,
    "schema": {
      "type": "number",
      "format": "float"
    },
    "description": "Latitude of the user's location"
  },
  {
    "in": "query",
    "name": "longitude",
    "required": true,
    "schema": {
      "type": "number",
      "format": "float"
    },
    "description": "Longitude of the user's location"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Nearest listing fetched successfully",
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
              "example": "Nearest listing fetched successfully"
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
  "404": {
    "description": "No properties found"
  }
}
```

## GET /api/v1/tenant/listings/recommendations

[Public/Tenant] Get recommended listings

Returns up to 10 approved listings sorted by highest average rating. Can be filtered by city and state.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:19
- Handler: backend/src/modules/tenant/controllers/listing.controller.js:getRecommendations
- Applied middleware (in declaration order): None declared in this router

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "query",
    "name": "city",
    "schema": {
      "type": "string"
    },
    "description": "City to filter recommendations"
  },
  {
    "in": "query",
    "name": "state",
    "schema": {
      "type": "string"
    },
    "description": "State to filter recommendations"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Recommendations fetched successfully",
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
              "example": "Recommendations fetched successfully"
            },
            "data": {
              "type": "array",
              "items": {
                "$ref": "#/components/schemas/Listing"
              }
            }
          }
        }
      }
    }
  }
}
```

## DELETE /api/v1/tenant/listings/reviews/:reviewId

[Tenant] Delete a review

Allows a tenant to delete their own review.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:68
- Handler: backend/src/modules/tenant/controllers/review.controller.js:deleteReview
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('tenant')`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "reviewId",
    "required": true,
    "schema": {
      "type": "integer"
    },
    "description": "Review ID"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Review deleted successfully",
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
              "example": "Review deleted successfully"
            },
            "data": {
              "type": "object",
              "nullable": true
            }
          }
        }
      }
    }
  },
  "401": {
    "description": "Unauthorized"
  },
  "404": {
    "description": "Review not found or unauthorized"
  }
}
```

## PATCH /api/v1/tenant/listings/reviews/:reviewId

[Tenant] Update a review

Allows a tenant to update their own review.

- Route source: backend/src/modules/tenant/routes/listing.routes.js:45
- Handler: backend/src/modules/tenant/controllers/review.controller.js:updateReview
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('tenant')`, `upload.array('review_images', 3)`, `optimizeImage`, `validate(reviewValidationRules())`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "reviewId",
    "required": true,
    "schema": {
      "type": "integer"
    },
    "description": "Review ID"
  }
]
```

**Request body from existing OpenAPI**

```json
{
  "required": true,
  "content": {
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "properties": {
          "rating": {
            "type": "number",
            "format": "float",
            "example": 4,
            "description": "Rating from 0 to 5"
          },
          "comment": {
            "type": "string",
            "example": "Updated my review.",
            "description": "Optional text review"
          },
          "review_images": {
            "type": "array",
            "items": {
              "type": "string",
              "format": "binary"
            },
            "description": "Up to 3 review photo files (JPEG, PNG, JPG, WEBP, or SVG) to update/replace",
            "maxItems": 3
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
    "description": "Review updated successfully",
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
              "example": "Review updated successfully"
            },
            "data": {
              "$ref": "#/components/schemas/Review"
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
    "description": "Review not found or unauthorized"
  }
}
```

## PUT /api/v1/tenant/listings/reviews/:reviewId

- Route source: backend/src/modules/tenant/routes/listing.routes.js:57
- Handler: backend/src/modules/tenant/controllers/review.controller.js:updateReview
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('tenant')`, `upload.array('review_images', 3)`, `optimizeImage`, `validate(reviewValidationRules())`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/tenant/listings/sale/filter-options

- Route source: backend/src/modules/tenant/routes/listing.routes.js:23
- Handler: backend/src/modules/tenant/controllers/listing.controller.js:getSaleFilterOptions
- Applied middleware (in declaration order): None declared in this router

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/tenant/listings/sale/recent-views

- Route source: backend/src/modules/tenant/routes/listing.routes.js:24
- Handler: backend/src/modules/tenant/controllers/listing.controller.js:getRecentSaleViews
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/tenant/long-stay-bookings

Get all long stay applications for the logged-in tenant

- Route source: backend/src/modules/tenant/routes/longStayBooking.routes.js:20
- Handler: backend/src/modules/tenant/controllers/longStayBooking.controller.js:getMyBookings
- Applied middleware (in declaration order): `requireAuth`, `requireRole('tenant')`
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
    "description": "List of long stay applications"
  }
}
```

## POST /api/v1/tenant/long-stay-bookings

Apply for a long stay booking (Pay at property)

- Route source: backend/src/modules/tenant/routes/longStayBooking.routes.js:12
- Handler: backend/src/modules/tenant/controllers/longStayBooking.controller.js:applyForLongStay
- Applied middleware (in declaration order): `requireAuth`, `requireRole('tenant')`, `validateRequest([ body('listingId').notEmpty().withMessage('Listing ID is required'), ])`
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
            "example": "HL123456789"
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
    "description": "Application submitted successfully"
  },
  "400": {
    "description": "Not a long stay property or already applied"
  },
  "404": {
    "description": "Listing not found"
  }
}
```

## POST /api/v1/tenant/payments/initiate

Initiate a payment for a listing via MTN, Orange Money, or Stripe

Starts a "Request to Pay" prompt on the tenant's mobile device or returns a clientSecret for Stripe card payments.

- Route source: backend/src/modules/tenant/routes/payment.routes.js:12
- Handler: backend/src/modules/tenant/controllers/payment.controller.js:initiatePayment
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('tenant')`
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
          "listingId",
          "amount",
          "paymentGateway"
        ],
        "properties": {
          "listingId": {
            "type": "integer",
            "description": "ID of the listing being booked"
          },
          "amount": {
            "type": "number",
            "description": "Total amount to pay"
          },
          "paymentGateway": {
            "type": "string",
            "enum": [
              "mtn",
              "orange",
              "stripe"
            ],
            "description": "The payment gateway to use"
          },
          "payerMobileNumber": {
            "type": "string",
            "description": "The tenant's mobile number that will receive the USSD PIN prompt"
          },
          "currency": {
            "type": "string",
            "default": "XAF",
            "description": "Currency code"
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
    "description": "Payment initiated successfully",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "status": {
              "type": "string",
              "example": "success"
            },
            "data": {
              "type": "object",
              "properties": {
                "paymentId": {
                  "type": "string",
                  "example": "PAY-A1B2C3D4E5"
                },
                "status": {
                  "type": "string",
                  "example": "pending"
                },
                "clientSecret": {
                  "type": "string",
                  "example": "pi_1234_secret_5678",
                  "description": "Only returned for Stripe payments to initialize the SDK"
                },
                "message": {
                  "type": "string",
                  "example": "Payment initiated. Please complete on your phone."
                }
              }
            }
          }
        }
      }
    }
  },
  "400": {
    "description": "Bad request (e.g., Invalid gateway, landlord has no verified number)"
  },
  "401": {
    "description": "Unauthorized (Token missing or invalid)"
  },
  "404": {
    "description": "Listing not found"
  }
}
```

## GET /api/v1/tenant/payments/invoice/:paymentId

Get payment invoice

Retrieves the complete invoice details for a payment including guest details, property details, and payment summary.

- Route source: backend/src/modules/tenant/routes/payment.routes.js:18
- Handler: backend/src/modules/tenant/controllers/payment.controller.js:getPaymentInvoice
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('tenant')`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "paymentId",
    "required": true,
    "schema": {
      "type": "string"
    },
    "description": "The internal tracking ID of the payment"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Successfully retrieved payment invoice",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "status": {
              "type": "string",
              "example": "success"
            },
            "data": {
              "type": "object",
              "properties": {
                "bookingId": {
                  "type": "string",
                  "example": "BKG-1234567890"
                },
                "dateIssued": {
                  "type": "string",
                  "example": "2026-04-26"
                },
                "guestDetail": {
                  "type": "object",
                  "properties": {
                    "name": {
                      "type": "string",
                      "example": "Jack Ryan"
                    },
                    "phone": {
                      "type": "string",
                      "example": "1 415 555 0198"
                    },
                    "email": {
                      "type": "string",
                      "example": "jackryan@gmail.com"
                    }
                  }
                },
                "propertyDetails": {
                  "type": "object",
                  "properties": {
                    "hotelName": {
                      "type": "string",
                      "example": "Room in San Francisco"
                    },
                    "location": {
                      "type": "string",
                      "example": "75 Howard St, San Francisco"
                    },
                    "stayDate": {
                      "type": "string",
                      "example": "N/A"
                    },
                    "roomType": {
                      "type": "string",
                      "example": "Single Room"
                    }
                  }
                },
                "paymentSummary": {
                  "type": "object",
                  "properties": {
                    "roomCharges": {
                      "type": "number",
                      "example": 29
                    },
                    "securityDeposit": {
                      "type": "number",
                      "example": 100
                    },
                    "totalPaid": {
                      "type": "number",
                      "example": 360
                    },
                    "paymentMethod": {
                      "type": "string",
                      "example": "stripe"
                    },
                    "transactionId": {
                      "type": "string",
                      "example": "TXN-9F3A7K2IL8"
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
  },
  "403": {
    "description": "Forbidden (Not authorized to view this invoice)"
  },
  "404": {
    "description": "Payment record not found"
  }
}
```

## GET /api/v1/tenant/payments/status/:paymentId

Poll payment status

Checks the current status of the payment. If successful on the gateway, updates the status and triggers 100% disbursement to the landlord. Flutter app should poll this every 3-5 seconds.

- Route source: backend/src/modules/tenant/routes/payment.routes.js:15
- Handler: backend/src/modules/tenant/controllers/payment.controller.js:checkPaymentStatus
- Applied middleware (in declaration order): `authMiddleware`, `roleMiddleware('tenant')`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "paymentId",
    "required": true,
    "schema": {
      "type": "string"
    },
    "description": "The internal tracking ID of the payment (e.g., PAY-A1B2C3D4E5)"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Successfully retrieved payment status",
    "content": {
      "application/json": {
        "schema": {
          "type": "object",
          "properties": {
            "status": {
              "type": "string",
              "example": "success"
            },
            "data": {
              "type": "object",
              "properties": {
                "paymentId": {
                  "type": "string",
                  "example": "PAY-A1B2C3D4E5"
                },
                "status": {
                  "type": "string",
                  "enum": [
                    "pending",
                    "successful",
                    "failed"
                  ],
                  "example": "successful"
                },
                "bookingId": {
                  "type": "string",
                  "example": "BKG-1234567890",
                  "description": "Returned only when the payment is successful"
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
  },
  "404": {
    "description": "Payment record not found"
  }
}
```

## GET /api/v1/tenant/privacy-policy

- Route source: backend/src/modules/tenant/routes/privacyPolicy.routes.js:8
- Handler: getActivePolicy
- Applied middleware (in declaration order): `validate(validateGetPolicy)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

## GET /api/v1/tenant/property-types

[Tenant] Get all Property Types

Returns the full list of available property types ordered alphabetically by name. Public endpoint accessible without a token.


- Route source: backend/src/modules/tenant/routes/propertyType.routes.js:7
- Handler: backend/src/modules/landlord/controllers/propertyType.controller.js:getPropertyTypes
- Applied middleware (in declaration order): None declared in this router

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
        }
      }
    }
  }
}
```

## GET /api/v1/tenant/terms-conditions

- Route source: backend/src/modules/tenant/routes/termsCondition.routes.js:9
- Handler: getActiveTerms
- Applied middleware (in declaration order): `validate(validateGetTerms)`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

