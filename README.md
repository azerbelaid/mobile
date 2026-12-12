# FLT13 — MediCare (Medicine Reminder App)

A beginner-friendly Flutter mini-project with **5 main pages**, Firebase Authentication,
Cloud Firestore, and local daily notifications.

## App pages

1. **Home** — overview and medicine counters.
2. **Medicines** — add, edit, pause, and delete medicines.
3. **Schedule** — view daily reminder times.
4. **History** — view doses recorded as taken.
5. **Profile** — account information, sync note, and sign out.

The sign-in / create-account screen appears before the five main pages.

## Architecture

```text
lib/
  main.dart
  models/
    medication.dart
  services/
    auth_service.dart
    medication_service.dart
    notification_service.dart
  screens/
    auth_gate.dart
    login_screen.dart
    main_shell.dart
    pages/
      dashboard_page.dart
      medicines_page.dart
      schedule_page.dart
      history_page.dart
      profile_page.dart
  widgets/
    medication_form.dart
```

- `models`: simple data model.
- `services`: Firebase and notification logic.
- `screens`: app pages and navigation.
- `widgets`: reusable form UI.

## Requirements

- Flutter SDK installed.
- Android SDK and an Android emulator or Android phone.
- A Firebase project.
- Internet connection for Firebase setup and cloud sync.

## 1. Extract and prepare the Flutter project

Extract the ZIP. In CMD, go to the extracted folder, for example:

```cmd
cd C:\Users\YORI\Downloads\medicine_reminder_app
```

This ZIP contains the readable Flutter source and package configuration. Generate the Android platform files with your installed Flutter SDK:

```cmd
flutter create --platforms=android --org com.example .
```

This keeps the existing `lib` source and creates the Android Gradle files for your Flutter version.

Open the folder in VS Code:

```cmd
code .
```

## 2. Create and connect Firebase

1. Open https://console.firebase.google.com/
2. Create a Firebase project.
3. Add an **Android app** to the Firebase project.
4. Use this Android package name:

   `com.example.medicine_reminder`

   If you change the Android package name, use the same name in Firebase.
5. In Firebase Console, open **Authentication → Sign-in method** and enable **Email/Password**.
6. Open **Firestore Database → Create database**.
7. Install the FlutterFire CLI once:

```cmd
dart pub global activate flutterfire_cli
```

If Windows cannot find `flutterfire`, add Dart's pub-cache bin folder to PATH. Common location:

```text
C:\Users\YORI\AppData\Local\Pub\Cache\bin
```

8. From the project folder run:

```cmd
flutterfire configure
```

Choose your Firebase project and Android platform. This generates `lib/firebase_options.dart` and configures the Android Firebase plugin.

9. Update `lib/main.dart`: add this import:

```dart
import 'firebase_options.dart';
```

Then replace:

```dart
await Firebase.initializeApp();
```

with:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

10. Open `android/app/src/main/AndroidManifest.xml`. Add these permissions directly below the opening `<manifest>` tag:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

Inside the `<application>` element, add these two receivers before `</application>`:

```xml
<receiver
    android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver
    android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

## 3. Configure Firestore security rules

In Firebase Console → Firestore Database → Rules, paste the contents of `firestore.rules` and publish.

These rules ensure a signed-in user can access only their own `users/{uid}` data.

## 4. Install packages

From the project folder:

```cmd
flutter pub get
```

## 5. Run on your Android emulator

Start your Pixel emulator first. Check:

```cmd
flutter devices
```

Then run (your emulator ID may differ):

```cmd
flutter run -d emulator-5554
```

Or open the project in VS Code, select the emulator in the device selector, and press **F5**.

## 6. Test the app

1. Create an account using an email and password.
2. Open **Medicines** and add a medicine.
3. Add one or more reminder times a few minutes ahead.
4. Allow notification permission when Android asks.
5. Open **Schedule** to see the daily reminders.
6. Tap **Mark taken** beside a schedule item to record a dose.
7. Open **History** to see the dose records.

## Important notes

- Firebase configuration is unique to your Firebase project. It is intentionally not included in this ZIP.
- Reminder notifications are scheduled locally on the device; medicine and dose-history data are stored in Cloud Firestore.
- The current timezone in `notification_service.dart` is set to `Africa/Tunis`. Change it if you use the app in another timezone.
- This beginner version records a dose when the user marks it as taken. It does not automatically detect whether a medicine was swallowed.
- This app is an educational organizer, not a medical device. It does not recommend medicines, doses, or treatment changes.
