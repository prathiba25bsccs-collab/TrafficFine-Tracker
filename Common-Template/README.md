













# TrafficFine Tracker

**Stay Updated. Stay Fine-Free.**

TrafficFine Tracker is a Flutter mobile application for vehicle owners to check pending traffic challans, view violation details, manage multiple registered vehicles, keep track of payment history, and receive due-date and new-challan alerts.

> **Important integration note:** This build runs in **sample data (demo) mode**. No unrestricted public API is available from the official [eChallan Parivahan portal](https://echallan.parivahan.gov.in/). All displayed challan records are clearly labelled sample records, and payment links point only to the official portal. Live challan lookup, new-challan detection, scheduled reminders and authentication require authorized backend integrations (see [Configuration & API integration](#configuration--api-integration)).

## Features

- Welcome / onboarding screen with app benefits and quick actions.
- Local demo registration, login, forgot-password (with validation and password visibility toggle). **No external authentication provider is connected.**
- Dashboard with registered vehicle count, pending challan count, total pending fine amount, recent challans, quick check, vehicles, and recent notifications.
- My Vehicles: add, edit, remove and validate Indian registration numbers.
- Check Challans: registration-number validation, loading/error/empty states, and search-again.
- Challan results with status badges (Pending / Paid / Overdue), pending fine total, filters (All / Pending / Paid / Overdue) and sorting (latest, oldest, highest/lowest fine, nearest due date), plus reset filters.
- Challan details: reference number, vehicle, category, offense description, date/time, location, fine, due date, issuing authority, status, and Pay Now when a verified official URL exists.
- Challan history with paid / unpaid filter.
- Payment interface that opens only verified `https://*.gov.in` official URLs via `url_launcher`; never marks a challan paid simply because a link was opened.
- Payment status tracking: Pending, Payment Initiated, Verification Required, Paid, Overdue — driven by verified confirmation only.
- Application notifications with read/unread state, mark-as-read, and dedupe keys.
- Due-date reminders & new-challan alerts generated locally in demo mode with configurable preferences; backend scheduling/webhooks required for delivery while the app is closed.
- Profile management and Settings (notification categories, reminder lead days, theme, privacy, help, about, logout).
- Material 3 light & dark theme, responsive layout, reusable components.

## Technologies Used

- **Flutter / Dart** (Material 3)
- `provider` — state management
- `go_router` — declarative navigation & bottom navigation shell
- `shared_preferences` — local persistence for demo mode
- `url_launcher` — opening the official eChallan payment portal securely
- `intl` — date and INR currency formatting
- `uuid` — notification identifiers

## Installation Instructions

Prerequisites: Flutter SDK (stable) with Dart 3.5+, Android Studio / VS Code, Chrome (for web).

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Web
flutter run                             # Android emulator / device
flutter build apk --release
```

## Project Structure

```text
Common-Template/
├── Source-Code/
│   ├── lib/
│   │   ├── main.dart                 # App entry point
│   │   ├── app/app.dart              # MaterialApp.router + theming
│   │   ├── core/
│   │   │   ├── constants/            # Colors, spacing, strings
│   │   │   ├── theme/                # Typography, input & theme definitions
│   │   │   ├── utils/                # Validators, formatters
│   │   │   └── widgets/              # Buttons, inputs, cards, badges, feedback
│   │   ├── models/                   # Challan, Vehicle, UserProfile, AppNotification, ReminderSettings
│   │   ├── services/                 # AppState, ChallanRepository, MockChallanRepository, MockData
│   │   ├── routing/                  # GoRouter configuration & AppShell
│   │   └── features/
│   │       ├── auth/                 # Welcome, register, login, forgot password
│   │       ├── dashboard/            # Home dashboard
│   │       ├── vehicles/             # My Vehicles + add/edit form
│   │       ├── challans/             # Check, results, details, history, payment
│   │       ├── notifications/        # Notification centre
│   │       ├── profile/              # Profile + edit
│   │       └── settings/             # Preferences, privacy, help, about
│   ├── test/                         # Unit & widget tests
│   └── pubspec.yaml
├── assets/                           # Screenshots & images
├── apk/                              # Release artifacts
└── setup/                            # Common Template agent & tooling
```

## Configuration & API Integration

No API keys or secrets are bundled. To connect live services:

1. **Challan data:** Implement `ChallanRepository` (`lib/services/challan_repository.dart`) against an **authorized** Parivahan / state traffic police / certified aggregator backend. Replace `MockChallanRepository` in `AppState.initialize()`. Never scrape or present fabricated government records.
2. **Authentication:** Replace the local demo login in `AppState` with a real provider (e.g., Firebase Auth / OAuth) secured with HTTPS, proper token storage, and server-side authorization per user.
3. **Scheduled reminders & new-challan alerts:** Add a backend job (Cloud Scheduler / cron / FCM / webhooks) that polls authorized data sources, deduplicates by challan ID and due-date key, and delivers email/push notifications. Local generation in `AppState.refreshDerivedAlerts()` is for demo visibility only.
4. **Payments:** Keep using only the verified official payment URL returned by the authorized data source. Payment status must be confirmed via backend verification, never by link click.
5. **Security:** Store secrets in environment variables / server-side secret managers, enforce HTTPS, validate vehicle numbers and user inputs, and scope all vehicle/challan reads to the authenticated user.

## License / Template

Built inside the **Common-Template** Flutter repository structure. Mandatory template folders (`setup/`, `assets/`, `apk/`, `Source-Code/`) are preserved.
