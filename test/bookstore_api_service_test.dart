import 'dart:convert';

import 'package:autumn_pages/services/bookstore_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String booksJson(int count, {int start = 1, String genre = 'history'}) {
  return jsonEncode([
    for (var i = start; i < start + count; i++)
      {
        'id': i,
        'title': 'Test Book $i',
        'isbn': '978-0-000-0000$i',
        'author_id': 1,
        'publisher_id': 1,
        'genre': genre,
        'format': 'paperback',
        'pages': 100 + i,
        'list_price': 10.0 + i,
        'published_on': '2020-01-01',
      },
  ]);
}

http.Response okResponse(String body, {String? total}) {
  return http.Response(
    body,
    200,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      if (total != null) 'x-total-count': total,
    },
  );
}

void main() {
  group('BookstoreApiService (Lab 10)', () {
    test('the timeout is 10 seconds', () {
      expect(BookstoreApiService.defaultTimeout, const Duration(seconds: 10));
    });

    test('sends the documented GET request', () async {
      late Uri sent;
      final service = BookstoreApiService(
        client: MockClient((request) async {
          sent = request.url;
          expect(request.method, 'GET');
          return okResponse(booksJson(20), total: '150');
        }),
      );

      final page = await service.fetchBooks();

      expect(sent.host, 'databasesample.com');
      expect(sent.path, '/mock/online-bookstore-orders-and-reviews-dataset/books');
      expect(sent.queryParameters['_page'], '1');
      expect(sent.queryParameters['_limit'], '20');
      expect(sent.queryParametersAll['_expand'], ['author', 'publisher']);
      expect(sent.queryParameters.containsKey('genre'), isFalse);
      expect(sent.queryParameters.containsKey('title_like'), isFalse);
      expect(page.books.length, 20);
      expect(page.totalCount, 150);
      expect(page.hasMore, isTrue);
    });

    test('hasMore is false on the last page', () async {
      final service = BookstoreApiService(
        client: MockClient(
          (request) async => okResponse(booksJson(20), total: '150'),
        ),
      );

      final page = await service.fetchBooks(page: 8);

      expect(page.hasMore, isFalse); // 8 * 20 = 160 >= 150
    });

    test('hasMore works without X-Total-Count (full page = maybe more)', () async {
      final full = BookstoreApiService(
        client: MockClient((request) async => okResponse(booksJson(20))),
      );
      final partial = BookstoreApiService(
        client: MockClient((request) async => okResponse(booksJson(7))),
      );

      expect((await full.fetchBooks()).hasMore, isTrue);
      expect((await partial.fetchBooks()).hasMore, isFalse);
    });

    test('sends genre and title_like and filters locally too', () async {
      late Uri sent;
      final service = BookstoreApiService(
        client: MockClient((request) async {
          sent = request.url;
          // The "server" ignores the filters and returns 3 books.
          return okResponse(booksJson(3));
        }),
      );

      final page = await service.fetchBooks(title: ' book 2 ', genre: 'history');

      expect(sent.queryParameters['genre'], 'history');
      expect(sent.queryParameters['title_like'], 'book 2');
      expect(page.books.map((b) => b.title), ['Test Book 2']);
    });

    test('HTTP 500 becomes a server error', () async {
      final service = BookstoreApiService(
        client: MockClient((request) async => http.Response('oops', 500)),
      );

      expect(
        service.fetchBooks(),
        throwsA(isA<ApiLoadException>()
            .having((e) => e.error, 'error', ApiLoadError.server)
            .having((e) => e.message, 'message', contains('500'))),
      );
    });

    test('HTTP 429 becomes rateLimited', () async {
      final service = BookstoreApiService(
        client: MockClient((request) async => http.Response('', 429)),
      );

      expect(
        service.fetchBooks(),
        throwsA(isA<ApiLoadException>()
            .having((e) => e.error, 'error', ApiLoadError.rateLimited)),
      );
    });

    test('invalid JSON or a wrong shape becomes badData', () async {
      final notJson = BookstoreApiService(
        client: MockClient((request) async => okResponse('<html>')),
      );
      final notList = BookstoreApiService(
        client: MockClient((request) async => okResponse('{"a": 1}')),
      );

      for (final service in [notJson, notList]) {
        expect(
          service.fetchBooks(),
          throwsA(isA<ApiLoadException>()
              .having((e) => e.error, 'error', ApiLoadError.badData)),
        );
      }
    });

    test('a network failure becomes a connection error', () async {
      final service = BookstoreApiService(
        client: MockClient((request) async => throw http.ClientException('no internet')),
      );

      expect(
        service.fetchBooks(),
        throwsA(isA<ApiLoadException>()
            .having((e) => e.error, 'error', ApiLoadError.connection)),
      );
    });

    test('a slow server becomes a timeout error', () async {
      final service = BookstoreApiService(
        timeout: const Duration(milliseconds: 20),
        client: MockClient((request) async {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          return okResponse('[]');
        }),
      );

      expect(
        service.fetchBooks(),
        throwsA(isA<ApiLoadException>()
            .having((e) => e.error, 'error', ApiLoadError.timeout)),
      );
    });

    test('fetchAuthor and fetchPublisher read one object', () async {
      final service = BookstoreApiService(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/authors/18')) {
            return okResponse(jsonEncode({
              'id': 18,
              'first_name': 'Mira',
              'last_name': 'Stone',
              'country': 'Canada',
            }));
          }
          return okResponse(jsonEncode({'id': 11, 'name': 'Cinder Hill Press'}));
        }),
      );

      expect((await service.fetchAuthor(18)).fullName, 'Mira Stone');
      expect((await service.fetchPublisher(11)).name, 'Cinder Hill Press');
    });
  });
}
