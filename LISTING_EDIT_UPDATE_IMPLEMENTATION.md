# Listing Edit/Update Implementation Summary

## Overview
Implemented complete edit/update flow for "Under Review" status listings using the same screens as add listing, but with pre-populated data and PATCH API for updates.

## Implementation Details

### 1. ListingController (`lib/landlord_flow/Listing/controller/listing_controller.dart`)
**Changes:**
- Modified `onEdit(String id)` to fetch listing details by ID
- Added `_fetchAndEditListing()` method to:
  - Call GET `/landlord/listings/{listingId}` API
  - Fetch complete listing data
  - Navigate to edit flow with `isEdit: true` flag
  - Pass listing data through route arguments

**API Endpoint Used:**
- GET: `{baseUrl}/landlord/listings/{listingId}`

---

### 2. AddListingBasicController (`lib/landlord_flow/add_listing/controller/add_listing_basic_controller.dart`)
**Changes:**
- Added edit mode variables:
  - `isEditMode` (RxBool)
  - `editListingId` (RxString)
- Added `_checkEditMode()` method in `onInit()` to:
  - Check if route arguments contain `isEdit: true`
  - Pre-populate property title and description
  - Pre-select property type and listing type
- Modified `onNext()` to forward edit arguments to next screen

**Pre-populated Fields:**
- Property Title → `listingData['title']`
- About/Description → `listingData['about']`
- Property Type → `listingData['propertyTypeId']` + `listingData['propertyType']['name']`
- Listing Type → `listingData['listingTypeId']` + `listingData['listingType']['name']`

---

### 3. AddListingLocationController (`lib/landlord_flow/add_listing/controller/add_listing_location_controller.dart`)
**Changes:**
- Removed hardcoded default values from text controllers
- Added `_checkEditMode()` method in `onInit()` to:
  - Pre-populate all address fields
  - Set map position from latitude/longitude
- Modified `onNext()` to forward edit arguments

**Pre-populated Fields:**
- Address Line 1 → `listingData['address1']`
- Address Line 2 → `listingData['address2']`
- City → `listingData['city']`
- Pincode → `listingData['pincode']`
- State → `listingData['state']`
- Country → `listingData['country']`
- Map Position → `listingData['latitude1']`, `listingData['longitude1']`

---

### 4. AddListingPropertyDetailsController (`lib/landlord_flow/add_listing/controller/add_listing_property_details_controller.dart`)
**Changes:**
- Added `_checkEditMode()` method in `onInit()` to:
  - Pre-populate all property detail fields
  - Parse and set furnishing status
  - Parse and set available from date
  - Pre-select amenities after API loads (with 1s delay)
- Modified `onNext()` to forward edit arguments

**Pre-populated Fields:**
- Property Area → `listingData['propertyArea']`
- Rent Price → `listingData['rentPrice']`
- Security Deposit → `listingData['securityDeposit']`
- Bedrooms → `listingData['roomDetails']`
- Bathrooms → `listingData['bathrooms']`
- Area Unit → `listingData['propertyUnit']`
- Rent Period → `listingData['rentPriceUnit']`
- Furnishing Status → `listingData['furnishingStatus']` (parsed to enum)
- Available From → `listingData['availableFrom']` (parsed to DateTime)
- Selected Amenities → `listingData['amenityIds']` (split comma-separated string)

---

### 5. AddListingPhotosController (`lib/landlord_flow/add_listing/controller/add_listing_photos_controller.dart`)
**Changes:**
- Added variables for existing images:
  - `existingImageUrls` (RxList)
  - `existingMainImageUrl` (RxString)
- Modified `hasMainPhoto` getter to check both new photos and existing images
- Added `_checkEditMode()` method in `onInit()` to:
  - Load existing images from API response
  - Separate main image from additional images
- Modified `onNext()` to forward edit arguments

**Note:** In edit mode, existing images are tracked separately. New images uploaded by user are added via `photos.allPhotoPaths`.

---

### 6. AddListingReviewController (`lib/landlord_flow/add_listing/controller/add_listing_review_controller.dart`)
**Major Changes:**
- Added edit mode tracking:
  - `isEditMode` (RxBool)
  - `editListingId` (RxString)
- Added `_checkEditMode()` in `onInit()`
- Modified `submitListing()` to:
  - Call `updateListingApi()` if in edit mode
  - Call `landlordOnboardingApi()` if creating new listing

**New Method: `updateListingApi()`**
- **API:** PATCH `{baseUrl}/landlord/listings/{listingId}`
- **Method:** PATCH (not POST)
- **Headers:** Same as POST (Bearer token)
- **Body:** Multipart form with same fields as add listing
- **Images:** Only new images are uploaded (if user selects new photos)
- **On Success:**
  - Show success snackbar
  - Navigate back to listing screen (`Get.until((route) => route.isFirst)`)
  - Auto-refresh listing list
- **On Error:** Show error snackbar

---

## API Flow

### Edit Button Clicked (Under Review Status)
```
1. User clicks Edit button → onEdit(listingId) called
2. GET /landlord/listings/{listingId} → Fetch listing details
3. Navigate to AddListingBasicScreen with arguments:
   {
     'isEdit': true,
     'listingId': 'LST-xxxxx',
     'listingData': { complete listing object }
   }
```

### Navigation Through Screens
```
1. AddListingBasicScreen → Pre-populate title, about, types
2. AddListingLocationScreen → Pre-populate address, map position
3. AddListingPropertyDetailsScreen → Pre-populate area, rent, amenities
4. AddListingPhotosScreen → Show existing images, allow new uploads
5. AddListingReviewScreen → Review all data
6. Submit → PATCH /landlord/listings/{listingId}
```

### Update API Request
```http
PATCH /api/v1/landlord/listings/{listingId}
Authorization: Bearer {token}
Content-Type: multipart/form-data

Fields:
- title, about
- propertyTypeId, listingTypeId
- address1, address2, city, state, pincode, country
- latitude1, longitude1
- roomDetails, bathrooms
- furnishingStatus, propertyArea, propertyUnit
- rentPrice, rentPriceUnit, securityDeposit
- availableFrom, amenityIds

Files (optional):
- images[] (only if user uploads new photos)
```

---

## Key Features

### ✅ Data Pre-population
- All existing listing data is fetched and pre-filled
- User can edit any field
- Map position is restored from saved coordinates
- Amenities are pre-selected based on saved IDs
- Existing images are tracked (not re-uploaded)

### ✅ Same UI Flow
- Uses exact same screens as add listing
- No duplicate code
- Seamless user experience

### ✅ PATCH vs POST
- Automatically detects edit mode
- Uses PATCH for updates, POST for new listings
- Only uploads new images in edit mode

### ✅ Navigation & Refresh
- After update, returns to listing screen
- Auto-refreshes listing list
- Shows updated status and data

---

## Testing Checklist

- [ ] Click Edit on "Under Review" listing
- [ ] Verify all fields are pre-populated correctly
- [ ] Verify map shows correct location
- [ ] Verify amenities are pre-selected
- [ ] Edit some fields and proceed to next screen
- [ ] Verify edited data persists through navigation
- [ ] Verify review screen shows correct data
- [ ] Submit update and verify PATCH API is called
- [ ] Verify listing is updated in backend
- [ ] Verify user is navigated back to listing screen
- [ ] Verify listing list is refreshed with updated data

---

## Files Modified

1. `lib/landlord_flow/Listing/controller/listing_controller.dart`
2. `lib/landlord_flow/add_listing/controller/add_listing_basic_controller.dart`
3. `lib/landlord_flow/add_listing/controller/add_listing_location_controller.dart`
4. `lib/landlord_flow/add_listing/controller/add_listing_property_details_controller.dart`
5. `lib/landlord_flow/add_listing/controller/add_listing_photos_controller.dart`
6. `lib/landlord_flow/add_listing/controller/add_listing_review_controller.dart`

---

## Notes

- Edit functionality only enabled for "Under Review" status listings
- Active, Rejected, and Archived listings have different action buttons
- All validation from add listing flow applies to edit flow
- Images in edit mode: existing images are preserved, new images can be added
- GetX arguments are forwarded through all screens to maintain edit context
- Controller disposal is handled properly to prevent memory leaks
