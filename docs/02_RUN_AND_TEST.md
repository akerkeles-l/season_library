# Run and test (manual checklist)

Run `flutter pub get`, `flutter analyze`, `flutter test` in the project folder, then `flutter run` on an Android emulator or phone.

| # | Check | Expected |
|---|---|---|
| 1 | Bottom navigation | 4 tabs: Home, Library, Explore, Moments |
| 2 | Home: tap a season card | Library opens with that season selected |
| 3 | Library: season chips, search "Tartt", genre drop-down | list is filtered, counter changes |
| 4 | Grid/List toggle | `GridView` (2 columns) / `ListView` |
| 5 | Pull down | after 1.5 s "New Arrival (New #41)" appears at the top |
| 6 | Swipe a book left | red "Delete"; SnackBar UNDO restores it in the same place |
| 7 | Delete all, then Reset | "Catalog is Empty" -> 40 books again |
| 8 | Add to Cart | badge increases at once; Cart screen shows the book and total |
| 9 | Cart: remove (UNDO), Clear All | badge and total update |
| 10a | Explore: wait for loading | carousel with 5 books, "1 / 5", list "More books" below |
| 10b | Explore: swipe the carousel left/right | a DIFFERENT book each time; counter and dots follow |
| 10c | Tap a book | Book details: author, publisher, genre, format, pages, price, date, ISBN |
| 10d | Add to Cart (card button or details) | badge +1; Cart shows the REAL list price |
| 10e | Turn internet off, open Explore / tap Retry | error message + Retry Connection; works again after reconnecting |
| 10f | Explore -> Browse all books: search "river", genre chip, Load more | filtered list, counter "40 of 150 books loaded" |
| 11 | Profile (person icon): Dark mode, restart app | dark mode is still on |
| 12 | Profile -> My name & notes: save a name, add a note, restart | name and note are still there; "Guest User" if empty |
| 13 | Profile -> Log in with wrong data | error SnackBar |
| 14 | Log in as student@narxoz.kz / 123456 | spinner, then Profile shows name + email |
| 15 | Moments: Camera / Gallery, caption, Save | entry appears in "Your diary" |
| 16 | Moments: deny location | message, entry can still be saved |
| 17 | Moments: location off | "Open location settings" button |
| 18 | Delete a moment, restart app | removed / others still there |

Not tested by the author: everything above was written without a Flutter SDK, so none of it has been run. Camera and GPS need an emulator or a real phone.
