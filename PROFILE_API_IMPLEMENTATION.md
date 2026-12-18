# Profile API Implementation - Complete Guide

## ✅ Implementation Complete

Profile API **GET** aur **PUT** dono methods implement ho gaye hain for **Landlord** aur **Tenant** flows.

---

## 📋 API Details

### Base URL
```
https://navajowhite-cobra-823658.hostingersite.com/api/v1/
```

### Endpoint
```
/auth/me
```

---

## 🔑 API 1: Get Profile (GET)

### Method: `GET`

### Headers:
```json
{
  "Accept": "application/json",
  "Content-Type": "application/json",
  "Authorization": "Bearer {token}"
}
```

### Response (200 OK):
```json
{
  "success": true,
  "message": "Profile retrieved successfully",
  "data": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "mobile": "8827676795",
    "role": "landlord",
    "address": "75 Howard St",
    "city": "San Francisco",
    "postcode": "94103",
    "country": "USA",
    "isActive": true,
    "isVerified": true,
    "profilePicUrl": "https://example.com/profile.jpg",
    "lastLogin": null,
    "createdAt": "2024-01-01",
    "updatedAt": "2024-01-01"
  }
}
```

---

## 🔄 API 2: Update Profile (PUT)

### Method: `PUT`

### Headers:
```json
{
  "Accept": "application/json",
  "Authorization": "Bearer {token}"
}
```

### Body (Multipart Form Data):
**All fields are OPTIONAL**

```
name: "John Doe"           // Combined first + last name
address: "75 Howard St"
city: "San Francisco"
postcode: "94103"
country: "USA"
profile_pic: <FILE>        // Image file (multipart)
```

### Response (200 OK):
```json
{
  "success": true,
  "message": "Profile updated successfully",
  "data": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    ...updated fields...
  }
}
```

---

## 🏗️ Implementation Details

### Files Modified:

1. **Landlord Profile Controller**
   - `lib/landlord_flow/profile/controller/profile_controller.dart`

2. **Tenant Profile Controller**
   - `lib/tenant_flow/tenant_profile/controller/tenant_profile_controller.dart`

3. **App Constants**
   - `lib/utils/app_constant.dart` (profile endpoint already added)

---

## 🎯 Features Implemented

### ✅ **1. Fetch Profile on Load**
```dart
@override
void onInit() {
  super.onInit();
  fetchProfile(); // Auto-fetch when controller initializes
}
```

- Profile automatically load hota hai jab user profile screen open karta hai
- Token se authorize hoke API call hoti hai
- Response data controller variables mein store ho jata hai

### ✅ **2. Update Profile Fields**
```dart
updateProfile({
  String? name,
  String? address,
  String? city,
  String? postcodeValue,
  String? countryValue,
  File? profilePic,
})
```

**All parameters are optional!** Jo bhi parameter pass karo, wohi update hota hai.

### ✅ **3. Profile Image Upload**
```dart
// Gallery se image pick karo
pickImageFromGallery()

// Camera se photo lo
pickImageFromCamera()
```

- Image picker se image select karo
- Multipart form-data se backend ko send karo
- Profile automatically refresh ho jati hai

### ✅ **4. Name Handling**
```dart
void updateName(String first, String last) {
  firstName.value = first.trim();
  lastName.value = last.trim();
  
  // Combine both names
  String fullName = '${first.trim()} ${last.trim()}'.trim();
  updateProfile(name: fullName);
}
```

- Edit screen par **first name** aur **last name** separate fields hain
- Backend ko **single name** parameter mein send hota hai
- Space se join karke bhej dete hain

### ✅ **5. Address Update**
```dart
void updateAddress({
  required String line,
  required String town,
  required String postcodeValue,
  required String countryValue,
}) {
  // Update all address fields together
  updateProfile(
    address: line,
    city: town,
    postcodeValue: postcodeValue,
    countryValue: countryValue,
  );
}
```

### ✅ **6. Auto-refresh After Update**
```dart
if (response.statusCode == 200) {
  Get.snackbar('Success', 'Profile updated successfully!');
  
  // Refresh profile data
  await fetchProfile();
}
```

---

## 🔐 Token Management

Token login API se milta hai aur SharedPreferences mein store hota hai:

```dart
// Login API response
{
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}

// Save token
SharedPreferences prefs = await SharedPreferences.getInstance();
await prefs.setString("token", token);

// Use token in profile API
String? token = prefs.getString('token');
headers: {
  "Authorization": "Bearer $token"
}
```

---

## 📱 Usage Examples

### Example 1: Load Profile
```dart
// Profile screen open hote hi automatically load hoga
ProfileController controller = Get.put(ProfileController());
// onInit() mein fetchProfile() call hoga
```

### Example 2: Update Only Name
```dart
controller.updateName("John", "Doe");
// API call: name = "John Doe"
```

### Example 3: Update Only Address
```dart
controller.updateAddress(
  line: "75 Howard St",
  town: "San Francisco",
  postcodeValue: "94103",
  countryValue: "USA",
);
// API call: all 4 address fields
```

### Example 4: Update Profile Picture
```dart
// Gallery button tap
controller.pickImageFromGallery();

// OR Camera button tap
controller.pickImageFromCamera();

// Image automatically upload ho jayegi
```

### Example 5: Update Multiple Fields
```dart
controller.updateProfile(
  name: "Jane Doe",
  address: "123 Main St",
  city: "New York",
);
// Sirf yahi 3 fields update honge
```

---

## 🎨 UI Integration

### Profile Screen
```dart
// Profile picture display
Obx(() => CircleAvatar(
  backgroundImage: controller.profilePicUrl.value.isNotEmpty
    ? NetworkImage(controller.profilePicUrl.value)
    : AssetImage('assets/images/default_profile.png'),
))

// Display name
Obx(() => Text(controller.displayName))

// Email
Obx(() => Text(controller.email.value))

// Address
Obx(() => Text(controller.displayAddress))
```

### Edit Name Screen
```dart
TextFormField(
  initialValue: controller.firstName.value,
  onSaved: (value) => firstName = value,
)

TextFormField(
  initialValue: controller.lastName.value,
  onSaved: (value) => lastName = value,
)

// Save button
ElevatedButton(
  onPressed: () {
    controller.updateName(firstName, lastName);
    Get.back();
  },
  child: Text('Save'),
)
```

### Edit Address Screen
```dart
TextFormField(
  initialValue: controller.addressLine.value,
  decoration: InputDecoration(labelText: 'Address Line'),
)

TextFormField(
  initialValue: controller.townCity.value,
  decoration: InputDecoration(labelText: 'City'),
)

// ... postcode, country fields

// Save button
ElevatedButton(
  onPressed: () {
    controller.updateAddress(
      line: addressController.text,
      town: cityController.text,
      postcodeValue: postcodeController.text,
      countryValue: countryController.text,
    );
    Get.back();
  },
)
```

---

## 🧪 Testing Checklist

### Get Profile API
- [ ] Login karke token save ho raha hai
- [ ] Profile screen open hone par API call ho rahi hai
- [ ] Name properly split ho raha hai (first + last)
- [ ] All fields (email, phone, address) show ho rahe hain
- [ ] Profile image URL se load ho rahi hai
- [ ] Token expire hone par proper error message

### Update Profile API
- [ ] Name update kar ke dekho (first + last → combined)
- [ ] Address update kar ke dekho (all 4 fields)
- [ ] Profile picture gallery se select kar ke upload
- [ ] Profile picture camera se capture kar ke upload
- [ ] Multiple fields ek sath update
- [ ] Empty/optional fields skip ho rahe hain
- [ ] Success message show ho raha hai
- [ ] Profile auto-refresh ho rahi hai update ke baad

### Both Flows
- [ ] Landlord profile API working
- [ ] Tenant profile API working
- [ ] Same API endpoint dono ke liye
- [ ] Token authorization dono mein
- [ ] Logout karne par token clear

---

## 🔧 Key Points

1. **Name Handling:** 
   - Screen par: First Name + Last Name (2 fields)
   - API ko: name = "FirstName LastName" (1 field)

2. **Optional Parameters:**
   - Koi bhi field pass karo, baki skip honge
   - Backend sirf passed fields ko update karega

3. **Profile Image:**
   - Multipart form-data se send hoti hai
   - Field name: `profile_pic`
   - Immediately upload ho jati hai

4. **Token Required:**
   - Dono APIs (GET & PUT) mein token mandatory hai
   - `Authorization: Bearer {token}` header mein

5. **Auto-refresh:**
   - Update success hone par profile automatically reload
   - User ko latest data dikhe

6. **Loading States:**
   - `isLoading` observable use karo
   - CircularProgressIndicator dikhaao jab API call ho rahi ho

---

## 📊 Data Flow

```
User Opens Profile Screen
    ↓
ProfileController.onInit()
    ↓
fetchProfile() API Call (GET)
    ↓
Token from SharedPreferences
    ↓
Authorization Header with Token
    ↓
API Response → Parse ProfileModel
    ↓
Update Observable Variables
    ↓
UI Auto-updates (Obx)
```

```
User Edits Name/Address/Image
    ↓
updateProfile() API Call (PUT)
    ↓
Token from SharedPreferences
    ↓
Multipart Request with Fields
    ↓
API Response → Success
    ↓
fetchProfile() → Refresh Data
    ↓
UI Auto-updates → Show Success
```

---

## 🚀 Ready to Use!

Dono flows (Landlord aur Tenant) mein ab profile API fully integrated hai:

✅ Profile load hota hai automatically  
✅ Edit karke update ho jata hai  
✅ Profile image upload ho jati hai  
✅ All fields optional hain  
✅ Token-based authorization  
✅ Auto-refresh after update  
✅ Error handling  
✅ Loading states  

**Ab test karo aur dekho sab kaam kar raha hai!** 🎉

---

**Last Updated:** June 17, 2026  
**Status:** ✅ Complete and Ready for Testing  
**Implemented By:** Profile API Integration Team
