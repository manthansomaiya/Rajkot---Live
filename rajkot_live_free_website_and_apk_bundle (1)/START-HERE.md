# Rajkot Live — free website + Android APK starter bundle

This bundle contains:
- `website/`: static installable PWA website.
- `flutter_app/`: Flutter Android source app.
- `.github/workflows/build-apk.yml`: GitHub Actions workflow to build an APK in the cloud.

## Part A — publish the website for free
Read `website/README-WEBSITE.md`. Recommended: Cloudflare Pages Direct Upload: upload the contents of `website/`, not the parent folder, so `index.html` is at the site root. Alternatively, create a separate public GitHub repository for the website and upload the contents of `website/` to its root, then enable Pages.

## Part B — build the Android APK for free
1. Create a public GitHub repository for your project.
2. Upload the contents of this bundle, preserving the `website/` and `flutter_app/` folders and the root `.github/` folder.
3. Open the repository's Actions tab.
4. Select **Build Rajkot Live APK** and choose **Run workflow**. Alternatively push a commit changing a file in `flutter_app/`.
5. Wait for the workflow to finish successfully.
6. Open the completed workflow run, find **Artifacts**, and download `rajkot-live-release-apk`.
7. Extract the downloaded artifact. It contains `app-release.apk`.
8. Transfer the APK to an Android phone and open it. Android may ask you to allow installation from that browser or file manager; only install APKs from a source you trust.

The workflow generates the Android platform files and builds a release APK using GitHub Actions. This is not a Play Store publication. For a long-term public release, create and securely manage your own release signing key; never commit a keystore or passwords to a public repository.

## Part C — share with users
- Share your public website link.
- Share the APK download link from a GitHub Release or another trusted file host.
- Explain that Android users may need to allow installs from the app they used to download the APK.

## Honest limitations / launch checklist
- The website feed currently uses RSS2JSON to convert the Gujarat Post Rajkot RSS feed. Free third-party conversion services can impose limits or stop working; test it before sharing publicly.
- Confirm the publisher's RSS reuse terms and attribution requirements. This starter displays headlines/snippets and links to the original publisher.
- The app is a starter and is not a newsroom CMS. There is no admin dashboard, reporter login, verified breaking-alert backend, push notification service, or independent live traffic feed yet.
- Replace the privacy-policy placeholders with your actual contact details and host the policy publicly before collecting analytics, accounts or other user data.
- A direct APK and website can be distributed free. Google Play Store distribution is separate and has its own registration fee.
