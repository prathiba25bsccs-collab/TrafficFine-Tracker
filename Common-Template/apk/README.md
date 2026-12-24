# TrafficFine Tracker

## Description

**TrafficFine Tracker** is a Flutter mobile application for tracking vehicle traffic challans. It helps users view pending fines, maintain vehicle details, check recorded challans, receive in-app alerts, and open the official payment process through the eChallan/Parivahan website.

This APK is a demo build and uses local sample data. It does not provide live challan verification or process real payments.

## Five Main Features

1. **Vehicle Management** - Add, edit, remove, and check registered vehicles.
2. **Challan Search and History** - Search by registration number and view challan details, fines, due dates, and payment status.
3. **Dashboard Summary** - View the total pending fine, vehicle count, recent challans, and quick navigation.
4. **Notifications and Reminders** - Manage due-date, overdue, and new-challan alerts.
5. **Profile, Settings, and Appearance** - Update the demo user profile and switch between system, light, or dark theme.

## Sequence of Coding

1. Created the Flutter project and configured Android and Web platforms.
2. Added the app theme, colors, text styles, reusable widgets, and spacing.
3. Created vehicle, challan, notification, profile, and reminder models.
4. Built authentication and onboarding screens with local demo storage.
5. Implemented the dashboard and bottom navigation with GoRouter.
6. Added vehicle registration and challan search screens.
7. Connected challan details, filtering, history, and payment-link screens.
8. Added notification preferences, reminder settings, and theme settings.
9. Stored application data locally using `SharedPreferences`.
10. Added tests, generated a release APK, and prepared this documentation.

## Technical Aspects

- **Framework:** Flutter
- **Language:** Dart
- **State Management:** Provider with `ChangeNotifier`
- **Routing:** GoRouter
- **Local Storage:** SharedPreferences
- **Data Source:** Mock challan repository and sample data
- **Authentication:** Local demo registration and login storage
- **Payment:** Official external eChallan/Parivahan link
- **Supported Theme:** System, light, and dark modes
- **Package Name:** `com.example.trafficfine_tracker`
- **APK File:** `TrafficFine-Tracker-release.apk`

## Outcomes

- Provides a clear interface for monitoring vehicle challans.
- Reduces the chance of missing a challan due date.
- Gives users quick access to challan and vehicle information.
- Demonstrates navigation, local storage, state management, and Flutter UI development.
- Keeps real payments on the official government payment portal instead of collecting payment details inside the app.

## How the End User Uses the App

1. Install the APK on an Android phone.
2. Open the app and complete the welcome/onboarding screen.
3. Register or log in using the demo account feature.
4. Add vehicle registration numbers under **My Vehicles**.
5. Open **Check Challans** or select a saved vehicle.
6. Review challan results and open a challan for complete details.
7. Use **Pay Now** to open the official payment portal when real challan information is available.
8. Check the dashboard and notifications for pending fines and due-date alerts.

> The end user should verify every challan and make payments only on the official eChallan/Parivahan portal. This demo app must not be used as a substitute for official government records.

## Workflow

```text
App Start
  -> Welcome / Onboarding
  -> Demo Registration or Login
  -> Dashboard
       -> Check Challans
       -> Add or Manage Vehicles
       -> View Challan Details
       -> Open Official Payment Portal
       -> View Notifications
       -> Change Settings or Theme
```

## Feature Enhancement

- Connect to a live government or authorised challan API.
- Add secure real-user authentication and cloud database storage.
- Add a working backend for push and email notifications.
- Integrate verified payment status and transaction history.
- Add OCR or camera support for vehicle registration numbers.
- Add multi-language support and regional Indian languages.
- Add role-based access for fleet owners and transport businesses.
- Enable cloud backup and synchronization across devices.
- Add map-based views and location history for violations.
- Improve verification and security before enabling public release.

## APK Information

- **Built:** 2026-12-23
- **Build Command:** `flutter build apk --release`
- **Build Folder:** Run the command from the `Source-Code/` directory
- **Release Type:** Sample-data demo build
- **External Services:** No live eChallan API or external authentication is connected

## Installation

1. Copy `TrafficFine-Tracker-release.apk` to an Android device.
2. Open the APK file from the device file manager.
3. Allow installation from unknown sources if Android requests permission.
4. Tap **Install**, then open **TrafficFine Tracker**.