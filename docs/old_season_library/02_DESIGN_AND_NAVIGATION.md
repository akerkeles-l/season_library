# 2. Design and navigation

## Look and feel
Warm "reading by a window in October" palette (all in `lib/theme/app_colors.dart`):

| Colour | Hex | Used for |
|---|---|---|
| Cream | `F7EFE0` | page background |
| Beige | `E9DAC0` | borders, chips |
| Caramel | `C98B3C` | stars, highlights, selected states |
| Terracotta | `A24E2C` | primary buttons, hearts |
| Coffee | `6F4E37` | secondary text |
| Espresso | `3B2A20` | main text |
| Olive | `6B7140` | "available" and success |

Serif titles (Georgia with fallbacks, no font package) give a printed-book feel. Generated book covers use a coloured gradient with a "spine" strip, so the app looks complete without any image files.

## Navigation
```
AppShell (bottom NavigationBar, IndexedStack)
 |- Discover  --tap book-->  BookDetailsScreen (pushed)
 |- My Shelf  --tap book-->  BookDetailsScreen (pushed)
 `- Profile   --Create account-->  RegistrationScreen (pushed)
```
* Tabs use `IndexedStack`, so search text and filters survive tab switches.
* Details and Registration use `Navigator.push` / `pop`.

## State flow ("lifting state up")
`AppShell` owns: `_favoriteIds`, `_statuses`, `_cartIds`, `_user`.
Screens receive read-only data plus callbacks (`onToggleFavorite`, `onSetStatus`, ...). When a callback runs, `AppShell` calls `setState`, so every tab updates. The details screen also keeps local copies so its own buttons update instantly.

## Responsive and overflow safety
* `ResponsiveCenter` caps content width on big screens; `AdaptiveList` shows 1 or 2 columns.
* Fixed-height horizontal lists use `Expanded` covers and ellipsis text; mood cards use `FittedBox(scaleDown)`; generated covers scale text using `LayoutBuilder`.
* Forms live inside `SingleChildScrollView` so the keyboard cannot cause overflow.
* I could not run the app, so these are design measures, not a tested guarantee. Please try a small phone, a tablet and large text sizes.

## Future-proofing (not implemented yet, on purpose)
* **REST API:** write `ApiBookRepository implements BookRepository`, use `Book.fromJson`, load in `initState` with a loading state.
* **Database:** write `DatabaseBookRepository` or a separate store for favorites/status/cart.
* **BLoC:** replace the callbacks in `AppShell` with a `ShelfBloc`/`AuthBloc`; the screens' widgets stay the same.

## Beginner code map
| File | What to look at |
|---|---|
| `main.dart` | `runApp`, `MaterialApp`, theme |
| `screens/app_shell.dart` | state + `setState` + navigation |
| `screens/discover_screen.dart` | `TextField`, filtering with `where`, horizontal `ListView` |
| `screens/book_details_screen.dart` | `LayoutBuilder`, `Stack`/`Positioned`, `Wrap`, `bottomNavigationBar`, `Expanded` |
| `screens/registration_screen.dart` | `Form`, `GlobalKey<FormState>`, validators, `FormField`, dialog |
| `widgets/book_cover.dart` | image fallback with `errorBuilder` |
| `models/` and `data/` | plain Dart classes and sample data |

## Navigation added by Lab 8
```
AppShell (bottom NavigationBar, IndexedStack)
 |- Discover  --Seasonal Collections card-->  CatalogScreen(season)  --tap book-->  BookDetailsScreen
 |- My Shelf  --Browse Books (empty Saved list)-->  switches to the Discover tab
 `- Profile
```
`CatalogScreen` is one reusable screen: the season is a constructor argument, and `AppShell._openCatalog` wraps it in that season's `Theme`. Swipe-to-delete lives on My Shelf (`Dismissible` + SnackBar UNDO).
