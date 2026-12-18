import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_book.dart';

enum ApiLoadError { connection, timeout, rateLimited, server, badData, notFound }

class ApiLoadException implements Exception {
  ApiLoadException(this.error, this.message, {this.details});
  final ApiLoadError error;
  final String message;
  final String? details;
  @override
  String toString() => 'ApiLoadException($error): $message ${details ?? ''}';
}

class BooksPage {
  const BooksPage({required this.books, required this.hasMore, this.totalCount});
  final List<ApiBook> books;
  final bool hasMore;
  final int? totalCount;
}

/// Explore catalogue powered by the Open Library Search API.
/// This is deliberately separate from the user's 40 curated Library books.
/// API docs: https://openlibrary.org/dev/docs/api/search
class BookstoreApiService {
  BookstoreApiService({http.Client? client, this.timeout = defaultTimeout})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;
  static const String host = 'openlibrary.org';
  static const Duration defaultTimeout = Duration(seconds: 15);
  static const int pageSize = 20;

  Future<BooksPage> fetchBooks({
    int page = 1,
    int limit = pageSize,
    String? title,
    String? genre,
  }) async {
    final searchText = title?.trim() ?? '';
    final queryText = [
      if (searchText.isNotEmpty) searchText,
      if (genre != null) 'subject:${_subjectForGenre(genre)}',
      if (searchText.isEmpty && genre == null) 'popular books',
    ].join(' ');
    final uri = Uri.https(host, '/search.json', {
      'q': queryText,
      'page': '$page',
      'limit': '$limit',
      'fields': 'key,title,author_name,first_publish_year,cover_i,isbn,subject,edition_count,number_of_pages_median',
    });
    final response = await _get(uri);
    final decoded = _decodeMap(response);
    final docs = decoded['docs'];
    if (docs is! List) {
      throw ApiLoadException(ApiLoadError.badData, 'Open Library returned an unexpected response.', details: 'Missing docs array');
    }
    var books = docs
        .whereType<Map<String, dynamic>>()
        .where((doc) => ApiBook.asString(doc['title']).trim().isNotEmpty)
        .map(ApiBook.fromOpenLibraryJson)
        .toList();
    if (searchText.isNotEmpty) {
      final needle = searchText.toLowerCase();
      books = books.where((book) => book.title.toLowerCase().contains(needle) ||
          book.authorName.toLowerCase().contains(needle)).toList();
    }
    books = {for (final book in books) book.id: book}.values.toList();
    final total = ApiBook.asInt(decoded['numFound']) ?? ApiBook.asInt(decoded['num_found']);
    return BooksPage(
      books: books,
      hasMore: total != null ? page * limit < total : docs.length == limit,
      totalCount: total,
    );
  }

  /// Resolve a stable Open Library work identifier, not a transient search hash.
  Future<ApiBook> fetchWork(String id) async {
    if (!RegExp(r'^OL[0-9]+W$').hasMatch(id)) {
      throw ApiLoadException(ApiLoadError.badData, 'Invalid book identifier.');
    }
    final data = _decodeMap(await _get(Uri.https(host, '/works/$id.json')));
    if (ApiBook.asString(data['title']).trim().isEmpty) {
      throw ApiLoadException(ApiLoadError.badData, 'This book has no readable details.');
    }
    final covers = data['covers'];
    final authors = <String>[];
    final rawAuthors = data['authors'];
    if (rawAuthors is List && rawAuthors.isNotEmpty) {
      final first = rawAuthors.first;
      final author = first is Map ? first['author'] : null;
      final key = author is Map ? ApiBook.asString(author['key']) : '';
      if (RegExp(r'^/authors/OL[0-9]+A$').hasMatch(key)) {
        try {
          final detail = _decodeMap(await _get(Uri.https(host, '$key.json')));
          final name = ApiBook.asString(detail['name']).trim();
          if (name.isNotEmpty) authors.add(name);
        } on ApiLoadException {
          // Optional author metadata must not hide a valid work.
        }
      }
    }
    return ApiBook.fromOpenLibraryJson({
      'key': '/works/$id',
      'title': data['title'],
      'subject': data['subjects'],
      'author_name': authors,
      if (covers is List && covers.isNotEmpty) 'cover_i': covers.first,
    });
  }

  void close() => _client.close();

  // Open Library search results already include author names. These methods
  // remain for compatibility with the details screen and return no fake data.
  Future<ApiAuthor> fetchAuthor(int id) async => throw ApiLoadException(
      ApiLoadError.badData, 'Author details are not available for this result.');
  Future<ApiPublisher> fetchPublisher(int id) async => throw ApiLoadException(
      ApiLoadError.badData, 'Publisher details are not available for this result.');

  static String _subjectForGenre(String genre) {
    const map = {
      'fiction': 'fiction', 'crime': 'crime', 'science_fiction': 'science_fiction',
      'history': 'history', 'science': 'science', 'cooking': 'cooking',
      'children': 'juvenile_fiction', 'biography': 'biography',
    };
    return map[genre] ?? genre.replaceAll('_', ' ');
  }

  Future<http.Response> _get(Uri url) async {
    try {
      final response = await _client.get(url, headers: {
        'Accept': 'application/json',
        'User-Agent': 'AutumnPagesStudentProject/1.0 (educational book discovery app)',
      }).timeout(timeout);
      if (response.statusCode == 404) {
        throw ApiLoadException(ApiLoadError.notFound, 'This book was not found.');
      }
      if (response.statusCode == 429) {
        throw ApiLoadException(ApiLoadError.rateLimited,
            'Open Library is receiving too many requests. Please wait and retry.', details: 'HTTP 429');
      }
      if (response.statusCode != 200) {
        throw ApiLoadException(ApiLoadError.server,
            'The book service returned an error (HTTP ${response.statusCode}).',
            details: 'URL: $url\n${response.body}');
      }
      return response;
    } on TimeoutException {
      throw ApiLoadException(ApiLoadError.timeout, 'The request timed out. Please try again.');
    } on ApiLoadException {
      rethrow;
    } catch (e) {
      debugPrint('Open Library request failed: $e');
      throw ApiLoadException(ApiLoadError.connection,
          'Could not connect to Open Library.', details: '$e');
    }
  }

  static Map<String, dynamic> _decodeMap(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic>) return data;
    } on FormatException catch (e) {
      throw ApiLoadException(ApiLoadError.badData, 'The service returned invalid JSON.', details: '$e');
    }
    throw ApiLoadException(ApiLoadError.badData, 'The service returned an unexpected response format.');
  }
}
