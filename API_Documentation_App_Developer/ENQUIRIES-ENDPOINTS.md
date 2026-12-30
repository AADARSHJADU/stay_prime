# ENQUIRIES API reference

Base path: /api/v1. This file is generated from active Express route declarations. Headers, response envelopes and interpretation are in README.md.

## GET /api/v1/enquiries

Get all enquiries for the logged in user

Returns tenant's enquiries if user is a tenant, or received enquiries if user is a landlord. Supports pagination.

- Route source: backend/src/modules/enquiry/enquiry.routes.js:13
- Handler: backend/src/modules/enquiry/enquiry.controller.js:getEnquiries
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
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
    },
    "description": "Filter enquiries by status"
  },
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
    "description": "Number of items per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Enquiries retrieved successfully"
  }
}
```

## POST /api/v1/enquiries

Create a new enquiry for a listing (Start Chat)

- Route source: backend/src/modules/enquiry/enquiry.routes.js:10
- Handler: backend/src/modules/enquiry/enquiry.controller.js:createEnquiry
- Applied middleware (in declaration order): `authMiddleware`, `upload.single('chat_attachment')`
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
          "listingId"
        ],
        "properties": {
          "listingId": {
            "type": "string",
            "description": "ID of the listing"
          },
          "content": {
            "type": "string",
            "description": "Initial message text"
          },
          "chat_attachment": {
            "type": "string",
            "format": "binary",
            "description": "Image or Document attachment"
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
    "description": "Enquiry created successfully"
  }
}
```

## GET /api/v1/enquiries/:enquiryId/messages

Get all messages for a specific enquiry chat

Fetches all messages and marks them as read for the receiver. Supports pagination.

- Route source: backend/src/modules/enquiry/enquiry.routes.js:15
- Handler: backend/src/modules/enquiry/enquiry.controller.js:getMessages
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "enquiryId",
    "required": true,
    "schema": {
      "type": "integer"
    }
  },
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
    "description": "Number of items per page"
  }
]
```

**Responses from existing OpenAPI**

```json
{
  "200": {
    "description": "Messages retrieved successfully",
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
                "status": {
                  "type": "string",
                  "enum": [
                    "open",
                    "resolved",
                    "closed"
                  ]
                },
                "items": {
                  "type": "array",
                  "items": {
                    "$ref": "#/components/schemas/Message"
                  }
                },
                "pagination": {
                  "type": "object"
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

## POST /api/v1/enquiries/:enquiryId/messages

Send a new message in an enquiry chat

- Route source: backend/src/modules/enquiry/enquiry.routes.js:17
- Handler: backend/src/modules/enquiry/enquiry.controller.js:sendMessage
- Applied middleware (in declaration order): `authMiddleware`, `upload.single('chat_attachment')`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "enquiryId",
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
    "multipart/form-data": {
      "schema": {
        "type": "object",
        "properties": {
          "content": {
            "type": "string",
            "description": "Message text"
          },
          "chat_attachment": {
            "type": "string",
            "format": "binary",
            "description": "Image or Document attachment"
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
    "description": "Message sent successfully"
  }
}
```

## GET /api/v1/enquiries/:enquiryId/messages/:messageId/attachment

- Route source: backend/src/modules/enquiry/enquiry.routes.js:16
- Handler: backend/src/modules/enquiry/enquiry.controller.js:getAttachment
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## PATCH /api/v1/enquiries/:enquiryId/status

Change the status of an enquiry

Allows either the tenant or the landlord to change the status of an enquiry (open, resolved, closed).

- Route source: backend/src/modules/enquiry/enquiry.routes.js:18
- Handler: backend/src/modules/enquiry/enquiry.controller.js:changeStatus
- Applied middleware (in declaration order): `authMiddleware`
- OpenAPI security: `[{"bearerAuth":[]}]`

**Parameters from existing OpenAPI**

```json
[
  {
    "in": "path",
    "name": "enquiryId",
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
              "open",
              "resolved",
              "closed"
            ],
            "description": "The new status for the enquiry"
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
    "description": "Enquiry status updated successfully"
  },
  "400": {
    "description": "Invalid status or unauthorized"
  },
  "404": {
    "description": "Enquiry not found"
  }
}
```

## PUT /api/v1/enquiries/:enquiryId/status

- Route source: backend/src/modules/enquiry/enquiry.routes.js:19
- Handler: backend/src/modules/enquiry/enquiry.controller.js:changeStatus
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

## GET /api/v1/enquiries/conversations

Get all conversations for the logged in user

Returns a list of conversations formatted specifically for the UI message list. It merges enquiries where user is tenant or landlord and includes unread counts, interlocutor details, and the latest message. Supports pagination.

- Route source: backend/src/modules/enquiry/enquiry.routes.js:12
- Handler: backend/src/modules/enquiry/enquiry.controller.js:getConversations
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
    "description": "Page number"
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
    "description": "Conversations retrieved successfully"
  }
}
```

## POST /api/v1/enquiries/sale

- Route source: backend/src/modules/enquiry/enquiry.routes.js:11
- Handler: backend/src/modules/enquiry/enquiry.controller.js:openSaleConversation
- Applied middleware (in declaration order): `authMiddleware`

**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.

A source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.

