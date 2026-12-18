import 'package:autumn_pages/data/sample_books.dart';
import 'package:autumn_pages/main.dart';
import 'package:autumn_pages/models/reading_status.dart';
import 'package:autumn_pages/providers/cart_provider.dart';
import 'package:autumn_pages/providers/shelf_provider.dart';
import 'package:autumn_pages/screens/book_link_screen.dart';
import 'package:autumn_pages/services/local_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cart survives reload, removal and clear', () async {
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);
    final cart = CartProvider(storage: storage);
    cart.add(sampleBooks[0]);
    cart.add(sampleBooks[1]);
    await prefs.reload();
    final restored = CartProvider(storage: storage);
    expect(restored.items.map((book) => book.id), [sampleBooks[0].id, sampleBooks[1].id]);
    expect(restored.totalPrice, cart.totalPrice);
    restored.remove(sampleBooks[0].id);
    await prefs.reload();
    expect(CartProvider(storage: storage).itemCount, 1);
    restored.clear();
    await prefs.reload();
    expect(CartProvider(storage: storage).items, isEmpty);
  });

  test('favorites and every reading status survive reload and deletion', () async {
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorage(prefs);
    final shelf = ShelfProvider(storage);
    shelf.toggleFavorite(sampleBooks.first);
    for (var i = 0; i < ReadingStatus.values.length; i++) {
      shelf.setStatus(sampleBooks[i], ReadingStatus.values[i]);
    }
    await prefs.reload();
    final restored = ShelfProvider(storage);
    expect(restored.favorites, {sampleBooks.first.id});
    expect(restored.statuses.values.toSet(), ReadingStatus.values.toSet());
    expect(restored.books.length, 3);
    restored.toggleFavorite(sampleBooks.first);
    restored.setStatus(sampleBooks.first, null);
    await prefs.reload();
    final afterRemoval = ShelfProvider(storage);
    expect(afterRemoval.favorites, isEmpty);
    expect(afterRemoval.statuses.containsKey(sampleBooks.first.id), isFalse);
  });

  test('corrupt stored values do not crash providers', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LocalStorage.cartKey, 'not json');
    await prefs.setString(LocalStorage.shelfKey, '{"books":[{"id":"broken"}]}');
    final storage = LocalStorage(prefs);
    expect(CartProvider(storage: storage).items, isEmpty);
    expect(ShelfProvider(storage).books, isEmpty);
  });

  test('link accepts library work IDs and rejects malformed routes', () {
    expect(bookIdFromLink('narxoz://library/book/a01'), 'a01');
    expect(bookIdFromLink('/book/OL123W'), 'OL123W');
    expect(bookIdFromLink('narxoz://other/book/a01'), isNull);
    expect(bookIdFromLink('narxoz://library/book/'), isNull);
    expect(bookIdFromLink('narxoz://library/book/a01/extra'), isNull);
    expect(bookIdFromLink('narxoz://library/book/%2F'), isNull);
  });

  testWidgets('saved dark theme is present on the first Flutter frame', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(darkModeKey, true);
    await tester.pumpWidget(AutumnPagesApp(prefs: prefs));
    final material = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(material.theme?.brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('named local link opens details and invalid link safely shows a message', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(AutumnPagesApp(prefs: prefs));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    navigator.pushNamed('narxoz://library/book/${sampleBooks.first.id}');
    await tester.pumpAndSettle();
    expect(find.text('Book details'), findsOneWidget);
    expect(find.text(sampleBooks.first.title), findsWidgets);
    navigator.pop();
    await tester.pumpAndSettle();
    navigator.pushNamed('narxoz://library/book/not_found');
    await tester.pumpAndSettle();
    expect(find.textContaining('invalid or the book was not found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
