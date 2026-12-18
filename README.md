# Autumn Pages — Seasonal Digital Library

**Narxoz University | Cross-Platform Mobile Application Development**

*A seasonal library for every mood, every season, and every moment.*

Autumn Pages is a Flutter/Dart mobile project with 40 curated books organised by
season and mood, an online Open Library discovery catalogue, a personal reading
shelf, demo shopping cart and photo diary. It retains the original warm seasonal
palettes, generated book covers, bottom navigation and existing lab features.

![Autumn Pages app icon](assets/branding/app_icon.png)

## Features

| Screen | Functionality |
|---|---|
| Home | Seasonal themes, collections, recommendations, mood picks, favorites and profile |
| Library | 40 curated books, immediate local title/author search, season/genre filters, list/grid, swipe-delete/undo, pull-to-refresh demo arrival and reset |
| Book details | Favorite, reading status (Want to Read / Currently Reading / Finished), demo cart, copy app link |
| Explore | Real Open Library search, featured PageView carousel, Hero animation, pull-to-refresh, loading/error/retry, pagination, 400 ms debounced search and subject filtering |
| Saved Books | Favorites and reading-status filters, swipe-to-remove/undo; saved snapshots survive restart |
| Cart | One shared Provider cart and CartBloc; local demo prices, removal/undo, total, clear and persistence |
| Profile / Notes | Demo login/logout, name and notes, light/dark setting (restored before first Flutter frame) |
| Moments | Camera/gallery, caption and optional GPS; existing local diary persistence |
| Startup | Custom seasonal launcher icon and native Android/iOS splash |
| Deep links | `narxoz://library/book/a01` for curated books; the Open Library work ID for online books |

Open Library provides catalogue metadata, not a store's prices. The API UI
displays “Price unavailable” and disables its cart action if no price is
provided. The 40 local books retain their existing clearly labelled demo price.
There is no real purchase flow. Missing data is not replaced with invented
prices, reviews or API books. The authentication demo is not production security.

## Architecture

```text
lib/
  main.dart            theme bootstrap, providers and Navigator routing
  models/              Book, ApiBook, ReadingStatus, notes, moments, season
  data/                curated books, moods, local repository
  providers/           CartProvider and ShelfProvider (single sources of truth)
  blocs/               CartBloc (observes and forwards to CartProvider)
  cubits/              AuthCubit
  services/            Open Library HTTP client, SharedPreferences JSON,
                       image and location services
  screens/             original screen widgets, link resolution screen
  widgets/             reusable cards, badges, layout and API state views
  theme/               seasonal color palettes and typography
  utils/               validation
assets/branding/       source launcher and splash images
android/, ios/         native app configuration and images
test/                  original tests plus final regression tests
docs/                  requirements map, lab documentation, verification guide
```

Persistence: SharedPreferences keys `cart_books_v1` and `reading_shelf_v1`
contain versioned JSON book snapshots and reading metadata. Invalid JSON or
records are skipped safely. Existing `app_theme_dark_mode`, display name,
`saved_notes`, and `reading_moments` are unchanged. CartBloc uses the same
CartProvider rather than maintaining a second cart.

## Technologies

Flutter (Material), Dart (SDK constraint ^3.6.0), Provider, flutter_bloc,
Equatable, HTTP, SharedPreferences, image_picker, geolocator, path_provider,
flutter_test and flutter_lints. Added development tools:
flutter_launcher_icons and flutter_native_splash. Flutter's built-in Navigator
deep linking avoids introducing a runtime link dependency.

## Installation and run

Use a recent stable Flutter version (the existing project uses modern
Flutter and iOS scene lifecycle APIs), Android Studio with an installed Android
SDK and JDK 17, or Xcode/CocoaPods on macOS for iOS. Confirm the setup:

```bash
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

The submitted native launcher and splash resources are already included.
To regenerate them after modifying the artwork:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Use Android/iOS to demonstrate camera, GPS and deep links. The original
web/desktop targets are retained, but the native features are platform-specific.
Demo login: `student@narxoz.kz` / `123456` (local university demo).

## Checks before submission

```bash
flutter analyze
flutter test test/final_persistence_test.dart test/final_responsive_test.dart test/final_search_debounce_test.dart
flutter test
flutter build apk --release
```

The lockfile is preserved from the supplied project; `flutter pub get` must
resolve the two new dev dependencies and update it before committing. Existing
API tests reference an older API contract and were deliberately not edited.
See `FINAL_REPORT.md` for what was and was not run.

## Deep-link and restart demonstration

Android (installed app/device):

```bash
adb shell am force-stop com.example.autumn_pages
adb shell am start -W -a android.intent.action.VIEW -d "narxoz://library/book/a01" com.example.autumn_pages
adb shell am start -W -a android.intent.action.VIEW -d "narxoz://library/book/not_found" com.example.autumn_pages
```

iOS simulator (app installed):

```bash
xcrun simctl openurl booted "narxoz://library/book/a01"
xcrun simctl openurl booted "narxoz://library/book/not_found"
```

For an online link, open a real Explore book, press Share and copy its
`narxoz://library/book/OL...W` URL. Open that exact link while the app is running
and again after force-stopping it. Back should return to the previous screen
(or Home on cold start). Invalid/missing works show an error; network issues
offer retry.

For Kill App & Restart: favorite a local book, add it to Cart, set a reading
status, add a Note/Moment, switch to dark theme, force-stop the app (do not clear
app data or uninstall), reopen and verify all data. Remove the saved entries
and switch back to light, force-stop and reopen again. See FINAL_REPORT.md for
the expanded checklist.

## Screenshots

The icon above is real project artwork, not an app screenshot. Main-screen
screenshots are pending device execution. See [capture checklist](docs/screenshots/README.md)
for required screenshots and exact commands. Add the actual captures here before submission.

## GitHub

Work in your original clone. Copy these source changes over the matching
project files (do not replace the `.git` directory). Run the checks, add real
screenshots, review `git diff`, and commit only the reviewed changes with a
descriptive message. No commits or Git history changes were made in this ZIP.
