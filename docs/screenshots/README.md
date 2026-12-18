# Submission screenshots

Actual screenshots must be captured from the running Flutter app. No app screenshot
is supplied here because Flutter, the Android SDK and a mobile emulator are not
available in the editing environment. The native icon and splash artwork is in
`assets/branding/`; it is not a screenshot.

Run the app on Android or iOS, then save these captures in this directory:

- `01_home.png` — Home, autumn theme
- `02_library.png` — Library search/list or grid
- `03_book_details.png` — a curated book, including favorite/status
- `04_explore.png` — successfully loaded real Open Library results
- `05_cart.png` — a nonempty cart
- `06_saved_books.png` — reading shelf
- `07_moments.png` — Moments diary (use non-private example photo)
- `08_dark_theme.png` — dark theme after restarting

Android: `adb shell screencap -p /sdcard/autumn.png` then
`adb pull /sdcard/autumn.png docs/screenshots/01_home.png` (change filename for each).
iOS simulator: Cmd+S, or `xcrun simctl io booted screenshot docs/screenshots/01_home.png`.

After capturing the files, embed them in README.md, e.g.
`![Home screen](docs/screenshots/01_home.png)`. Do not mark the Explore capture as
a successful request if the screen is showing a network error.
