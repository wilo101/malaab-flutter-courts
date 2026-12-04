# Malaab (ملعب)

[![CI](https://github.com/wilo101/malaab-flutter-courts/actions/workflows/ci.yml/badge.svg)](https://github.com/wilo101/malaab-flutter-courts/actions/workflows/ci.yml)

A Flutter app for booking padel and football courts: browse venues, pick a day and a one-hour slot, pay a 30% deposit. Arabic (RTL) is the default language, English is one tap away.

## What is real and what is not
- **Real:** the Flutter app (iOS and Android projects), slot logic, deposit maths, bookings stored on the device, Arabic RTL, and a Tap Payments integration through a small Node server that holds the secret key.
- **Sandbox only:** payments run against Tap's **test** API. No real money moves. The app says so on the checkout and settings screens.
- **Sample data:** venues, prices and availability are made up. There is no venue backend, no accounts and no push notifications.
- **Local test mode:** without a payment server configured, the app charges nothing and confirms bookings locally. It says so on screen.

## Run it
```
flutter pub get
flutter test
flutter run                      # local test mode, nothing charged
```
With Tap sandbox:
```
cd server && cp .env.example .env     # put your Tap TEST secret key in .env
TAP_SECRET_KEY=sk_test_... node index.js
flutter run --dart-define=PAYMENT_API_URL=http://<your-ip>:8787
```
Use Tap's test cards on the hosted payment page. Keys are never committed.

## CI
GitHub Actions (`.github/workflows/ci.yml`): format check, `flutter analyze`, `flutter test`, payment server tests, Android release APK build, and an iOS build with code signing disabled.

## Release status
Build-ready, not published. Store release needs an Apple Developer account and a Google Play account plus signing keys, see [docs/RELEASE.md](docs/RELEASE.md).

## Project flow
Work is tracked as GitHub issues grouped in milestones: see the Issues and Milestones tabs.
