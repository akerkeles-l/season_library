import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/sample_books.dart';
import '../models/api_book.dart';
import '../models/book.dart';
import '../providers/cart_provider.dart';
import '../providers/shelf_provider.dart';
import '../services/bookstore_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/api_state_views.dart';
import 'api_book_details_screen.dart';
import 'book_details_screen.dart';

/// Accept either the native full URI or its path as delivered by Flutter.
String? bookIdFromLink(String location) {
  final uri = Uri.tryParse(location);
  if (uri == null) return null;
  if (uri.hasScheme && (uri.scheme != 'narxoz' || uri.host != 'library')) {
    return null;
  }
  if (!uri.hasScheme && uri.hasAuthority) return null;
  final parts = uri.pathSegments;
  if (parts.length != 2 || parts[0] != 'book') return null;
  final id = parts[1];
  return RegExp(r'^[a-zA-Z0-9_]{1,80}$').hasMatch(id) ? id : null;
}

class BookLinkScreen extends StatefulWidget {
  const BookLinkScreen({super.key, required this.location, required this.isDark});

  final String location;
  final bool isDark;

  @override
  State<BookLinkScreen> createState() => _BookLinkScreenState();
}

class _BookLinkScreenState extends State<BookLinkScreen> {
  late final String? _id = bookIdFromLink(widget.location);
  final _service = BookstoreApiService();
  Future<ApiBook>? _remote;
  Book? _resolvedLocal;

  @override
  void initState() {
    super.initState();
    final id = _id;
    if (id != null && RegExp(r'^OL[0-9]+W$').hasMatch(id)) {
      _remote = _service.fetchWork(id);
    }
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  Widget _message(String message, {VoidCallback? retry}) => Scaffold(
    appBar: AppBar(title: const Text('Book details')),
    body: ApiMessageView(
      icon: Icons.menu_book_outlined,
      message: message,
      buttonLabel: retry == null ? 'Back' : 'Retry Connection',
      onPressed: retry ?? () => Navigator.of(context).pop(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shelf = context.watch<ShelfProvider>();
    final cart = context.watch<CartProvider>();
    Book? local = _resolvedLocal;
    for (final book in [...sampleBooks, ...shelf.books, ...cart.items]) {
      if (book.id == _id) {
        local = book;
        _resolvedLocal = book;
        break;
      }
    }
    if (local != null) {
      final book = local;
      return Theme(
        data: AppTheme.forSeason(book.season, dark: widget.isDark),
        child: BookDetailsScreen(
          book: book,
          initialFavorite: shelf.favorites.contains(book.id),
          initialStatus: shelf.statuses[book.id],
          initialInCart: cart.contains(book.id),
          onToggleFavorite: () => shelf.toggleFavorite(book),
          onStatusChanged: (status) => shelf.setStatus(book, status),
          onToggleCart: () => cart.toggle(book),
        ),
      );
    }
    if (_remote == null) return _message('This book link is invalid or the book was not found.');
    return FutureBuilder<ApiBook>(
      future: _remote,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: const Text('Book details')),
            body: const ApiLoadingView(),
          );
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return _message(error is ApiLoadException ? error.message : 'Unable to load this book.',
              retry: () => setState(() => _remote = _service.fetchWork(_id!)));
        }
        final book = snapshot.data!;
        return ApiBookDetailsScreen(book: book, heroTag: 'linked_${book.id}', service: _service);
      },
    );
  }
}
