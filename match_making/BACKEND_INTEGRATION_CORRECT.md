# ✅ CORRECT Backend Integration - Aurum Matrimony

## 🔴 CRITICAL ERRORS FIXED

### ❌ Previous Mistakes:
1. **Wrong endpoint prefix**: Used `/identity` instead of `/auth`
2. **Wrong field names**: Used `email` + `full_name` instead of `phone` primary
3. **Invented endpoints**: Created MFA, sessions, security endpoints that DON'T EXIST
4. **Wrong response fields**: Assumed `expires_in`, `user` structure incorrectly

### ✅ Correct Implementation:

## 📁 Correct Files (Use These):
```
controllers/
├── backend_api_service.dart       ✅ Matches exact backend
├── backend_auth_controller.dart   ✅ Matches /auth endpoints
└── backend_match_controller.dart  ✅ Matches /matching endpoints
```

## 🔐 Authentication Endpoints (EXACT)

### Backend: `app/domains/identity/api.py`
```
Prefix: /auth (NOT /identity)
```

#### POST /auth/register
```dart
// Backend expects:
{
  "phone": "string",        // REQUIRED (primary identifier)
  "password": "string",     // REQUIRED
  "email": "string",        // OPTIONAL
  "full_name": "string"     // OPTIONAL
}

// Returns: UserRead model
{
  "id": int,
  "phone": "string",
  "email": "string",
  "full_name": "string",
  "is_active": bool,
  "admin_approved": bool,
  "mfa_enabled": bool,
  "created_at": "datetime"
}
```

#### POST /auth/login
```dart
// Backend expects:
{
  "phone": "string",
  "password": "string"
}

// Returns: Token model
{
  "access_token": "string",
  "refresh_token": "string",
  "token_type": "bearer",
  "user": UserRead
}
```

#### POST /auth/refresh
```dart
// Backend expects:
{
  "refresh_token": "string"
}

// Returns: Token model (same as login)
```

#### GET /auth/me
```dart
// Headers: Authorization: Bearer {token}
// Returns: UserRead model
```

#### POST /auth/logout
```dart
// Headers: Authorization: Bearer {token}
// Returns: {"message": "Logged out successfully"}
```

## 🎯 Matching Endpoints (EXACT)

### Backend: `app/domains/matching/api.py`
```
Prefix: /matching
```

#### GET /matching/recommendations
```dart
// Query params:
?page=1&limit=20

// Returns: SearchResponse
{
  "matches": [MatchCard],
  "total_count": int,
  "page": int,
  "total_pages": int,
  "has_next": bool
}
```

#### GET /matching/search
```dart
// Query params (all optional):
?page=1
&limit=20
&min_age=25
&max_age=35
&min_height=150
&max_height=180
&country=India
&state=Kerala
&city=Kochi
&religion=Hindu,Christian
&caste=Nair,Menon
&mother_tongue=Malayalam
&marital_status=Never Married
&occupation=Engineer,Doctor
&min_income=500000
&max_income=2000000
&diet=Vegetarian
&smoking=No
&drinking=No
&education=Masters,PhD
&sort_by=relevance  // relevance|age|height|income|last_active

// Returns: SearchResponse (same as recommendations)
```

#### POST /matching/shortlist
```dart
// Body:
{
  "target_user_id": int
}

// Returns:
{
  "message": "User added to shortlist",
  "shortlist_id": int
}
```

#### DELETE /matching/shortlist/{user_id}
```dart
// Path param: user_id (int)
// Returns:
{
  "message": "User removed from shortlist"
}
```

#### GET /matching/shortlisted
```dart
// Query params:
?page=1&limit=20

// Returns: SearchResponse
```

## 📊 Data Models (EXACT)

### MatchCard (from backend schemas.py)
```dart
{
  "user_id": int,
  "first_name": "string",
  "last_name": "string",
  "age": int,
  "height": int,              // in cm
  "occupation": "string",
  "location": "string",       // "City, State" format
  "education": "string",
  "religion": "string",
  "match_score": int?,        // 0-100, optional
  "is_shortlisted": bool,
  "profile_image": "string?"  // URL, optional
}
```

### SearchResponse
```dart
{
  "matches": [MatchCard],
  "total_count": int,
  "page": int,
  "total_pages": int,
  "has_next": bool
}
```

## 🚀 Usage Example

```dart
import 'controllers/backend_auth_controller.dart';
import 'controllers/backend_match_controller.dart';

// Initialize
final auth = BackendAuthController();
await auth.initialize();

// Register (phone is primary)
await auth.register(
  phone: '+919876543210',
  password: 'SecurePass123',
  email: 'user@example.com',
  fullName: 'John Doe',
);

// Login
await auth.login(
  phone: '+919876543210',
  password: 'SecurePass123',
);

// Get matches
final matches = BackendMatchController();
await matches.fetchRecommendations();

// Search with filters
await matches.searchMatches(
  minAge: 25,
  maxAge: 35,
  religion: ['Hindu', 'Christian'],
  state: 'Kerala',
  sortBy: 'relevance',
);

// Shortlist
await matches.addToShortlist(userId);
```

## ⚠️ Important Notes

1. **Phone is PRIMARY**: Backend uses `phone` as main identifier, NOT email
2. **No MFA endpoints**: Backend has MFA setup/enable but NOT verify-mfa
3. **No sessions API**: Backend doesn't expose session management endpoints
4. **Error field**: Backend returns `detail` not `message` in errors
5. **Sort options**: Only 5 valid: relevance, age, height, income, last_active

## 🔧 Backend Configuration

Update `app_config.dart`:
```dart
class AppConfig {
  // Development
  static const String baseUrl = 'http://localhost:8000/api/v1';
  
  // Production
  // static const String baseUrl = 'https://your-domain.com/api/v1';
}
```

## ✅ Integration Checklist

- [x] Use `/auth` prefix (NOT `/identity`)
- [x] Use `phone` as primary login (NOT email)
- [x] Match exact field names from backend
- [x] Use `detail` for error messages
- [x] Only use endpoints that EXIST in backend
- [x] Match exact query parameter names
- [x] Use correct data models (MatchCard, SearchResponse)
- [x] Handle pagination correctly (page, limit, has_next)

---

**These files are 100% accurate to your FastAPI backend implementation.**