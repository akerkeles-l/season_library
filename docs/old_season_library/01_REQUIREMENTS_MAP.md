# 1. Requirements map and conflicts

> I only had your description of the coursework, not the official Capstone Milestone 1, Lab 5 or Lab 6 handouts.
> Check this table against the real rubric and tell your instructor/TA about anything I mapped differently.

## Lab 5: Adaptive Item Detail Screen -> `lib/screens/book_details_screen.dart`

| Requirement | Where it is implemented |
|---|---|
| Adaptive layout | `LayoutBuilder`: width >= 720 gives 2 columns (cover left, scrolling details right); narrower gives 1 scrolling column |
| `Stack` overlay on the cover | `_buildCoverWithOverlay()`: "Featured/Popular" ribbon and rating strip over the cover. `_buildHero()`: back and favorite buttons and the availability pill over the backdrop |
| Rating | `RatingStars` widget + rating and count text |
| Price / availability | Fact tiles, availability pill, price in the bottom bar |
| `Wrap` tags | "Moods & tags" `Wrap` of `Chip`s (also the reading-status `Wrap`) |
| Synopsis, reviews | `book.synopsis`, `_reviewCard()` list |
| Sticky bottom action bar | `Scaffold.bottomNavigationBar` -> `Material` + `SafeArea` + `Row` |
| **Add to Cart in `Expanded`** | `Expanded(child: ElevatedButton.icon(... 'Add to Cart' ...))` in that `Row` |

## Lab 6: Registration & Form Validation -> `registration_screen.dart` + `utils/validators.dart`

| Requirement | Where |
|---|---|
| Full Name, Email, Password, Confirm Password | four `TextFormField`s |
| Terms checkbox | `FormField<bool>` with `CheckboxListTile` (so `validate()` checks it) |
| ~~Student / Teacher / Developer role~~ | **Removed at the author's request** (it is part of the original Lab 6 text; confirm with your instructor) |
| `GlobalKey<FormState>` | `_formKey` on the `Form` |
| Validators | `Validators.fullName` (required), `email` (required, must contain `@` and `.`), `password` (required, at least 6 characters), `confirmPassword` (must match); terms validator inline |
| Obscured password | `obscureText` with a show/hide toggle on both password fields |
| Console output on valid submit | `debugPrint(...)` block in `_submit()` (password length only, never the password) |
| Success SnackBar / AlertDialog | Both: `AlertDialog` after submit, then a `SnackBar` |

## Capstone Milestone 1 -> as described in your brief

| Requirement | Where |
|---|---|
| Home / Discover: search, mood collections, genre filters, featured, popular | `discover_screen.dart` |
| Book Details | `book_details_screen.dart` |
| Registration | `registration_screen.dart` |
| My Shelf: saved books and reading status | `shelf_screen.dart` |
| Profile with user details | `profile_screen.dart` |
| StatefulWidget/setState interactions | Search, mood, genre, favorites, status, cart, tab switching, form toggles |
| Reusable widgets, architecture | `widgets/`, `models/`, `data/`, `theme/`, `utils/` |
| Fallback for unavailable images | `BookCover` (`errorBuilder` + generated cover) |
| Future REST / database / BLoC | `BookRepository` + `Book.fromJson`; state centralised in `AppShell` (see doc 2) |

## Conflicts and how I resolved them

1. **"Add to Cart" vs a book-discovery app.** Lab 5 literally requires an Add to Cart button, but Season Library is about discovery, not shopping.
   *Resolution:* I kept the literal label "Add to Cart", inside `Expanded`, in the sticky bar. I made it a small, honest **demo cart** (shown under My Shelf, "Cart" filter, with a total) and labelled it "no real checkout or payment". It was not renamed or omitted. If your instructor accepts a renamed button, change one string in `_buildBottomBar`.
2. **Role selection removed.** The Student/Teacher/Developer selector was taken out of Registration on request; the Profile no longer shows a role.
3. **`setState` only vs future BLoC.** You asked for `setState` now and BLoC later without building it. State is kept in one place (`AppShell`) behind callbacks, which makes a later swap to BLoC straightforward. No BLoC code or package is included.
4. **Honest data.** Real book titles with invented ratings and reviews would be misleading, so all books are fictional and the app says so on Details and Profile.
5. **Repository is synchronous.** A real API would be `Future`-based. I kept it synchronous for beginner readability and documented the change in `book_repository.dart`.
6. **Persistence.** Nothing is saved between app restarts (by design, no database yet). Registration is local only: no real account, no password storage.

## Seasonal expansion and Lab 7 (added later)

| Requirement | Where |
|---|---|
| Four manual collections, Autumn default, no calendar switching | `models/season.dart`, `_AutumnPagesAppState._season` in `main.dart` |
| Distinct palette per season, Autumn unchanged | `theme/season_palette.dart` (`autumn` = original `AppColors`), `AppTheme.forSeason` |
| Season selector with clear selected state | `widgets/season_selector.dart`, used in `discover_screen.dart` |
| Short seasonal introduction | `widgets/season_intro_card.dart`, text in `season.dart` |
| Curated books and moods per season | `data/sample_books.dart` (`season:` field), `data/sample_moods.dart` |
| 3 persistent bottom tabs: Discover, My Shelf (favorites + reading status), Profile | `screens/app_shell.dart` (`NavigationBar` + `IndexedStack`) |
| Profile: details, registration access, reading preferences, simple settings | `screens/profile_screen.dart` |
| Book tap -> `Navigator.push` + `MaterialPageRoute`, complete `Book` object passed | `_openBook` in `app_shell.dart`, `BookDetailsScreen(book: ...)` |
| AppBar back arrow AND in-body Back button (`Navigator.pop`) | `appBar: AppBar(...)` and `_buildBackButton()` in `book_details_screen.dart` |
| State survives tab switches and returning from details | `IndexedStack`; state lives in `AppShell` / `_AutumnPagesAppState` |

Notes and compromises:
* Autumn keeps its full original catalogue (12 books). Winter, Spring and Summer have 4 curated books each, so the new seasons show 3-4 cards as requested.
* All books remain **invented sample data**, including the new ones (no real titles with made-up ratings).
* The selected season lives above `MaterialApp` because it changes the theme, including pushed screens. Other app state stays in `AppShell`.
* Validators now follow the Lab 6 text exactly (password at least 6, email contains `@` and `.`). Earlier stricter rules (8 characters, letter and digit) were relaxed to match.
* "Favourite genres" are stored but not yet used for recommendations; the Profile screen says so.

## Lab 8: Seasonal catalogs, refresh, swipe-to-delete (latest specification)

| Requirement | Where |
|---|---|
| Keep Featured Picks unchanged | `discover_screen.dart` (the section and its subtitle were not touched) |
| Replace "Popular This Season" with **Seasonal Collections**, subtitle "Find your next read for every season." | `discover_screen.dart` `_buildSeasonCollections()` |
| Four season cards (Autumn, Winter, Spring, Summer), each in its own palette | `widgets/season_collection_card.dart` (uses `SeasonPalette.forSeason`) |
| Tap a card -> that season's catalog | `onOpenCatalog` -> `AppShell._openCatalog` (`Navigator.push` + `MaterialPageRoute`) |
| ONE reusable `CatalogScreen` that receives the season | `screens/catalog_screen.dart`, `CatalogScreen(season: ...)` |
| Only that season's books; seasons never mixed | `_seasonBooks` (`book.season == widget.season`) |
| Back button, title, short description, book count | AppBar back arrow (automatic), AppBar title, `_buildHeader()` |
| List view: cover, title, author, category, rating, price | `ListView.separated` in `_buildList()`, existing `BookListTile` |
| Grid view: `GridView.builder`, 2 columns, large covers, title, author, rating, price | `_buildGrid()` + `widgets/catalog_grid_card.dart` (`childAspectRatio: 0.72`, cover in `Expanded`) |
| List/Grid toggle keeps season and books | `_isGrid` + `setState` (the season is a constructor argument, it cannot change) |
| Pull-to-refresh with `RefreshIndicator`, loading indicator, "Catalog updated" | `_refresh()` (1.2 s `Future.delayed`), `SnackBar` |
| Refresh icon button for web/Chrome, same operation | AppBar `IconButton` -> `_refreshKey.currentState?.show()` runs the same `RefreshIndicator`/`_refresh` |
| No random or new books on refresh | `_refresh()` only waits and updates the "Updated hh:mm" label |
| My Shelf swipe right-to-left, trash icon and "Delete" text | `shelf_screen.dart` `_dismissible()` + `widgets/swipe_delete_background.dart` |
| `Dismissible` with unique `ValueKey` | `key: ValueKey(book.id)` |
| SnackBar "Book removed from My Shelf" with UNDO restoring the original position | `_swipeRemove()`, `_undoRemove()` (lists are filtered from the master list, so the book returns to the same place) |
| Existing three-dot menu kept | `_statusMenu()` unchanged |
| Shelf removal never deletes from the catalog | shelf callbacks only touch `favoriteIds` / `statuses` |
| Empty state "Your shelf is waiting!" + **Browse Books** -> Discover | `shelf_screen.dart` (Saved list empty), `AppShell._browseBooks` |

What "removed from My Shelf" means here: a swipe removes the book from the list you are looking at. In **Saved** it un-saves the book (same as "Remove from Saved" in the "..." menu). In **Want to Read / Reading / Finished** it clears the reading status. The demo **Cart** list keeps its own delete icon and has no swipe.

### Differences from the earlier LW8 rubric (please check with your instructor)
The first version of this lab in this project followed the university rubric: refresh **added a new item at index 0**, the catalog items themselves were swiped away with UNDO, and an empty catalog offered **Reset Catalog**. The latest specification replaces these: refresh adds **no** books, swipe-to-delete is on **My Shelf**, and the empty state is the shelf's **Browse Books**. The project now follows the latest specification. The earlier version is preserved in `library_backup_before_lw8_v2.zip`.

Integration notes: existing `Book`, `BookListTile`, `BookCover`, `EmptyState`, `ResponsiveCenter`, the season palettes and `AppTheme.forSeason` are reused. The catalog (and the details page opened from it) are wrapped in the season's `Theme`, so each catalog uses its own colours without changing the season selected on Discover. The "Full catalog" icon from the earlier LW8 version was removed from the Discover header; the Seasonal Collections cards are the entry point now.
