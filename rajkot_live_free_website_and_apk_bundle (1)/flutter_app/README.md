# Rajkot Live — Flutter starter app

A Gujarati-first Rajkot city news reader. It fetches the Rajkot RSS feed from Gujarat Post, shows headlines/snippets, opens the original article, supports sharing and locally saved stories.

## Important before publishing
- This is a working starter project, not a finished/approved Play Store release.
- The configured feed is `https://gujaratpost.in/rss/rajkot.xml`. Confirm that the publisher permits your intended use and keep attribution/link-back. This app intentionally opens the original article instead of copying full articles.
- Add more verified Rajkot sources only after checking their RSS/API terms and reliability.
- Replace the package ID (`com.example.rajkot_live_news`) with a unique ID you own before the first Play upload.
- Add a real support email and a public privacy-policy URL before submitting.
- Test the feed on real Android devices and handle source outages.

## Run on Windows
1. Install Flutter SDK and Android Studio.
2. Extract this ZIP.
3. Open Command Prompt in this folder.
4. Run:
   ```
   flutter doctor
   flutter pub get
   flutter run
   ```
5. Connect an Android phone with USB debugging enabled, or start an Android emulator.

## Build Android App Bundle
```
flutter build appbundle --release
```
The Play Store upload file is generated at:
`build/app/outputs/bundle/release/app-release.aab`

## Publish
1. Create a Google Play Console account at https://play.google.com/console/
2. Complete identity/contact verification and pay Google's one-time full-distribution registration fee (currently US$25).
3. Create the app, choose app name/language/category, complete Data safety, content rating, ads declaration, app access and store listing.
4. Upload the `.aab` to Internal testing first.
5. For new personal developer accounts, Google currently requires a closed test with at least 12 opted-in testers continuously for 14 days before applying for production access. Check the current Play Console dashboard.
6. Complete the store listing: 512x512 app icon, phone screenshots, feature graphic, short/full description, support email and privacy policy.
7. Apply for production access and submit for review.

## Free options
- Flutter SDK and Android Studio are free.
- You can distribute an APK directly to testers for free (outside Play Store).
- A free static website/PWA can be hosted on GitHub Pages or Cloudflare Pages, but that is not the same as publishing in Google Play.
- Full public Play Store distribution has Google's registration fee.

## Suggested next development
Add a secure editor/admin page and a small backend so you can post verified local alerts, civic notices, events and job updates yourself. Do not put admin passwords or secret API keys inside the mobile app.
