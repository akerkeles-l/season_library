# Lab 10 — Open Library API (inside Season Library)

Entry point: **Discover -> Open Library** tile.

* `lib/models/book.dart` - the SAME Book model; `Book.fromJson()` reads Open Library results
* `lib/services/open_library_service.dart` - http.get, 20 s timeout, status codes, safe JSON parsing, typed errors
* `lib/screens/api_books_screen.dart` - loading / success / empty / error, Retry Connection, RefreshIndicator
* `lib/screens/api_book_details_screen.dart` - Hero, share bottom sheet, Add to Cart, loads /works/{id}.json
* `lib/widgets/api_book_carousel.dart` - PageView.builder with counter and dots (real covers only)
* APIs: `search.json?q=fiction&limit=20`, `works/{id}.json`, `covers.openlibrary.org/b/id/{coverId}-L.jpg`
* Open Library has no prices: the cart uses a DEMO price (`Book.demoPrice`).
