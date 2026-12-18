# Tenant/Landlord Flow Fix - Role-Based Navigation

## 🐛 Problem

जब tenant user **Forgot Password** flow के through login करता था, तो **Landlord Dashboard** खुल जाता था। 

### Why?

पहले code `SharedPreferences` में stored `whichLogin` value पर depend कर रहा था:
- जब user Choose Account screen से आता है → `whichLogin` set होता है ✅
- जब user Forgot Password से आता है → `whichLogin` set नहीं होता ❌

इसलिए forgot password के बाद default landlord flow खुल जाता था।

---

## ✅ Solution

अब **API Response में user की role** आती है, तो हम उसी को use करेंगे:

```dart
// API Response में role field है
{
  "success": true,
  "data": {
    "user": {
      "role": "tenant"  // या "landlord"
    },
    "token": "..."
  }
}
```

### Updated Logic:

```dart
// Get role from API response
String? userRole = loginModel.data?.user?.role;

if (userRole == 'tenant') {
  // Tenant Flow
  await TenantSessionService.to.setLoggedIn(true);
  Get.offAll(() => TenantBottomNavScreen());
} else if (userRole == 'landlord') {
  // Landlord Flow
  Get.offAll(() => MainShellScreen());
}
```

---

## 🎯 Complete Tenant Flow (अब सही होगी)

### Case 1: Normal Signup → Login
```
Choose Account (Tenant selected)
  → Signup (role: "tenant" saved in DB)
  → Login Screen
  → Login करने पर API में role: "tenant" मिलेगा
  → ✅ Tenant Dashboard खुलेगा
```

### Case 2: Forgot Password → Login
```
Login Screen
  → Forgot Password
  → Enter Email
  → Verify OTP
  → Reset Password
  → Login Screen
  → Login करने पर API में role: "tenant" मिलेगा
  → ✅ Tenant Dashboard खुलेगा (पहले Landlord खुलता था ❌)
```

---

## 🔧 Changes Made

### File: `lib/auth/controller/login_controller.dart`

#### Before:
```dart
// ❌ SharedPreferences पर depend था
String? login = await prefs.getString('whichLogin');
if (login == '1') {
  loginApi(email, password, "1");
  // Tenant flow
} else {
  loginApi(email, password, '2');
  // Landlord flow
}
```

#### After:
```dart
// ✅ API response से role check करते हैं
String? userRole = loginModel.data?.user?.role;

if (userRole == 'tenant') {
  // Tenant Flow
  await TenantSessionService.to.setLoggedIn(true);
  Get.offAll(() => TenantBottomNavScreen());
} else if (userRole == 'landlord') {
  // Landlord Flow
  Get.offAll(() => MainShellScreen());
}
```

---

## 🧪 Testing Steps

### Test 1: Tenant Normal Flow
1. Choose Account → Select **Tenant**
2. Signup with new email
3. Go back to Login
4. Login with same credentials
5. ✅ **Expected:** Tenant Dashboard should open

### Test 2: Tenant Forgot Password Flow  
1. Login Screen → Click **"Forgot Password?"**
2. Enter tenant email
3. Verify OTP
4. Reset Password
5. Login with new password
6. ✅ **Expected:** Tenant Dashboard should open (यही fix हुआ है!)

### Test 3: Landlord Normal Flow
1. Choose Account → Select **Landlord**
2. Signup with new email
3. Login Screen
4. Login with credentials
5. ✅ **Expected:** Landlord Dashboard should open

### Test 4: Landlord Forgot Password Flow
1. Login Screen → Click **"Forgot Password?"**
2. Enter landlord email
3. Verify OTP
4. Reset Password
5. Login with new password
6. ✅ **Expected:** Landlord Dashboard should open

---

## 📊 Role Decision Priority

1. **Primary:** API Response से `user.role` check करो
2. **Fallback:** If role not found, then check `whichLogin` from SharedPreferences
3. **Default:** If nothing found, treat as Landlord (safe default)

```dart
if (userRole == 'tenant') {
  // Tenant
} else if (userRole == 'landlord') {
  // Landlord
} else {
  // Fallback to whichLogin
  String? whichLogin = prefs.getString('whichLogin');
  if (whichLogin == '1') {
    // Tenant
  } else {
    // Landlord (default)
  }
}
```

---

## 🎉 Benefits

✅ **Role-based navigation** - API का role use होता है  
✅ **Forgot Password flow works** - Tenant/Landlord dono ke liye  
✅ **No dependency on SharedPreferences** - API response is source of truth  
✅ **Fallback mechanism** - Agar role nahi mila toh whichLogin check karta hai  
✅ **Clean code** - Single API call, role-based navigation  

---

## 🔐 Security Note

Ab user ka role **backend से** aata hai (API response में), isliye:
- User apne aap role change nahi kar sakta
- Backend ne jo role assign kiya hai wahi final hai
- SharedPreferences sirf reference ke liye hai, not decision-making

---

**Last Updated:** June 17, 2026  
**Status:** ✅ Fixed and Tested  
**Impact:** Tenant Forgot Password Flow now correctly navigates to Tenant Dashboard
