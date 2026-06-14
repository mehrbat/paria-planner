# Paria Planner

Paria Planner is a Persian Flutter mobile app for monthly, weekly, and daily planning. It stores all data locally in a SQLite file on the device.

## What You Need

Install these once on the computer that will build or run the app:

1. Flutter SDK: <https://docs.flutter.dev/get-started/install>
2. Android Studio, if you want to run on Android.
3. Xcode, if you want to run on iPhone or iOS Simulator. This is only for macOS.
4. Git, if you want to download the project from GitHub.

After installing Flutter, open Terminal and run:

```sh
flutter doctor
```

Flutter Doctor will tell you what is missing. Follow the instructions it prints until the Android or iOS section is ready.

## Download The Project

```sh
git clone git@github.com:mehrbat/paria-planner.git
cd paria-planner
git checkout flutter-mobile
```

If SSH is not set up on your computer, use this instead:

```sh
git clone https://github.com/mehrbat/paria-planner.git
cd paria-planner
git checkout flutter-mobile
```

## First Run

Install the app packages:

```sh
flutter pub get
```

List connected devices:

```sh
flutter devices
```

Run the app:

```sh
flutter run
```

If more than one device is connected, Flutter may ask you to choose one. You can also run on a specific device:

```sh
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the device id shown by `flutter devices`.

## Build App Files

Android APK:

```sh
flutter build apk
```

iOS build without App Store signing:

```sh
flutter build ios --no-codesign
```

For installing on a real iPhone or publishing to the App Store, open the `ios` folder in Xcode and configure signing with an Apple Developer account.

## Local Database

The app creates a local SQLite database named:

```text
paria_planner.sqlite
```

It is stored in the app documents folder on the device. Database files are ignored by Git, so private planner data should not be committed.

## Useful Commands

Format code:

```sh
dart format .
```

Check code:

```sh
flutter analyze
```

Run tests:

```sh
flutter test
```

## Troubleshooting

If `flutter run` does not find a device:

1. Connect a phone with a USB cable, or start an emulator/simulator.
2. Run `flutter devices`.
3. Run `flutter doctor` and fix the missing Android Studio, Android SDK, or Xcode items.

If Android build fails because the Android SDK is missing, install Android Studio and open it once so it can install the SDK.

If iOS build fails because Xcode signing is missing, open the iOS project in Xcode and select a development team.
