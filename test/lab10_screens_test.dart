import 'dart:convert';

import 'package:autumn_pages/models/season.dart';
import 'package:autumn_pages/providers/cart_provider.dart';
import 'package:autumn_pages/screens/all_api_books_screen.dart';
import 'package:autumn_pages/screens/api_books_screen.dart';
import 'package:autumn_pages/services/bookstore_api_service.dart';
import 'package:autumn_pages/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

// ---------------------------------------------------------------------------
// Lab 10 widget tests. A fake HTTP client (MockClient) plays the server, so
// no internet is needed.
// ---------------------------------------------------------------------------

String _booksJson(int count, {int start = 1}) {
  return jsonEncode([
    for (var i = start; i < start + count; i++)
      {
        'id': i,
        'title': 'Test Book $i',
        'isbn': '978-0-000-0000$i',
        'author_id': 1,
        'publisher_id': 1,
        'genre': 'history',
        'format': 'paperback',
        'pages': 100 + i,
        'list_price': 10.5 + i,
        'published_on': '2020-01-31',
      },
  ]);
}

http.Response _ok(String body, {String? total}) {
  return http.Response(
    body,
    200,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      if (total != null) 'x-total-count': total,
    },
  );
}

/// Answers /authors/.. and /publishers/.. (the details screen asks for them).
http.Response? _extra(http.Request request) {
  final path = request.url.path;
  if (path.contains('/authors/')) {
    return _ok(jsonEncode({'id': 1, 'first_name': 'Mira', 'last_name': 'Stone'}));
  }
  if (path.contains('/publishers/')) {
    return _ok(jsonEncode({'id': 1, 'name': 'Cinder Hill Press'}));
  }
  return null;
}

Widget _app(Widget screen, CartProvider cart) {
  return ChangeNotifierProvider<CartProvider>.value(
    value: cart,
    child: MaterialApp(
      theme: AppTheme.forSeason(Season.autumn),
      home: screen,
    ),
  );
}

void main() {
  group('Explore screen', () {
    testWidgets('shows a loading indicator, then the carousel', (tester) async {
      final service = BookstoreApiService(
        client: MockClient((request) async => _ok(_booksJson(8))),
      );

      await tester.pumpWidget(_app(ApiBooksScreen(service: service), CartProvider()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading books...'), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('api_carousel')), findsOneWidget);
      expect(find.text('1 / 5'), findsOneWidget); // 5 books in the carousel
      expect(find.text('More books'), findsOneWidget); // the other 3 are listed
    });

    testWidgets('swiping the carousel shows a DIFFERENT book', (tester) async {
      final service = BookstoreApiService(
        client: MockClient((request) async => _ok(_booksJson(8))),
      );
      await tester.pumpWidget(_app(ApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();

      expect(find.text('1 / 5'), findsOneWidget);
      expect(find.text('Test Book 1'), findsWidgets);

      await tester.drag(find.byKey(const Key('api_carousel')), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(find.text('2 / 5'), findsOneWidget);
      expect(find.text('Test Book 2'), findsWidgets);
    });

    testWidgets('error state has a Retry button that loads again', (tester) async {
      var calls = 0;
      final service = BookstoreApiService(
        client: MockClient((request) async {
          calls++;
          if (calls == 1) return http.Response('boom', 500);
          return _ok(_booksJson(6));
        }),
      );
      await tester.pumpWidget(_app(ApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();

      expect(find.textContaining('HTTP 500'), findsWidgets);
      expect(find.text('Retry Connection'), findsOneWidget);

      await tester.tap(find.text('Retry Connection'));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.byKey(const Key('api_carousel')), findsOneWidget);
    });

    testWidgets('empty answer shows the empty state', (tester) async {
      final service = BookstoreApiService(
        client: MockClient((request) async => _ok('[]')),
      );
      await tester.pumpWidget(_app(ApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();

      expect(find.text('The server returned no books.'), findsOneWidget);
      expect(find.text('Retry Connection'), findsOneWidget);
    });

    testWidgets('tapping a book opens Book Details with all the facts', (tester) async {
      final service = BookstoreApiService(
        client: MockClient((request) async => _extra(request) ?? _ok(_booksJson(6))),
      );
      await tester.pumpWidget(_app(ApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Test Book 1').first);
      await tester.pumpAndSettle();

      expect(find.text('Book details'), findsOneWidget);
      expect(find.text('978-0-000-00001'), findsOneWidget); // ISBN
      expect(find.text('31 Jan 2020'), findsOneWidget); // publication date
      expect(find.text('Paperback'), findsOneWidget); // format
      expect(find.text('101'), findsOneWidget); // pages
      expect(find.text('Cinder Hill Press'), findsOneWidget); // publisher, loaded
      expect(find.text('Mira Stone'), findsWidgets); // author, loaded
    });

    testWidgets('Add to Cart in Details puts the API book in the shared cart',
        (tester) async {
      final cart = CartProvider();
      final service = BookstoreApiService(
        client: MockClient((request) async => _extra(request) ?? _ok(_booksJson(6))),
      );
      await tester.pumpWidget(_app(ApiBooksScreen(service: service), cart));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Test Book 1').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('details_cart_button')));
      await tester.pumpAndSettle();

      expect(cart.itemCount, 1);
      expect(cart.contains('api_book_1'), isTrue);
      expect(cart.totalPrice, 11.5); // the real list_price: 10.5 + 1
      expect(find.text('Remove from Cart'), findsOneWidget);
    });
  });

  group('All API Books screen', () {
    testWidgets('search sends title_like and shows the result', (tester) async {
      final requests = <Uri>[];
      final service = BookstoreApiService(
        client: MockClient((request) async {
          requests.add(request.url);
          return _ok(_booksJson(3));
        }),
      );
      await tester.pumpWidget(_app(AllApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();
      expect(find.text('Test Book 3'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'Book 2');
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();

      expect(requests.last.queryParameters['title_like'], 'Book 2');
      expect(find.text('Test Book 2'), findsWidgets);
      expect(find.text('Test Book 1'), findsNothing);
    });

    testWidgets('a genre chip sends the genre parameter', (tester) async {
      final requests = <Uri>[];
      final service = BookstoreApiService(
        client: MockClient((request) async {
          requests.add(request.url);
          return _ok(_booksJson(3));
        }),
      );
      await tester.pumpWidget(_app(AllApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'History'));
      await tester.pumpAndSettle();

      expect(requests.last.queryParameters['genre'], 'history');
    });

    testWidgets('Load more adds the next page', (tester) async {
      final requests = <Uri>[];
      final service = BookstoreApiService(
        client: MockClient((request) async {
          requests.add(request.url);
          final page = int.parse(request.url.queryParameters['_page']!);
          return _ok(_booksJson(20, start: (page - 1) * 20 + 1), total: '40');
        }),
      );
      await tester.pumpWidget(_app(AllApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();
      expect(find.text('20 of 40 books loaded'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('load_more_button')),
        300,
        scrollable: find.descendant(
          of: find.byKey(const Key('all_books_list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.byKey(const Key('load_more_button')));
      await tester.pumpAndSettle();

      expect(requests.last.queryParameters['_page'], '2');
      expect(find.text('40 of 40 books loaded'), findsOneWidget);
      expect(find.byKey(const Key('load_more_button')), findsNothing); // no more pages
    });

    testWidgets('nothing found shows the empty state with Clear filters',
        (tester) async {
      final service = BookstoreApiService(
        client: MockClient((request) async => _ok('[]')),
      );
      await tester.pumpWidget(_app(AllApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();

      expect(find.text('No books found. Try another title or genre.'), findsOneWidget);
      expect(find.text('Clear filters'), findsOneWidget);
    });

    testWidgets('error state with Retry', (tester) async {
      var fail = true;
      final service = BookstoreApiService(
        client: MockClient((request) async {
          if (fail) return http.Response('x', 503);
          return _ok(_booksJson(2));
        }),
      );
      await tester.pumpWidget(_app(AllApiBooksScreen(service: service), CartProvider()));
      await tester.pumpAndSettle();
      expect(find.textContaining('HTTP 503'), findsWidgets);

      fail = false;
      await tester.tap(find.text('Retry Connection'));
      await tester.pumpAndSettle();

      expect(find.text('Test Book 2'), findsWidgets);
    });
  });
}
