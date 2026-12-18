# Lab 9 — Multi-Screen Global Cart

## What was added

- `lib/providers/cart_provider.dart` — one shared cart using `ChangeNotifier`.
- `lib/widgets/cart_badge_button.dart` — AppBar cart icon with a live item count.
- `lib/screens/cart_screen.dart` — selected books, remove buttons, total price and Clear All.
- `test/cart_provider_test.dart` — tests for add, remove, clear and unavailable books.

## How it works

`AutumnPagesApp` places `ChangeNotifierProvider` above `MaterialApp`. The seasonal catalog uses `Consumer<CartProvider>` for Add to Cart buttons and the badge. `CartScreen` also listens to the same provider. When a book is removed from the cart screen, `notifyListeners()` rebuilds the catalog badge and product button after returning to the catalog.

The existing My Shelf cart filter also reads the Provider data, so the older screen stays in sync. The book detail screen continues to use its existing Add to Cart button, but its callback now updates the shared provider.

## How to demonstrate it

1. Run the app and open Discover.
2. Open any seasonal collection (Autumn has more than six books available).
3. Add two available books using the cart buttons. The AppBar badge should show `2`.
4. Tap the badge to open My Cart.
5. Remove one book. Check that the total and item count update immediately.
6. Go back to the catalog. The badge should show `1`, and the removed book should show Add to Cart again.
7. Add another book, open the cart and tap Clear All. Return to the catalog and check that the badge disappears.

## Commands

```bash
flutter pub get
flutter analyze
flutter test
```

The cart is a local demo only. It does not process real payments or save data after the app is closed.
