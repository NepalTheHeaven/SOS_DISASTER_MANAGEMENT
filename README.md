# SafeGuard — Flutter App

> Your Safety, Our Priority — community emergency response app.
> Full Flutter + Firebase implementation: backend spine + all 27 UI screens.

## Architecture

```
lib/
├── main.dart                  Entry — Firebase init + ProviderScope (~20 lines)
├── app.dart                   Root MaterialApp + central router
├── firebase_options.dart      Run `flutterfire configure` to regenerate
│
├── core/
│   ├── constants/             colors, enums, Firestore paths
│   ├── theme/                 Material 3 theme (orange palette)
│   ├── routing/               routes.dart + app_router.dart
│   ├── errors/                typed exceptions + failures
│   └── utils/                 validators
│
├── data/
│   ├── models/                9 immutable models (fromMap/toMap/copyWith)
│   ├── services/              Firebase wrappers (auth, storage, location, hash)
│   └── repositories/          8 repositories — the API the UI calls
│
├── providers/                 Riverpod DI + state (auth, helpers, admin, etc.)
│
└── presentation/
    ├── widgets/               shared: buttons, chips, SOS button, helper card
    └── screens/
        ├── onboarding/        splash, role select, guest SOS, login, signup,
        │                      identity verification, emergency directory
        ├── home/              dashboard, shell (bottom nav), department call
        ├── sos/               SOS calling countdown
        ├── helpers/           nearby list, select, profile, apply, incoming SOS
        ├── cases/             report, evidence+hash, my cases, case details
        ├── profile/           profile + settings entry points
        └── admin/             dashboard, helper approval
```

Flow: `UI → providers → repositories → services → Firebase` (one-directional).

## All 27 screens

| # | Screen | File |
|---|--------|------|
| 1 | Splash | onboarding/splash_screen.dart |
| 2 | Role Selection | onboarding/role_selection_screen.dart |
| 3 | Guest SOS | onboarding/guest_sos_screen.dart |
| 4,25 | Emergency Directory | onboarding/emergency_directory_screen.dart |
| 5 | Login | onboarding/login_screen.dart |
| 6 | Sign Up | onboarding/signup_screen.dart |
| 7 | Identity Verification | onboarding/identity_verification_screen.dart |
| 8 | Home Dashboard | home/home_dashboard_screen.dart (+ home_shell.dart) |
| 9 | SOS Calling | sos/sos_calling_screen.dart |
| 10,11 | Nearby Helpers (list) | helpers/nearby_helpers_screen.dart |
| 12 | Select Helpers | helpers/select_helpers_screen.dart |
| 13 | Helper Incoming SOS | helpers/helper_incoming_sos_screen.dart |
| 14,15 | Case Details + Timeline | cases/case_details_screen.dart |
| 16 | Report Incident | cases/report_incident_screen.dart |
| 17-20 | Evidence Upload + Hash | cases/evidence_upload_screen.dart |
| 21 | Helper Profile | helpers/helper_profile_screen.dart |
| 22,23 | Apply as Helper + Submitted | helpers/helper_application_screen.dart |
| 24 | Admin Helper Approval | admin/admin_helper_approval_screen.dart |
| 26 | Department Call | home/department_call_screen.dart |
| 27 | Admin Dashboard | admin/admin_dashboard_screen.dart |
| — | My Cases | cases/my_cases_screen.dart |
| — | Profile | profile/profile_screen.dart |

## Out of scope (require external setup, as agreed)

- **Nearby Helpers map view (screen 10):** list/filter/distance-sort is built;
  the map widget needs a Google Maps API key + billing.
- **Push notification delivery:** FCM token saving is in `UserRepository`;
  delivering pushes to devices needs Cloud Functions (Blaze plan).

## Getting started

1. `flutter pub get`
2. `dart pub global activate flutterfire_cli && flutterfire configure`
   (regenerates `firebase_options.dart`).
3. In the Firebase console enable: Authentication (Email/Password + Anonymous),
   Cloud Firestore, Storage.
4. `flutter run`

## Firestore seed data

### Emergency Directory (`emergencyNumbers/pokhara`)
```json
{
  "country": "Nepal",
  "city": "Pokhara",
  "contacts": [
    { "label": "Police", "number": "100", "iconKey": "police" },
    { "label": "Ambulance", "number": "102", "iconKey": "ambulance" },
    { "label": "Fire", "number": "101", "iconKey": "fire" }
  ]
}
```

### Helper document (`helpers/{userId}`)
```json
{
  "userId": "USER_ID",
  "name": "Test Helper",
  "phone": "9800000000",
  "location": { "lat": 28.2096, "lng": 83.9856 },
  "isAvailable": true,
  "isPoliceVerified": true,
  "skills": ["First Aid"],
  "rating": 4.8,
  "helpCount": 12
}
```

## Code quality

- Targets Flutter 3.5+ / Dart 3.5+, Material 3.
- No deprecated APIs: uses `withValues` (not `withOpacity`), `PopScope`
  patterns, `initialValue` on form dropdowns, `CardThemeData`.
- `flutter_lints` enabled via `analysis_options.yaml`.