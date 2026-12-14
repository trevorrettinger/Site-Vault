# Android / Google Play build

The Android app wraps the locally bundled Jobsite ToolVault website using Capacitor.
Its permanent Android application ID is `com.trevorrettinger.jobsitevault`.

## Generate the Android project

Install Node.js 24 or newer and Android Studio with its Android SDK. From the repository root:

```sh
npm install
npm run android:sync
npm run android:open
```

In Android Studio, allow Gradle sync and SDK installation to complete. Select **Build → Generate Signed Bundle / APK → Android App Bundle**, then create and securely back up a signing key. Never commit the signing key or its passwords.

The generated `android/` project is included in this repository. `npm run android:add` is only for regenerating it if that directory is removed.

## Supabase email confirmation

The app's authentication backend is Supabase. In **Authentication → URL Configuration**, keep `https://trevorrettinger.github.io/Site-Vault/` in the redirect URL allowlist. Email confirmation links open the website; after confirming, return to the Android app and sign in.

## Publish

Create a Google Play developer account, complete the Play Console app setup and required policy forms, then upload the signed `.aab` for testing and review. Publishing is not automatic; Google Play approval is required.

The app needs internet access for sign-in and cloud inventory. A GitHub Pages-hosted Capacitor app does not require the domain association used by Trusted Web Activities.

The Android app requests location permission only when the user uses the GPS control to record a tool's current location. Reflect this and the Supabase account/inventory data in the Play Console privacy and Data safety declarations.

## Google Maps address lookup

To turn GPS coordinates into an address, create a Google Maps API key in Google Cloud, enable billing and the Maps JavaScript API, then add the key in **Settings → Google Maps API Key** in the app. For the hosted website, restrict the key to `https://trevorrettinger.github.io/Site-Vault/*`. The key stays in that browser's local storage. When a user taps **GPS + Address**, the coordinates are sent to Google for reverse geocoding; the returned address and coordinates are saved in the tool location.
