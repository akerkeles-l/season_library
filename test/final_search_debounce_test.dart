import 'dart:async';

import 'package:autumn_pages/providers/cart_provider.dart';
import 'package:autumn_pages/screens/all_api_books_screen.dart';
import 'package:autumn_pages/services/bookstore_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// Test-only transport spy: no fabricated book data and no production fallback.
class SearchSpy extends BookstoreApiService {
  final titles = <String>[];
  final requests = <Completer<BooksPage>>[];

  @override
  Future<BooksPage> fetchBooks({int page = 1, int limit = BookstoreApiService.pageSize,
      String? title, String? genre}) {
    titles.add(title ?? '');
    final pending = Completer<BooksPage>();
    requests.add(pending);
    return pending.future;
  }

  void complete(int index) => requests[index].complete(
      const BooksPage(books: [], hasMore: false, totalCount: 0));
}

void main() {
  testWidgets('typing cancels pending timers and ignores an older response', (tester) async {
    final spy = SearchSpy();
    addTearDown(spy.close);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: MaterialApp(home: AllApiBooksScreen(service: spy)),
    ));
    expect(spy.titles, ['']);
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), 'autumn');
    await tester.pump(const Duration(milliseconds: 399));
    expect(spy.titles, ['']);
    spy.complete(0);
    await tester.pump();
    expect(find.text('Loading books...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(spy.titles, ['', 'autumn']);
    spy.complete(1);
    await tester.pumpAndSettle();
    expect(find.textContaining('No books found'), findsOneWidget);
  });
}
