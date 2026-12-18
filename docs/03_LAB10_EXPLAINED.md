# Lab 10 explained (for the defense)

**API:** `https://databasesample.com/mock/online-bookstore-orders-and-reviews-dataset`
(no key, GET only). 150 books, 50 authors, 12 publishers. The API has no cover images,
and its titles are made up, so the app says "demo data".

## Files
| File | What it does |
|---|---|
| `models/api_book.dart` | `ApiBook` (+ `ApiAuthor`, `ApiPublisher`): reads the JSON safely, builds the texts, converts to a cart `Book` |
| `services/bookstore_api_service.dart` | ALL network code: GET, 10 s timeout, status codes, errors, pagination |
| `screens/api_books_screen.dart` | Explore tab: loading / error / empty / success, carousel, list |
| `screens/all_api_books_screen.dart` | search, genre chips, Load more |
| `screens/api_book_details_screen.dart` | all facts about one book, share, Add to Cart |
| `widgets/api_book_carousel.dart` | `PageView.builder` of different books |
| `widgets/api_book_card.dart` | list card, generated cover, cart button |
| `widgets/api_state_views.dart` | loading view and error/empty view |

## How a request works
1. The screen calls `service.fetchBooks(page: 1, title: ..., genre: ...)`.
2. The service builds `GET /books?_page=1&_limit=20&_expand=author&_expand=publisher[&genre=..][&title_like=..]`.
3. `.timeout(10 s)`. A slow server gives `ApiLoadError.timeout`, no internet gives `connection`, HTTP 429 gives `rateLimited`, any other non-200 gives `server`, broken JSON gives `badData`.
4. `jsonDecode` -> `ApiBook.fromJson` for every item (missing fields get safe defaults).
5. The screen shows one of four states: loading, error (Retry), empty, success.

## Pagination
`_page` and `_limit` are query parameters. The header `X-Total-Count` gives the total number of books. "Load more" asks for page + 1 and adds the books below the old ones. If the header is missing, a full page means "maybe more".

## The carousel
`PageView.builder(itemCount: books.length)`: page number = book number. `onPageChanged` stores the index in `setState`, so the counter ("2 / 5") and the dots update. `viewportFraction: 0.9` lets the next card peek in. It needs no pictures.

## One cart
`ApiBook.toCartBook()` creates a `Book` with id `api_book_<id>` (local ids are like `a01`, so they never collide) and `price = list_price`. Then the normal `CartProvider.toggle(book)` is used.

## Things I could not verify (no internet/Flutter where this was written)
The server's handling of `_expand` (two values), `title_like` and the `X-Total-Count` header in a browser. The code works if they are ignored: names show as "Author #18", the title and genre are also filtered inside the app, and "Load more" falls back to "page was full".
