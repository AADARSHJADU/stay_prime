# Mobile property, enquiry and chat integration

Paths use `{BASE_URL}/api/v1`. Examples are illustrative, not captured from a running deployment. Consult endpoint inventories and source for full models and failure cases. `listingId` below is the public string reference such as `HL123`; `enquiryId`, message IDs and internal listing IDs are integers.

## Discover listings

`GET /tenant/listings?purpose=sale&page=1&limit=10&sort=newest` — public. Omit purpose for rental listings. Other supported filters include `search`, `city`, `state`, `propertyTypeId`, `listingTypeId`, `minPrice`, `maxPrice`, `bathrooms`, and for sale `country`, `landUseType`, `bedrooms`, `minArea`, `maxArea`. Sort values: `newest`, `oldest`, `price_asc`, `price_desc`. Sale numerical filters reject invalid/negative values with 400. Fields returned include listing data, images, owner and type associations; coordinates can be null.

200: `{"success":true,"message":"Listings fetched successfully","data":{"items":[],"pagination":{"totalItems":0,"totalPages":0,"currentPage":1,"itemsPerPage":10,"hasNextPage":false,"hasPrevPage":false}}}`.

- `GET /tenant/listings/sale/filter-options` — public; data has arrays named `country`, `city`, `landUseType`, `bedrooms`, `bathrooms`.
- `GET /common/public-listing/{listingId}` — public, optional bearer token. 200 returns `{success,message,data:<listing>}`; 404 if unavailable. If a user is authenticated, `data.enquiryId` may identify an open enquiry. For a tenant it relates to that tenant and listing; for a landlord the current implementation can return the most recent open enquiry for any tenant of that listing. Do not treat it as a public listing reference or rely on it for selecting a particular tenant's conversation.
- `POST /tenant/listings/{listingId}/views` — optional bearer; 200. Logged-in sale viewers also populate recent views.
- `GET /tenant/listings/sale/recent-views` — bearer; up to 20 current sale listings in `data`.
- `GET /tenant/listings/recommendations?purpose=sale&city=...&state=...` — public.

## Favorites

`POST /common/favorites` — bearer, JSON body `{"listingId":"HL123"}`. This is a **toggle**, not an idempotent add: repeating the request changes state again. 200 returns `{success,message,data:<toggle result>}`; empty or non-string listing ID causes 400. `GET /common/favorites?page=1&limit=10` lists saved properties, and `GET /common/favorites/ids` returns saved IDs.

## Create a sale listing

`POST /landlord/listings` — landlord bearer, multipart/form-data. Submit fields, not JSON. Files: `images` (up to 20) and optional private `authority_document` (one). Example field values:

```text
purpose=sale
title=Sample property
about=Property description
propertyTypeId=1
listingTypeId=1
sellerType=owner
address1=Example street
city=Example city
state=Example state
pincode=12345
country=Cameroon
propertyArea=150
propertyUnit=sqm
salePrice=100000
currency=XAF
latitude1=3.84800000
longitude1=11.50210000
landUseType=Residential
roadAccess=Paved road
utilities=["Water","Electricity"]
amenityIds=1,2
images=<image files>
authority_document=<optional file>
```

Sale validator requires valid IDs, nonempty title/description/address/city/state/pincode, positive sale price, ISO currency, valid sellerType (`owner`, `agent`, `developer`, `representative`), and numeric propertyArea. Coordinates are optional but, if supplied, must be supplied together, latitude -90..90 and longitude -180..180. `utilities` must be a JSON array of strings, not comma-separated text. Optional sale fields include `bedrooms`, `bathrooms`, `landUseType`, `roadAccess`, `titleSurveyInfo`, `videoUrl`. The client website additionally requires photos and other fields; validate against current server implementation. HTTP 201 returns `{success:true,message:"Listing created successfully",data:<listing>}`; new landlord submissions are pending approval. HTTP 400 returns validation errors; role/auth errors return 401/403.

The `authority_document` MIME types are PDF, JPEG, PNG or WebP. Chat attachments accept configured image MIME types plus SVG, WebP, PDF, DOC and DOCX. Maximum upload size is server-configured; confirm it per environment instead of hardcoding a value. The uploader validates the declared MIME type. Do not assume all image types accepted for listing photos are accepted for private documents.

## Create a rental listing

`POST /landlord/listings` uses the same landlord-authenticated multipart endpoint. For a rental, omit `purpose` or set `purpose=rent`; the validator expects `propertyTypeId`, `listingTypeId`, `address1`, `city`, `state`, `pincode`, `roomDetails`, integer `bathrooms`, `furnishingStatus` (`furnished`, `unfurnished`, `semi-furnished`), `stayType` (`long_stay`, `short_stay`), numeric `propertyArea`, numeric `rentPrice`, and ISO date `availableFrom`. Optional fields include `title`, `about`, `country`, `rentPriceUnit`, `securityDeposit`, `propertyUnit`, `amenityIds`, `images`, and paired coordinates. `authority_document` is sale-only. The website applies additional form validation. Successful creation returns 201 and a listing object under `data`; errors use the common envelope.

`GET /landlord/listings?purpose=sale&page=1&limit=10` lists the owner's listings. `GET /landlord/listings/{listingId}` returns owned listing details. `PUT` or `PATCH /landlord/listings/{listingId}` accepts multipart fields; use `retainedImageIds` as a JSON array of image IDs when managing existing images. Owner edits are resubmitted for approval. `PATCH /landlord/listings/{listingId}/sale-status`, JSON `{"saleStatus":"under_offer"}`, accepts `for_sale`, `under_offer`, `sold` for an approved owned sale listing. Private documents use owner-authorized download endpoint in LANDLORD-ENDPOINTS.md.

## Sale chat

`POST /enquiries/sale` — bearer and active subscription required for buyer; JSON `{"listingId":"HL123"}`. 200: `{"success":true,"data":{"enquiryId":12}}`. The backend reuses an existing conversation. 400 can indicate self-contact or missing reference; 403 subscription required; 404 sale listing unavailable. **Current limitation:** existing closed/resolved sale conversations can be returned, but messaging in them is blocked.

`GET /enquiries/conversations?page=1&limit=10` — bearer. Optional `enquiryId`, `purpose=sale`, `asLandlord=true`. 200: `{success:true,message:"Conversations retrieved successfully",data:{items:[...],pagination:{...}}}`. Use the response's property context for chat header.

`GET /enquiries/{enquiryId}/messages?page=1&limit=20` — bearer, participants only. `data` contains `status`, `items`, `pagination`; messages contain `id`, `enquiryId`, `senderId`, `content`, `attachmentUrl`, `attachmentType`, `isRead`, `createdAt`. Unauthorized participant currently results in 400; missing enquiry 404.

`POST /enquiries/{enquiryId}/messages` — bearer, participants only. JSON `{"content":"Hello"}` or multipart field `content` plus optional `chat_attachment` file. 201 returns `{success:true,message:"Message sent successfully",data:<message>}`. Closed/resolved chats return 400; sale buyer needs an active subscription (403).

`GET /enquiries/{enquiryId}/messages/{messageId}/attachment` — bearer, participants only. 200 returns binary bytes; 404 if missing/inaccessible. Do not fetch `/uploads/chat_attachments/...` directly: it is blocked.

`PATCH /enquiries/{enquiryId}/status` (also PUT) — bearer participant, JSON `{"status":"resolved"}`. Allowed values `open`, `resolved`, `closed`; 200 returns updated enquiry DTO. See SOCKET-EVENTS.md for live updates.

## Rental enquiry

`POST /enquiries` — bearer, multipart fields `listingId`, `content`, optional `chat_attachment`. 201 returns `data.enquiry` and `data.message`. An existing open enquiry is rejected with a 400 message containing its ID; closed/resolved enquiries may be followed by a new enquiry. With bearer auth, the public listing detail returns the open `enquiryId` for Continue Chat.

## Report sale listing

`POST /common/sale-reports` — bearer, JSON `{"listingId":"HL123","reason":"Incorrect details","details":"Optional additional details"}`. `reason` is required, max 255 characters; `details` max 5000. 201: `{"success":true,"data":{"id":1}}`. 400 on invalid reason or reporting own listing; 404 when sale listing is unavailable.
