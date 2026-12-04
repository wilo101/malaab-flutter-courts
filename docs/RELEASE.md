# Release checklist

What is done in the repo:
- Application ID `com.wilo101.malaab`, app name, launcher icons (Android adaptive and iOS), INTERNET permission, Arabic and English declared.
- Android release signing reads `android/key.properties` when present. CI builds with the debug key, which Google Play does not accept.
- iOS builds in CI with `--no-codesign`.

What still needs the owner (not done, needs accounts or secrets):
1. Create an upload keystore, add `android/key.properties` (storeFile, storePassword, keyAlias, keyPassword), build `flutter build appbundle`, upload to Google Play Console.
2. Apple Developer account, a distribution certificate and provisioning profile, then `flutter build ipa` and upload through App Store Connect.
3. Host `server/` somewhere with HTTPS, set `TAP_SECRET_KEY` (a live key only after Tap approves the merchant account), and build the app with `--dart-define=PAYMENT_API_URL=https://...`.
4. Store listing: screenshots, privacy policy, descriptions. Real venues and a real booking backend replace the sample data.
