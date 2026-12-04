# Release status and checklist

Short version: the app builds and passes its tests, and the repo holds the store material. It is **not ready to submit** to the App Store or Google Play, for the reasons under "What reviewers would reject".

## Ready in the repo
| Item | State |
|---|---|
| App id / package | `com.wilo101.malaab` (Android and iOS) |
| Version / build | 1.0.0+1 (pubspec.yaml) |
| App icon | Done: 1024 master, Android adaptive icon, iOS icon set (flutter_launcher_icons) |
| Launch screen | Done: green splash with logo, Android (incl. Android 12) and iOS (flutter_native_splash) |
| Permissions | Android: INTERNET only. iOS: no permission prompts, no usage-description keys needed |
| Languages | Arabic (default, RTL) and English declared on iOS; app handles RTL |
| Privacy policy and terms | Written in `docs/privacy.md` and `docs/terms.md` (Arabic and English). Served by GitHub Pages once Pages is on |
| Store text (ar/en), keywords, Data safety and App Privacy answers | `store/LISTING.md` |
| Screenshots | `store/screenshots/ios-6.5in` (1284x2778), `store/screenshots/play-phone` (1080x2160), ar and en. Rendered by Flutter's test renderer, not a device |
| Play feature graphic | `store/play-feature-graphic-1024x500.png` |
| Tests | 19 Flutter tests, 6 payment-server tests, `flutter analyze` clean |
| CI | `.github/workflows/ci.yml`: format, analyze, test, server tests, Android APK, Android AAB, iOS build without signing |

## Not done: needs accounts, money or keys
| Item | Why | Cost |
|---|---|---|
| Apple Developer Program | Needed for certificates, provisioning, TestFlight and App Store | $99 per year (check Apple's page, price can change) |
| Google Play Console | Needed to upload an AAB | $25 one-time (check Google's page) |
| Android upload keystore | Generate with `keytool`, keep the file and passwords private, add `android/key.properties`. Not generated here: the vault stores text secrets, not a keystore file. Losing it complicates updates (Play App Signing helps) | free |
| iOS signing | Certificate and provisioning profile need the Apple account and a Mac or CI macOS runner with secrets | with Apple fee |
| Hosted payment server | `server/` must run on HTTPS somewhere and the app must be built with `--dart-define=PAYMENT_API_URL=https://...` | hosting cost |
| Live Tap keys | Tap must approve a merchant account first. Until then payments are sandbox only | Tap fees |
| Real venues and availability | Replace the sample data with a backend or partner feeds | n/a |
| GitHub Pages | Turn on Pages for `main` /docs so the privacy URL resolves | free |
| Non-Android-SDK builds | The AAB and APK are built in CI. They were not built on the authoring machine (no Android SDK there) | free |

Nothing was bought and nothing was submitted.

## What reviewers would reject (honest list)
1. **Sample data presented as real venues** (Apple 2.1 App Completeness and 2.3 Accurate Metadata, Google Play "Deceptive Behavior"). The venues, prices and slots are made up, and the photos are illustrations of other courts. A booking reserves nothing.
2. **Sandbox payments.** A "pay deposit" button that moves no money, backed by a test key, is a demo. Reviewers expect working payment or no payment.
3. **No backend.** Bookings live on one device. Two users could "book" the same slot. Apps whose core function does not work for real users get rejected for minimum functionality (Apple 4.2).
4. **No account or contact for support and no real business behind it.** Both stores want a real support contact and, for real-world booking apps, a legitimate operator; payments for physical services must go through an approved processor (Tap is fine once live).
5. **Google Play new-account testing rule.** New personal developer accounts have had to run a closed test with a minimum number of testers for a set period before production. Check Google's current rules.
6. **Screenshots** are rendered, not captured on a device, and show sample data. Apple wants screenshots that represent the real app.

Path to a submittable app: real venue data and bookings backend, live Tap account, hosted server, then signing and submission through the two developer accounts.

## Steps once the accounts exist
1. Android: `keytool -genkey -v -keystore upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000`, create `android/key.properties`, run `flutter build appbundle`, upload in Play Console.
2. iOS: enroll, create the App ID `com.wilo101.malaab`, certificate and profile, `flutter build ipa`, upload with Transporter or `xcrun altool`.
3. Fill the store forms from `store/LISTING.md`.
