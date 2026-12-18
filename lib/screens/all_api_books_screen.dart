import 'dart:async';

import 'package:flutter/material.dart';

import '../models/api_book.dart';
import '../services/bookstore_api_service.dart';
import '../theme/app_theme.dart';
import '../theme/season_palette.dart';
import '../widgets/api_book_card.dart';
import '../widgets/api_state_views.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/responsive_center.dart';
import 'api_book_details_screen.dart';
import 'cart_screen.dart';

/// All API Books (Lab 10): the whole online catalogue, 20 books at a time.
///
/// * Search by title or author -> Open Library query, debounced
/// * Genre filter       -> Open Library subject query
/// * Pagination         -> _page / _limit, with a "Load more" button
/// * States             -> loading, error + Retry, empty + Clear filters
///
/// `_requestNumber` protects us from late answers: if the user searches again
/// while an older request is still running, the old answer is ignored.
class AllApiBooksScreen extends StatefulWidget {
  const AllApiBooksScreen({super.key, this.service});

  final BookstoreApiService? service;

  @override
  State<AllApiBooksScreen> createState() => _AllApiBooksScreenState();
}

class _AllApiBooksScreenState extends State<AllApiBooksScreen> {
  late final BookstoreApiService _service = widget.service ?? BookstoreApiService();
  final TextEditingController _searchController = TextEditingController();

  // current filters
  String _title = '';
  String? _genre; // null = all genres

  // data
  final List<ApiBook> _books = [];
  int _page = 1;
  bool _hasMore = false;
  int? _totalCount;

  // state
  bool _isLoading = true; // first page of a new search
  bool _isLoadingMore = false; // "Load more"
  ApiLoadException? _error;
  int _requestNumber = 0;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadFirstPage();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _requestNumber++;
    if (widget.service == null) _service.close();
    _searchController.dispose();
    super.dispose();
  }

  /// New search / new genre / Retry: start again from page 1.
  Future<void> _loadFirstPage() async {
    _debounce?.cancel();
    _title = _searchController.text.trim();
    final request = ++_requestNumber;
    setState(() {
      _isLoading = true;
      _isLoadingMore = false;
      _error = null;
      _totalCount = null;
      _books.clear();
    });
    try {
      final page = await _service.fetchBooks(page: 1, title: _title, genre: _genre);
      if (!mounted || request != _requestNumber) return;
      setState(() {
        _books
          ..clear()
          ..addAll(page.books);
        _page = 1;
        _hasMore = page.hasMore;
        _totalCount = page.totalCount;
        _isLoading = false;
      });
    } on ApiLoadException catch (e) {
      if (!mounted || request != _requestNumber) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  /// "Load more": add the next page below the books we already have.
  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    final request = _requestNumber;
    setState(() => _isLoadingMore = true);
    try {
      final page = await _service.fetchBooks(
        page: _page + 1,
        title: _title,
        genre: _genre,
      );
      if (!mounted || request != _requestNumber) return;
      setState(() {
        final known = _books.map((book) => book.id).toSet();
        _books.addAll(page.books.where((book) => known.add(book.id)));
        _page += 1;
        _hasMore = page.hasMore;
        _isLoadingMore = false;
      });
    } on ApiLoadException catch (e) {
      if (!mounted || request != _requestNumber) return;
      // keep the books we already have, just tell the user
      setState(() => _isLoadingMore = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    // Invalidate in-flight responses immediately, not after the timer fires.
    _requestNumber++;
    setState(() {
      _isLoading = true;
      _isLoadingMore = false;
      _error = null;
      _books.clear();
      _totalCount = null;
    });
    _debounce = Timer(const Duration(milliseconds: 400), _loadFirstPage);
  }

  void _search() {
    FocusScope.of(context).unfocus();
    _title = _searchController.text.trim();
    _loadFirstPage();
  }

  void _selectGenre(String? genre) {
    _genre = genre;
    _loadFirstPage();
  }

  void _clearFilters() {
    _searchController.clear();
    _title = '';
    _genre = null;
    _loadFirstPage();
  }

  void _openDetails(ApiBook book) {
    final tag = 'all_list_${book.id}';
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ApiBookDetailsScreen(
          book: book,
          heroTag: tag,
          service: _service,
        ),
      ),
    );
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartScreen()),
    );
  }

  Widget _genreChip(String label, String? genre) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _genre == genre,
        showCheckmark: false,
        onSelected: (_) => _selectGenre(genre),
      ),
    );
  }

  Widget _buildFilters() {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: _onQueryChanged,
            onSubmitted: (_) => _search(),
            decoration: AppTheme.inputDecoration(
              context,
              hint: 'Search title or author',
              icon: Icons.search,
              suffix: IconButton(
                tooltip: 'Search',
                icon: const Icon(Icons.arrow_forward),
                onPressed: _search,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              key: const Key('genre_chips'),
              scrollDirection: Axis.horizontal,
              children: [
                _genreChip('All', null),
                for (final genre in ApiBook.genres)
                  _genreChip(ApiBook.genreText(genre), genre),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _totalCount == null
                    ? '${_books.length} books loaded'
                    : '${_books.length} of $_totalCount books loaded',
                style: TextStyle(color: p.coffee, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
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
        onPressed: _loadFirstPage,
      );
    }

    if (_books.isEmpty && !_hasMore) {
      return ApiMessageView(
        icon: Icons.search_off_outlined,
        message: 'No books found. Try another title or genre.',
        buttonLabel: 'Clear filters',
        onPressed: _clearFilters,
      );
    }

    // One extra row at the end holds the "Load more" button.
    final extraRow = _hasMore ? 1 : 0;
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: ListView.separated(
        key: const Key('all_books_list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: _books.length + extraRow,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == _books.length) {
            return Center(
              child: _isLoadingMore
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    )
                  : OutlinedButton(
                      key: const Key('load_more_button'),
                      onPressed: _loadMore,
                      child: const Text('Load more'),
                    ),
            );
          }
          final book = _books[index];
          return ApiBookCard(
            book: book,
            heroTag: 'all_list_${book.id}',
            onTap: () => _openDetails(book),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All API Books'),
        actions: [CartBadgeButton(onPressed: _openCart)],
      ),
      body: ResponsiveCenter(
        maxWidth: 700,
        child: LayoutBuilder(builder: (context, constraints) => Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.65),
              child: SingleChildScrollView(child: _buildFilters()),
            ),
            Expanded(child: _buildBody()),
          ],
        )),
      ),
    );
  }
}
