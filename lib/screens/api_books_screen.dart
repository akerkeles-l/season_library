import 'package:flutter/material.dart';

import '../models/api_book.dart';
import '../services/bookstore_api_service.dart';
import '../theme/season_palette.dart';
import '../widgets/api_book_card.dart';
import '../widgets/api_book_carousel.dart';
import '../widgets/api_state_views.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/responsive_center.dart';
import '../widgets/section_header.dart';
import 'all_api_books_screen.dart';
import 'api_book_details_screen.dart';
import 'cart_screen.dart';

/// Explore tab (Lab 10): books from the Open Library REST API.
/// These books are online data and are NOT part of the 40 curated books.
///
/// The screen is always in one of these states:
///   loading -> spinner + "Loading books..."
///   error   -> icon + the real reason + "Retry Connection"
///   empty   -> "No books" + "Retry Connection"
///   success -> carousel (first 5 books) + list (the other books) + button
///              "Browse all books" (pull down to refresh)
class ApiBooksScreen extends StatefulWidget {
  const ApiBooksScreen({super.key, this.service});

  /// Tests give a fake HTTP client through this service. The app uses the real one.
  final BookstoreApiService? service;

  @override
  State<ApiBooksScreen> createState() => _ApiBooksScreenState();
}

class _ApiBooksScreenState extends State<ApiBooksScreen> {
  late final BookstoreApiService _service = widget.service ?? BookstoreApiService();

  /// How many books the carousel shows. The rest go to the list below it.
  static const int _carouselSize = 5;

  List<ApiBook> _books = [];
  bool _isLoading = true;
  ApiLoadException? _error;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    if (widget.service == null) _service.close();
    super.dispose();
  }

  /// First load and the Retry button: always a NEW real request.
  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await _service.fetchBooks();
      if (!mounted) return;
      setState(() {
        _books = page.books;
        _isLoading = false;
      });
    } on ApiLoadException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  /// Pull to refresh: if it fails, the old list stays and a SnackBar is shown.
  Future<void> _refresh() async {
    try {
      final page = await _service.fetchBooks();
      if (!mounted) return;
      setState(() => _books = page.books);
    } on ApiLoadException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _openDetails(ApiBook book, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ApiBookDetailsScreen(
          book: book,
          heroTag: heroTag,
          service: _service,
        ),
      ),
    );
  }

  void _openAllBooks() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AllApiBooksScreen(service: _service),
      ),
    );
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartScreen()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const ApiLoadingView();

    if (_error != null) {
      return ApiMessageView(
        icon: Icons.cloud_off_outlined,
        message: _error!.message,
        details: _error!.details,
        buttonLabel: 'Retry Connection',
        onPressed: _loadBooks,
      );
    }

    if (_books.isEmpty) {
      return ApiMessageView(
        icon: Icons.menu_book_outlined,
        message: 'The server returned no books.',
        buttonLabel: 'Retry Connection',
        onPressed: _loadBooks,
      );
    }

    final featured = _books.take(_carouselSize).toList();
    final others = _books.skip(_carouselSize).toList();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const SectionHeader(title: 'Featured books'),
          ApiBookCarousel(
            books: featured,
            heroPrefix: 'explore_carousel_',
            onOpenBook: _openDetails,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const Key('browse_all_button'),
              onPressed: _openAllBooks,
              icon: const Icon(Icons.travel_explore),
              label: const Text('Browse all books'),
            ),
          ),
          if (others.isNotEmpty) ...[
            const SectionHeader(title: 'More books'),
            for (final book in others) ...[
              ApiBookCard(
                book: book,
                heroTag: 'explore_list_${book.id}',
                onTap: () => _openDetails(book, 'explore_list_${book.id}'),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [CartBadgeButton(onPressed: _openCart)],
      ),
      body: ResponsiveCenter(
        maxWidth: 700,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Explore books from Open Library. These results are '
                  'separate from the 40 books of your Library.',
                  style: TextStyle(fontSize: 12, color: context.palette.coffee),
                ),
              ),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }
}
