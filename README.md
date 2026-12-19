# Claim Deck

Flutter companion app for **Match Master** daily rewards, built on the
claiminme API (`/api/v1/match-master/...`). It follows the same API contract
and architecture as DailyDiceLinks: Dio + device-token auth, repositories that
return `Either<Failure, T>`, Cubits, GetIt and go_router.

<p>
  <img src="docs/screenshots/home_dark.png" width="200">
  <img src="docs/screenshots/details_claimed.png" width="200">
  <img src="docs/screenshots/settings.png" width="200">
  <img src="docs/screenshots/app_settings_khmer_dark.png" width="200">
</p>

## Screens

| Screen | Route | What it does |
| --- | --- | --- |
| Home (tab) | `/` | Today's drops, available/claimed stats, featured reward, latest list |
| History (tab) | `/history` | Claimed rewards, paginated, with total |
| Settings (tab) | `/settings` | Settings, More apps, Check for update, Rate this app, Privacy policy |
| Reward details | `/reward` | Claim, share, copy link, view/share counts, type/release/expiry, how to claim, rate card |
| More rewards | `/rewards` | Every active reward, infinite scroll |
| App settings | `/app-settings` | Appearance (System/Light/Dark), daily reminder + time, system notification settings, language (System/English/Khmer), storage (cache size, clear cache, reset preferences) |

## API

| Call | Used for |
| --- | --- |
| `POST users/register-device` | Every launch; stores `device_token`, sends the FCM token, returns ad units |
| `GET users/device/version?build_version=` | Update check (on launch and in Settings) |
| `GET posts/daily` | Home |
| `GET posts?page=&row=` | More rewards |
| `GET posts/claimed-history?page=&row=` | History |
| `POST posts/{id}/view` | When a reward is opened |
| `POST posts/{id}/claim` | Claim button, then the reward link opens in Match Masters |
| `POST posts/{id}/share` | After the share sheet completes |

All authenticated calls send `Device-Authorization: <token>`. A claim, share
or view is broadcast through `RewardsRepository.updates`, so Home, More rewards
and History update without re-fetching.

## Run

```bash
flutter pub get
flutter run --dart-define-from-file=.env
```

Preview every screen offline with sample data (does not touch the API):

```bash
flutter run --dart-define=DEMO_MODE=true
```

```bash
flutter analyze
flutter test
```

Regenerate icons/splash after changing the logo:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Project layout

```
lib/
├── app/                 # MaterialApp, device gate, router, bottom-nav shell
├── core/                # constants, network (Dio, envelope, demo API), errors,
│                        # theme, services (links, reminders, storage), widgets
├── features/
│   ├── device/          # register-device + token cache
│   ├── rewards/         # Home, Details, More rewards (repository + cubits)
│   ├── history/         # History tab
│   └── settings/        # Settings hub, App settings, preferences, update check
├── l10n/                # app_en.arb, app_km.arb (generated localizations)
├── injection_container.dart
└── main.dart
```

## Ads (Android only)

- Ad unit IDs come from the API: ClaimInMe admin > Game > Android. Each format
  needs its unit ID, its toggle on, and the platform active. Anything else
  means that format is hidden. No app update is needed to change them.
- Debug and profile builds always use Google's test units.
- Banner above the navigation bar, native card in Reward details, interstitial
  when leaving a reward after every 3 new claims (at least 90 seconds apart).
  Rewarded units are ignored: claiming stays free.
- No ad is requested before Google's consent form (UMP) allows it. Create the
  message in AdMob > Privacy & messaging. Where the law requires it, Settings
  shows "Ad privacy choices".
- `--dart-define=ADS_ENABLED=false` hides ads, e.g. for screenshots.

## Push notifications (Android only)

Push stays off until `android/app/google-services.json` exists (Firebase
console > Android app `com.claiminme.claimdeck`). It must belong to the same
Firebase project as the service account saved in the ClaimInMe admin. The FCM
token is sent with `register-device`; pushes use the `rewards` channel.

## Release to Google Play

1. `android/key.properties` and `android/upload-keystore.jks` hold the upload
   key. Both are gitignored. **Back them up somewhere safe.**
2. Copy `android/admob.properties.example` to `android/admob.properties` and
   paste the AdMob app ID.
3. Set `PRIVACY_POLICY_URL` and `MORE_APPS_URL` in `.env`.
4. Raise `version:` in `pubspec.yaml` (the number after `+` must grow each time).
5. Build:

```bash
flutter build appbundle --release --dart-define-from-file=.env
```

The bundle is written to `build/app/outputs/bundle/release/app-release.aab`.
The build stops if the signing key or AdMob app ID is missing. For a local
check only, never for upload:

```bash
ORG_GRADLE_PROJECT_allowNonProductionRelease=true flutter build apk --release --dart-define=DEMO_MODE=true
```

## Still open

- Add `match-master` Application rows in the admin so the update check has data.
- Khmer strings are a first draft and should be reviewed by a native speaker.
