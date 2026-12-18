import 'package:autumn_pages/data/sample_books.dart';
import 'package:autumn_pages/models/api_book.dart';
import 'package:flutter_test/flutter_test.dart';

/// JSON of one book exactly as written in the API documentation.
const Map<String, dynamic> _docBook = {
  'id': 1,
  'title': 'Kitchen Ember Winter',
  'isbn': '978-1-4718-9486-2',
  'author_id': 18,
  'publisher_id': 11,
  'genre': 'history',
  'format': 'ebook',
  'pages': 491,
  'list_price': 38.07,
  'published_on': '2012-03-17',
};

void main() {
  group('ApiBook.fromJson (Lab 10)', () {
    test('reads every documented field', () {
      final book = ApiBook.fromJson(_docBook);

      expect(book.id, 1);
      expect(book.title, 'Kitchen Ember Winter');
      expect(book.isbn, '978-1-4718-9486-2');
      expect(book.authorId, 18);
      expect(book.publisherId, 11);
      expect(book.genre, 'history');
      expect(book.format, 'ebook');
      expect(book.pages, 491);
      expect(book.listPrice, 38.07);
      expect(book.publishedOn, '2012-03-17');
    });

    test('text for the screens', () {
      final book = ApiBook.fromJson(_docBook);

      expect(book.genreLabel, 'History');
      expect(book.formatLabel, 'Ebook');
      expect(book.priceLabel, '\$38.07');
      expect(book.pagesLabel, '491 pages');
      expect(book.publishedLabel, '17 Mar 2012');
      expect(ApiBook.genreText('science_fiction'), 'Science Fiction');
    });

    test('without expand: only ids are known', () {
      final book = ApiBook.fromJson(_docBook);

      expect(book.author, isNull);
      expect(book.authorName, 'Author #18');
      expect(book.publisherName, 'Publisher #11');
    });

    test('with expand: author and publisher objects are parsed', () {
      final book = ApiBook.fromJson({
        ..._docBook,
        'author': {
          'id': 18,
          'first_name': 'Mira',
          'last_name': 'Stone',
          'country': 'Canada',
          'debut_year': 2001,
        },
        'publisher': {
          'id': 11,
          'name': 'Cinder Hill Press',
          'country': 'Ireland',
          'founded_year': 1967,
        },
      });

      expect(book.authorName, 'Mira Stone');
      expect(book.publisherName, 'Cinder Hill Press');
    });

    test('missing fields do not crash', () {
      final book = ApiBook.fromJson({'id': 7});

      expect(book.title, 'Untitled book');
      expect(book.authorName, 'Unknown author');
      expect(book.publisherName, isNull);
      expect(book.pages, 0);
      expect(book.pagesLabel, 'Pages unknown');
      expect(book.listPrice, 0);
      expect(book.publishedLabel, 'Unknown date');
    });

    test('numbers sent as text or null are handled', () {
      final book = ApiBook.fromJson({
        'id': '5',
        'title': 'Text numbers',
        'pages': '300',
        'list_price': '12.5',
        'author_id': null,
        'author': 'not an object',
      });

      expect(book.id, 5);
      expect(book.pages, 300);
      expect(book.listPrice, 12.5);
      expect(book.authorId, isNull);
      expect(book.author, isNull);
    });
  });

  group('ApiBook -> cart', () {
    test('the cart copy keeps the REAL list_price', () {
      final cartBook = ApiBook.fromJson(_docBook).toCartBook();

      expect(cartBook.price, 38.07);
      expect(cartBook.title, 'Kitchen Ember Winter');
      expect(cartBook.genre, 'History');
    });

    test('the cart id never collides with a local book id', () {
      final apiIds = List.generate(
        150,
        (i) => ApiBook.fromJson({'id': i + 1}).cartId,
      ).toSet();
      final localIds = sampleBooks.map((b) => b.id).toSet();

      expect(apiIds.length, 150);
      expect(apiIds.intersection(localIds), isEmpty);
      expect(ApiBook.fromJson(_docBook).cartId, 'api_book_1');
    });
  });
}
