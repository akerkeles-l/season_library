import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/reading_status.dart';
import '../services/local_storage.dart';

/// One source of truth for favorites and reading lists, shared by details,
/// the profile and deep-linked routes.
class ShelfProvider extends ChangeNotifier {
  ShelfProvider(this._storage) {
    final raw = _storage.read(LocalStorage.shelfKey);
    if (raw is! Map<String, dynamic>) return;
    for (final book in LocalStorage.decodeBooks(raw['books'])) {
      _books[book.id] = book;
    }
    final favorites = raw['favorites'];
    if (favorites is List) _favorites.addAll(favorites.whereType<String>());
    final statuses = raw['statuses'];
    if (statuses is Map<String, dynamic>) {
      for (final entry in statuses.entries) {
        for (final status in ReadingStatus.values) {
          if (entry.value == status.name) _statuses[entry.key] = status;
        }
      }
    }
    _favorites.removeWhere((id) => !_books.containsKey(id));
    _statuses.removeWhere((id, _) => !_books.containsKey(id));
  }

  final LocalStorage _storage;
  final Map<String, Book> _books = {};
  final Set<String> _favorites = {};
  final Map<String, ReadingStatus> _statuses = {};

  List<Book> get books => List.unmodifiable(_books.values);
  Set<String> get favorites => Set.unmodifiable(_favorites);
  Map<String, ReadingStatus> get statuses => Map.unmodifiable(_statuses);

  void toggleFavorite(Book book) {
    _books[book.id] = book;
    if (!_favorites.remove(book.id)) _favorites.add(book.id);
    _save();
  }

  void setStatus(Book book, ReadingStatus? status) {
    _books[book.id] = book;
    if (status == null) {
      _statuses.remove(book.id);
    } else {
      _statuses[book.id] = status;
    }
    _save();
  }

  void _save() {
    _books.removeWhere((id, _) =>
        !_favorites.contains(id) && !_statuses.containsKey(id));
    unawaited(_storage.write(LocalStorage.shelfKey, {
      'books': _books.values.map((book) => book.toJson()).toList(),
      'favorites': _favorites.toList(),
      'statuses': _statuses.map((id, status) => MapEntry(id, status.name)),
    }));
    notifyListeners();
  }
}
