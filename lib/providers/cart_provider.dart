import 'dart:async';

import 'package:flutter/foundation.dart';
import '../services/local_storage.dart';

import '../models/book.dart';

/// One global cart for the whole app. Every screen reads the same list,
/// so a change made in the Cart screen shows up in the Catalog at once.
class CartProvider extends ChangeNotifier {
  CartProvider({LocalStorage? storage}) : _storage = storage {
    _cart.addAll(LocalStorage.decodeBooks(storage?.read(LocalStorage.cartKey)));
  }

  final LocalStorage? _storage;
  final List<Book> _cart = [];

  List<Book> get cart => List.unmodifiable(_cart);

  void _changed() {
    final storage = _storage;
    if (storage != null) {
      unawaited(storage.write(LocalStorage.cartKey,
          _cart.map((book) => book.toJson()).toList()));
    }
    notifyListeners();
  }

  int get itemCount => _cart.length;

  List<Book> get items => cart;

  double get totalPrice {
    double total = 0;
    for (final book in _cart) {
      total += book.price;
    }
    return total;
  }

  bool contains(String bookId) => _cart.any((book) => book.id == bookId);

  void add(Book book) {
    if (!book.isAvailable || contains(book.id)) return;
    _cart.add(book);
    _changed();
  }

  void remove(String bookId) {
    _cart.removeWhere((book) => book.id == bookId);
    _changed();
  }

  /// Add if it is not in the cart, remove if it is (Add to Cart / Remove button).
  void toggle(Book book) {
    if (contains(book.id)) {
      remove(book.id);
    } else {
      add(book);
    }
  }

  void clear() {
    _cart.clear();
    _changed();
  }
}
