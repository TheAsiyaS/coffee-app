# Release guide

## Before the first release

1. **Photos and brand names.** The menu uses the names, logos and photos of
   real cafés, and the photos have no licence on file. Replace them with your
   own brands and photos before you publish. Google Play removes apps that use
   other companies' brands without permission.
2. **App ID.** It is `com.skillage.coffeeapp`. To use another one, change it in
   `android/app/build.gradle.kts` (twice), the `MainActivity.kt` folder and
   package, and the iOS project. It can never change after the first upload.
3. **Support address.** Put it in `config/app.json`, and replace
   `SUPPORT_EMAIL` in `web/privacy.html` and `web/delete-account.html`. The
   "Report this answer" button for AI answers only shows when it is set.
4. **Website.** Google Play needs a public link to the privacy policy and to an
   account deletion page. Build the web app and put `build/web` on any host:

   ```sh
   flutter build web --no-web-resources-cdn \
     --dart-define-from-file=config/app.json
   ```

   The pages are `privacy.html` and `delete-account.html`. If the web app uses
   the AI, add its address to `ALLOWED_ORIGINS` in `backend/wrangler.jsonc`.

## Android

Create the upload key once. Keep the file and passwords somewhere safe and never
commit them.

```sh
keytool -genkey -v -keystore upload-keystore.jks -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Copy `android/key.properties.example` to `android/key.properties` and fill it in.
On Windows, write the path with `/`. Then raise `version` in `pubspec.yaml` and
build:

```sh
flutter build appbundle --release --dart-define-from-file=config/app.json \
  --obfuscate --split-debug-info=build/symbols
```

Upload `build/app/outputs/bundle/release/app-release.aab`. The app targets API
36, which Google Play has
[required since 31 August 2026](https://developer.android.com/google/play/requirements/target-sdk).
A personal developer account made after 13 November 2023 first needs a closed
test with 12 testers for 14 days.

### Play Console answers

- **Data safety:** accounts, orders and the diary stay on the device, so they do
  not count as collected. With AI on, the typed wish and today's caffeine total
  are sent to your server and to Google. Check whether your Gemini plan counts
  as sharing.
- **Health apps declaration:** the caffeine diary can count as nutrition
  tracking. Answer the form with that in mind.
- **AI content:** answers from AI have a report button that opens an email.
- **Icon:** `store/icon-512.png`. Listing text: `store/listing.md`.

## iOS

This needs a Mac with Xcode and an Apple developer account. Open
`ios/Runner.xcworkspace`, choose your team, and run
`flutter build ipa --dart-define-from-file=config/app.json`.

## Check by hand before each release

- Sign up, sign out, sign in, and delete the account.
- Order something, close the app and check that the order is still there.
- Open "Coffee in shops" for each brand, then again in flight mode.
- With the backend on, use "Find my coffee". The text under the picks must say
  that AI chose them.
