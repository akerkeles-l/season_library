# Requirements map (LW8–LW13)

| Lab | Requirement | Where |
|---|---|---|
| LW8 | `ListView.separated`, `GridView.builder` (`childAspectRatio: 0.72`), grid/list toggle | `lib/screens/library_screen.dart` |
| LW8 | `RefreshIndicator`, 1.5 s delay, adds "New Arrival (New #41)" at the top (id starts with `new_`, genre "Demo") | `_refresh` in `library_screen.dart` |
| LW8 | `Dismissible` (right-to-left, red background, `ValueKey`), SnackBar UNDO restores the real index | `_buildList`, `_deleteBook` |
| LW8 | Empty state + Reset Catalog (AppBar button and empty-state button) | `build`, `_resetCatalog` |
| LW9 | `CartProvider` (`ChangeNotifier`) + `ChangeNotifierProvider`, live badge, total, remove, clear | `lib/providers/cart_provider.dart`, `lib/main.dart`, `lib/widgets/cart_badge_button.dart` |
| LW10 | `http` GET requests, JSON parsing, async/await, loading / success / empty / error, Retry, RefreshIndicator, HTTP status codes (429, non-200), **15 s timeout**, pagination (`_page`/`_limit`, Load more), genre filter, title search, `PageView.builder` carousel of different books (counter + dots), Hero, Book Details, share sheet, price shown only when provided; Open Library has no prices | `lib/models/api_book.dart`, `lib/services/bookstore_api_service.dart`, `lib/screens/api_books_screen.dart` (Explore), `all_api_books_screen.dart`, `api_book_details_screen.dart`, `lib/widgets/api_book_carousel.dart`, `api_book_card.dart`, `api_state_views.dart` |
| LW11 | prefs loaded before `runApp`, dark mode persists, `user_display_name`, "Guest User", `NoteItem` JSON, add / toggle / delete notes | `lib/main.dart`, `lib/screens/notes_screen.dart`, `lib/models/note_item.dart` |
| LW12 | `AuthCubit`, `AuthInitial/Loading/Success/Error`, `BlocConsumer` (listener = SnackBar/navigation, builder = button/spinner) | `lib/cubits/auth_cubit.dart`, `lib/screens/login_screen.dart` |
| LW12 | `CartBloc`: `AddProductEvent`, `RemoveProductEvent`, `ClearCartEvent`, `CartState(items, total, count)` | `lib/blocs/cart_bloc.dart`, `lib/screens/cart_screen.dart` |
| LW13 | `image_picker` camera + gallery (`imageQuality: 80`, `maxWidth: 1080`), `Image.file`, cancel/denied handled | `lib/services/image_service.dart`, `lib/screens/moments_screen.dart` |
| LW13 | `geolocator`: service check, denied / permanently denied, lat/lon/accuracy, open settings | `lib/services/location_service.dart` |
| LW13 | Android permissions (INTERNET, FINE/COARSE location), iOS usage descriptions | `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` |

## One cart, two state-management styles (LW9 + LW12)

There is **one** cart: `CartProvider`. `CartBloc` does not keep its own list. It forwards each event to the provider and copies the provider's data into `CartState`. It also listens to the provider, so adding a book in the Library (Provider) updates the Cart screen (BLoC), and removing a book in the Cart screen (BLoC) updates the badge (Provider).

## Decisions and honest limits

* **Covers:** `externalImageUrl` is empty for the 40 books, so a clean generated cover (title + author) is used. No cover URL was invented or guessed. To add a real cover, verify the URL and put it in `lib/data/sample_books.dart`.
* **Descriptions:** short neutral summaries. No ratings, reviews or page counts for the 40 books (the UI hides them). Price is a shared demo price.
* **Explore API:** real Open Library search and work details. Covers and metadata are shown when supplied; missing prices are not fabricated. Unpriced results cannot be purchased or added to the priced demo cart. SerpApi and Fake Store API are not used.
* **Removed:** `RegistrationScreen` and `UserProfile` (Lab 6 form) were replaced by the LW12 login. The old tests are kept as text in `docs/old_tests/`, the old docs in `docs/old_season_library/`.
* **Final update:** cart snapshots, favorites and reading statuses use versioned SharedPreferences JSON. See the README and final verification report.

## Final exam additions

| Requirement | Source |
|---|---|
| Cart, saved books, statuses persistence | `local_storage.dart`, `cart_provider.dart`, `shelf_provider.dart`, `Book.toJson/fromJson` |
| Theme read before runApp | `main.dart` |
| Deep link | `book_link_screen.dart`, `main.dart`, Android manifest, iOS Info.plist |
| Debounced real-time search | `all_api_books_screen.dart` |
| Icon and splash | `pubspec.yaml`, `assets/branding/`, Android resources, iOS asset catalog/storyboard |
| Added regression tests | `test/final_*_test.dart` |

Source implementation is not a substitute for running Flutter tests and device verification.
