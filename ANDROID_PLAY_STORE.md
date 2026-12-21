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

To turn GPS coordinates into an address, each user supplies their own Google Maps API key in **Settings → Google Maps API Key**. Enable billing, the Maps JavaScript API, and the Geocoding API in that key's Google Cloud project; allow both APIs in any API restrictions. For the hosted website, restrict the key to `https://trevorrettinger.github.io/Site-Vault/*`. Google bills address lookups to the project associated with the key; users are responsible for using their own key. The key is stored in the browser, scoped to the signed-in user and device, but is accessible to people with access to that browser. Previously saved keys must be entered again. When a user taps **GPS + Address**, coordinates are sent to Google for reverse geocoding; the approximate address and coordinates are saved in the tool location. Users should review the result before saving. Mobile data charges depend on the user's carrier; GPS itself normally has no separate charge.
