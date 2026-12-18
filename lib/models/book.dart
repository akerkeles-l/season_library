import 'package:flutter/material.dart';

import 'season.dart';

/// One reader review shown on the Book Details screen.
class Review {
  const Review({
    required this.reader,
    required this.stars,
    required this.comment,
  });

  final String reader;
  final int stars; // 1 to 5
  final String comment;

  Map<String, dynamic> toJson() => {
    'reader': reader, 'stars': stars, 'comment': comment,
  };

  /// Ready for a future REST API: `Review.fromJson(jsonDecode(body))`.
  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      reader: json['reader'] as String,
      stars: json['stars'] as int,
      comment: json['comment'] as String,
    );
  }
}

/// A book in the catalogue. All fields are final: a Book never changes.
/// Things that change (favorite, reading status, cart) live in AppShell state.
class Book {
  const Book({
    required this.id,
    required this.season,
    required this.title,
    required this.author,
    required this.genre,
    required this.moodIds,
    required this.tags,
    required this.rating,
    required this.ratingCount,
    required this.price,
    required this.isAvailable,
    required this.pages,
    required this.synopsis,
    required this.reviews,
    required this.coverColor,
    required this.accentColor,
    this.imageAsset,
    this.externalImageUrl,
    this.isFeatured = false,
    this.isPopular = false,
    this.language = '',
  });

  /// A book of the curated 40-book collection (lib/data/sample_books.dart).
  /// We do NOT invent ratings, reviews or page counts for these books, so
  /// they are left empty and the UI hides them. The price is the shared demo
  /// price, because the cart needs a number.
  const Book.local({
    required this.id,
    required this.season,
    required this.title,
    required this.author,
    required this.genre,
    required this.language,
    required this.moodIds,
    required this.synopsis,
    required this.coverColor,
    required this.accentColor,
    this.isFeatured = false,
    this.isPopular = false,
    this.externalImageUrl,
  })  : tags = const [],
        rating = 0,
        ratingCount = 0,
        price = demoPrice,
        isAvailable = true,
        pages = 0,
        reviews = const [],
        imageAsset = null;

  final String id;

  /// Which seasonal collection the book belongs to.
  final Season season;
  final String title;
  final String author;
  final String genre;
  final List<String> moodIds;
  final List<String> tags;
  final double rating; // 0.0 to 5.0
  final int ratingCount;
  final double price;
  final bool isAvailable;
  final int pages;
  final String synopsis;
  final List<Review> reviews;
  final Color coverColor;
  final Color accentColor;

  /// Optional asset path, e.g. 'assets/images/lantern_keeper.png'.
  /// `null` means "use the generated cover".
  final String? imageAsset;
  final String? externalImageUrl;

  final bool isFeatured;
  final bool isPopular;

  /// 'Kazakh', 'Russian' or 'English' ('' when unknown, for example for the cart copy of an API book).
  final String language;

  /// Books added by pull-to-refresh in the Library (LW8 demo) have ids that
  /// start with "new_". They are not part of the permanent 40 books.
  bool get isDemoItem => id.startsWith('new_');

  String get priceLabel => '\$${price.toStringAsFixed(2)}';

  String get ratingCountLabel {
    if (ratingCount >= 1000) {
      return '${(ratingCount / 1000).toStringAsFixed(1)}k';
    }
    return '$ratingCount';
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  /// The shared price of the 40 curated books (the cart needs a number).
  /// API books use their real list_price instead.
  static const double demoPrice = 9.99;

  bool get hasRating => rating > 0;

  Map<String, dynamic> toJson() => {
    'id': id, 'season': season.name, 'title': title, 'author': author,
    'genre': genre, 'moodIds': moodIds, 'tags': tags, 'rating': rating,
    'ratingCount': ratingCount, 'price': price, 'isAvailable': isAvailable,
    'pages': pages, 'synopsis': synopsis,
    'reviews': reviews.map((review) => review.toJson()).toList(),
    'coverColor': coverColor.toARGB32(), 'accentColor': accentColor.toARGB32(),
    'imageAsset': imageAsset, 'externalImageUrl': externalImageUrl,
    'isFeatured': isFeatured, 'isPopular': isPopular, 'language': language,
  };

  /// A snapshot of a real catalogue item, including temporary demo arrivals.
  factory Book.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key] is String ? json[key] as String : '';
    List<String> strings(String key) =>
        (json[key] is List ? json[key] as List : const []).whereType<String>().toList();
    int integer(String key, [int fallback = 0]) =>
        json[key] is num ? (json[key] as num).toInt() : fallback;
    final id = text('id');
    final price = json['price'];
    if (id.isEmpty || text('title').isEmpty || price is! num ||
        !price.isFinite || price < 0) {
      throw const FormatException('Invalid stored book');
    }
    final reviews = <Review>[];
    final rawReviews = json['reviews'];
    if (rawReviews is List) {
      for (final item in rawReviews.whereType<Map<String, dynamic>>()) {
        try { reviews.add(Review.fromJson(item)); } on TypeError { /* skip invalid review */ }
      }
    }
    return Book(
      id: id,
      season: Season.values.firstWhere((s) => s.name == text('season'),
          orElse: () => Season.autumn),
      title: text('title'), author: text('author'), genre: text('genre'),
      moodIds: strings('moodIds'), tags: strings('tags'),
      rating: json['rating'] is num ? (json['rating'] as num).toDouble() : 0,
      ratingCount: integer('ratingCount'), price: price.toDouble(),
      isAvailable: json['isAvailable'] == true, pages: integer('pages'),
      synopsis: text('synopsis'), reviews: reviews,
      coverColor: Color(integer('coverColor', 0xFF785344)),
      accentColor: Color(integer('accentColor', 0xFFF7EFE0)),
      imageAsset: text('imageAsset').isEmpty ? null : text('imageAsset'),
      externalImageUrl: text('externalImageUrl').isEmpty ? null : text('externalImageUrl'),
      isFeatured: json['isFeatured'] == true, isPopular: json['isPopular'] == true,
      language: text('language'),
    );
  }
}
