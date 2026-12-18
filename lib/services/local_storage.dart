import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';

/// Versioned JSON keys keep the existing Notes and Moments data untouched.
class LocalStorage {
  const LocalStorage(this.prefs);

  final SharedPreferences prefs;
  static const cartKey = 'cart_books_v1';
  static const shelfKey = 'reading_shelf_v1';

  Object? read(String key) {
    try {
      final raw = prefs.getString(key);
      return raw == null ? null : jsonDecode(raw);
    } catch (error) {
      debugPrint('Unable to restore $key: $error');
      return null;
    }
  }

  Future<void> write(String key, Object value) async {
    try {
      if (!await prefs.setString(key, jsonEncode(value))) {
        debugPrint('Unable to save $key');
      }
    } catch (error) {
      debugPrint('Unable to save $key: $error');
    }
  }

  static List<Book> decodeBooks(Object? data) {
    if (data is! List) return [];
    final books = <String, Book>{};
    for (final item in data) {
      if (item is! Map<String, dynamic>) continue;
      try {
        final book = Book.fromJson(item);
        books[book.id] = book;
      } catch (error) {
        debugPrint('Skipping invalid saved book: $error');
      }
    }
    return books.values.toList();
  }
}
