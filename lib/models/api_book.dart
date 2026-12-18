import 'dart:ui' show Color;

import 'book.dart';
import 'season.dart';

/// Author of an API book. The API only sends it inside a book when we ask for
/// `_expand=author`, so [ApiBook.author] can be null.
class ApiAuthor {
  const ApiAuthor({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.country = '',
  });

  final int id;
  final String firstName;
  final String lastName;
  final String country;

  String get fullName => '$firstName $lastName'.trim();

  factory ApiAuthor.fromJson(Map<String, dynamic> json) {
    return ApiAuthor(
      id: ApiBook.asInt(json['id']) ?? 0,
      firstName: ApiBook.asString(json['first_name']),
      lastName: ApiBook.asString(json['last_name']),
      country: ApiBook.asString(json['country']),
    );
  }
}

/// Publisher of an API book (only present with `_expand=publisher`).
class ApiPublisher {
  const ApiPublisher({
    required this.id,
    required this.name,
    this.country = '',
  });

  final int id;
  final String name;
  final String country;

  factory ApiPublisher.fromJson(Map<String, dynamic> json) {
    return ApiPublisher(
      id: ApiBook.asInt(json['id']) ?? 0,
      name: ApiBook.asString(json['name']),
      country: ApiBook.asString(json['country']),
    );
  }
}

/// A book from Open Library; legacy fields remain for model compatibility.
///
/// JSON of one book (from the API documentation):
/// {"id":1, "title":"Kitchen Ember Winter", "isbn":"978-1-4718-9486-2",
///  "author_id":18, "publisher_id":11, "genre":"history", "format":"ebook",
///  "pages":491, "list_price":38.07, "published_on":"2012-03-17"}
///
/// This class is NOT the local `Book`. API books never mix with the 40 curated
/// books. Only when the user taps "Add to Cart" is an API book converted to a
/// `Book` (see [toCartBook]) so the existing cart can hold it.
class ApiBook {
  const ApiBook({
    required this.id,
    required this.title,
    required this.isbn,
    required this.genre,
    required this.format,
    required this.pages,
    required this.listPrice,
    required this.publishedOn,
    this.authorId,
    this.publisherId,
    this.author,
    this.publisher,
    this.coverUrl,
    this.workKey,
  });

  final int id;
  final String title;
  final String isbn;
  final int? authorId;
  final int? publisherId;
  final String genre; // "science_fiction"
  final String format; // "paperback" | "hardback" | "ebook"
  final int pages;
  final double listPrice;
  final String publishedOn; // "2012-03-17"

  final ApiAuthor? author;
  final ApiPublisher? publisher;
  final String? coverUrl;
  final String? workKey;

  String? get deepLinkId => workKey?.split('/').last;

  /// The 8 genres written in the API documentation (used by the genre filter).
  static const List<String> genres = [
    'fiction',
    'crime',
    'science_fiction',
    'history',
    'science',
    'cooking',
    'children',
    'biography',
  ];

  // ---------- safe parsing helpers ----------
  // The JSON might contain a number as text or a missing field, so we never
  // cast blindly with `as int`.

  static int? asInt(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? asDouble(Object? value) {
    if (value is num && value.isFinite) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed != null && parsed.isFinite ? parsed : null;
    }
    return null;
  }

  static String asString(Object? value) => value is String ? value : '';

  factory ApiBook.fromJson(Map<String, dynamic> json) {
    final authorJson = json['author'];
    final publisherJson = json['publisher'];
    return ApiBook(
      id: asInt(json['id']) ?? 0,
      title: asString(json['title']).trim().isEmpty
          ? 'Untitled book'
          : asString(json['title']).trim(),
      isbn: asString(json['isbn']),
      authorId: asInt(json['author_id']),
      publisherId: asInt(json['publisher_id']),
      genre: asString(json['genre']),
      format: asString(json['format']),
      pages: asInt(json['pages']) ?? 0,
      listPrice: asDouble(json['list_price']) ?? 0,
      publishedOn: asString(json['published_on']),
      author: authorJson is Map<String, dynamic>
          ? ApiAuthor.fromJson(authorJson)
          : null,
      publisher: publisherJson is Map<String, dynamic>
          ? ApiPublisher.fromJson(publisherJson)
          : null,
    );
  }

  /// Maps an Open Library Search API document into the app's Explore model.
  factory ApiBook.fromOpenLibraryJson(Map<String, dynamic> json) {
    final authors = json['author_name'];
    final subjects = json['subject'];
    final isbns = json['isbn'];
    final title = asString(json['title']).trim();
    final authorName = authors is List
        ? authors.whereType<String>().where((name) => name.trim().isNotEmpty).join(', ')
        : '';
    final subjectList = subjects is List ? subjects.whereType<String>().toList() : <String>[];
    final genre = _genreFromSubjects(subjectList);
    final coverId = asInt(json['cover_i']);
    final key = asString(json['key']);
    final year = asInt(json['first_publish_year']);
    final workId = key.split('/').last;
    final workKey = RegExp(r'^OL[0-9]+W$').hasMatch(workId) ? '/works/$workId' : null;
    return ApiBook(
      id: _stableId(workKey ?? (key.isEmpty ? title : key)),
      workKey: workKey,
      title: title.isEmpty ? 'Untitled book' : title,
      isbn: isbns is List && isbns.isNotEmpty ? asString(isbns.first) : '',
      genre: genre,
      format: 'book',
      pages: asInt(json['number_of_pages_median']) ?? 0,
      listPrice: 0,
      publishedOn: year?.toString() ?? '',
      author: ApiAuthor(id: 0, firstName: authorName, lastName: ''),
      coverUrl: coverId == null || coverId <= 0 ? null : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg',
    );
  }

  static int _stableId(String value) => value.codeUnits.fold<int>(0, (a, b) => (a * 31 + b) & 0x7fffffff);

  static String _genreFromSubjects(List<String> subjects) {
    final text = subjects.join(' ').toLowerCase();
    if (text.contains('science fiction') || text.contains('fantasy')) return 'science_fiction';
    if (text.contains('crime') || text.contains('detective') || text.contains('mystery')) return 'crime';
    if (text.contains('history')) return 'history';
    if (text.contains('science')) return 'science';
    if (text.contains('cook')) return 'cooking';
    if (text.contains('juvenile') || text.contains('children')) return 'children';
    if (text.contains('biography') || text.contains('autobiography')) return 'biography';
    if (text.contains('fiction') || text.contains('novel')) return 'fiction';
    return '';
  }

  /// The same book with author / publisher added (used by the details screen
  /// when the list did not contain them).
  ApiBook copyWith({ApiAuthor? author, ApiPublisher? publisher}) {
    return ApiBook(
      id: id,
      title: title,
      isbn: isbn,
      authorId: authorId,
      publisherId: publisherId,
      genre: genre,
      format: format,
      pages: pages,
      listPrice: listPrice,
      publishedOn: publishedOn,
      author: author ?? this.author,
      publisher: publisher ?? this.publisher,
      coverUrl: coverUrl,
      workKey: workKey,
    );
  }

  // ---------- text for the screens ----------

  static String _capitalWords(String snakeCase) {
    return snakeCase
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  /// "science_fiction" -> "Science Fiction" (also used by the genre chips)
  static String genreText(String genre) =>
      genre.isEmpty ? 'Unknown genre' : _capitalWords(genre);

  String get genreLabel => genreText(genre);

  /// "ebook" -> "Ebook"
  String get formatLabel => format.isEmpty ? 'Unknown format' : _capitalWords(format);

  /// The real author name, or "Author #18" when only the id is known.
  String get authorName {
    final a = author;
    if (a != null && a.fullName.isNotEmpty) return a.fullName;
    return authorId == null ? 'Unknown author' : 'Author #$authorId';
  }

  /// Publisher name, "Publisher #11" when only the id is known, null if none.
  String? get publisherName {
    final p = publisher;
    if (p != null && p.name.isNotEmpty) return p.name;
    return publisherId == null ? null : 'Publisher #$publisherId';
  }

  /// The real price from the API (list_price), e.g. "$38.07".
  String get priceLabel => listPrice > 0 ? '\$${listPrice.toStringAsFixed(2)}' : 'Price unavailable';

  String get pagesLabel => pages > 0
      ? (workKey == null ? '$pages pages' : '$pages pages (median)')
      : 'Pages unknown';

  /// "2012-03-17" -> "17 Mar 2012". Unknown text is shown as it is.
  String get publishedLabel {
    final date = DateTime.tryParse(publishedOn);
    if (date == null) return publishedOn.isEmpty ? 'Unknown date' : publishedOn;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// Used for the Hero animation between a card and the details screen.
  String get heroTag => 'api_book_$id';

  // ---------- cart ----------

  /// Id of this book inside the shared cart. Local books use ids such as
  /// "a01" or "w07", so "api_book_<id>" can never collide with them.
  String get cartId => 'api_book_$id';

  static const List<Color> _genreColors = [
    Color(0xFF785344), // fiction
    Color(0xFF74454B), // crime
    Color(0xFF65747D), // science_fiction
    Color(0xFFB18B6B), // history
    Color(0xFF8799A2), // science
    Color(0xFFA9714F), // cooking
    Color(0xFF6F8068), // children
    Color(0xFFA8A17D), // biography
  ];

  /// Muted cover colour for the generated cover (the API has no cover images).
  Color get coverColor {
    final index = genres.indexOf(genre);
    return _genreColors[index == -1 ? 0 : index];
  }

  /// Turns this API book into a `Book` for the existing CartProvider.
  /// The price is the REAL list_price from the API.
  Book toCartBook() {
    final publisherText = publisherName == null ? '' : ' Published by $publisherName.';
    return Book(
      id: cartId,
      season: Season.autumn, // required by Book, not shown for API books
      title: title,
      author: authorName,
      genre: genreLabel,
      moodIds: const [],
      tags: const [],
      rating: 0,
      ratingCount: 0,
      price: listPrice,
      isAvailable: listPrice > 0,
      pages: pages,
      synopsis: '$formatLabel, $pagesLabel.$publisherText',
      reviews: const [],
      coverColor: coverColor,
      accentColor: const Color(0xFFF7F1E8),
      externalImageUrl: coverUrl,
    );
  }
}
