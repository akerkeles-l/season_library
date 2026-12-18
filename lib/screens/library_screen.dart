import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/season.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../theme/season_palette.dart';
import '../widgets/book_list_tile.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/catalog_grid_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_center.dart';
import '../widgets/swipe_delete_background.dart';

/// Library tab: the local catalog of the 40 curated books (LW8).
///
/// * Season chips : All / Autumn / Winter / Spring / Summer
/// * Search       : by title and author
/// * Genre filter : a drop-down built from the books we have
/// * List view    : ListView.separated + swipe to delete (Dismissible) + UNDO
/// * Grid view    : GridView.builder, childAspectRatio 0.72
/// * Refresh      : pull down adds a demo book "(New #41)" at the top
/// * Empty        : "Catalog is Empty" + "Reset Catalog"
///
/// `_allItems` is our own copy of the catalog. Deleting, undoing, refreshing
/// and resetting change that copy. The filters only decide WHICH of those
/// books are visible, they never change the copy.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.books,
    required this.onOpenBook,
    required this.onOpenCart,
    this.selectedSeason,
    this.seasonRequest = 0,
  });

  /// The permanent 40 books.
  final List<Book> books;
  final ValueChanged<Book> onOpenBook;
  final VoidCallback onOpenCart;

  /// Home asks the Library to show one season. `seasonRequest` is a counter
  /// that goes up on every request, so asking for the SAME season twice still
  /// counts as a new request.
  final Season? selectedSeason;
  final int seasonRequest;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late List<Book> _allItems;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  Season? _season; // null = All Books
  String _genre = 'All';
  bool _isGrid = false;
  int _newBookCounter = 0;

  @override
  void initState() {
    super.initState();
    _allItems = List<Book>.of(widget.books);
    _season = widget.selectedSeason;
  }

  @override
  void didUpdateWidget(covariant LibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seasonRequest != widget.seasonRequest) {
      _season = widget.selectedSeason;
      _genre = 'All';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // Filters
  // ------------------------------------------------------------------

  List<String> get _genres {
    final genres = _allItems.map((b) => b.genre).toSet().toList()..sort();
    return ['All', ...genres];
  }

  List<Book> get _visibleBooks {
    final q = _query.trim().toLowerCase();
    return _allItems.where((book) {
      final matchesSeason = _season == null || book.season == _season;
      final matchesQuery = q.isEmpty ||
          book.title.toLowerCase().contains(q) ||
          book.author.toLowerCase().contains(q);
      final matchesGenre = _genre == 'All' || book.genre == _genre;
      return matchesSeason && matchesQuery && matchesGenre;
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _season = null;
      _genre = 'All';
    });
  }

  // ------------------------------------------------------------------
  // Refresh, delete, undo, reset (LW8)
  // ------------------------------------------------------------------

  /// Pull to refresh: wait 1.5 s, then add a demo book to the START of the list.
  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    _newBookCounter++;
    final number = widget.books.length + _newBookCounter; // 41, 42, ...
    final template = widget.books.first;
    final newBook = Book(
      id: 'new_${DateTime.now().microsecondsSinceEpoch}',
      season: _season ?? Season.autumn,
      title: 'New Arrival (New #$number)',
      author: 'Demo item',
      genre: 'Demo',
      moodIds: const [],
      tags: const ['Demo'],
      rating: 0,
      ratingCount: 0,
      price: Book.demoPrice,
      isAvailable: true,
      pages: 0,
      synopsis: 'A demo book added by pull-to-refresh. It is not one of the '
          '40 curated books. Use "Reset catalog" to remove it.',
      reviews: const [],
      coverColor: template.coverColor,
      accentColor: template.accentColor,
    );

    setState(() => _allItems.insert(0, newBook));
  }

  /// Dismissible.onDismissed: remove the book and offer UNDO.
  /// The visible list can be filtered, so we look the book up in `_allItems`
  /// and remember its REAL index. UNDO puts it back at exactly that index.
  void _deleteBook(Book book) {
    final index = _allItems.indexWhere((b) => b.id == book.id);
    if (index == -1) return;
    setState(() {
      _allItems.removeAt(index);
      if (!_genres.contains(_genre)) _genre = 'All';
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${book.title}" deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              if (!mounted || _allItems.any((item) => item.id == book.id)) return;
              setState(() => _allItems.insert(index.clamp(0, _allItems.length).toInt(), book));
            },
          ),
        ),
      );
  }

  void _resetCatalog() {
    _searchController.clear();
    setState(() {
      _allItems = List<Book>.of(widget.books);
      _query = '';
      _season = null;
      _genre = 'All';
    });
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------

  Widget _buildFilters(BuildContext context, int visibleCount) {
    final p = context.palette;
    final genres = _genres;
    final genre = genres.contains(_genre) ? _genre : 'All';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: AppTheme.inputDecoration(
              context,
              hint: 'Search title or author',
              icon: Icons.search,
              suffix: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _seasonChip(label: 'All', icon: null, season: null),
                for (final season in Season.values)
                  _seasonChip(
                    label: season.label,
                    icon: season.icon,
                    season: season,
                  ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  visibleCount == 1 ? '1 book' : '$visibleCount books',
                  style: TextStyle(color: p.coffee, fontWeight: FontWeight.w600),
                ),
              ),
              const Text('Genre: '),
              Flexible(child: DropdownButton<String>(
                isExpanded: true,
                value: genre,
                isDense: true,
                underline: const SizedBox.shrink(),
                items: [
                  for (final g in genres)
                    DropdownMenuItem(value: g, child: Text(g, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (value) => setState(() => _genre = value ?? 'All'),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _seasonChip({
    required String label,
    required IconData? icon,
    required Season? season,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: icon == null ? null : Icon(icon, size: 18),
        label: Text(label),
        selected: _season == season,
        showCheckmark: false,
        onSelected: (_) => setState(() {
          _season = season;
          _genre = 'All';
        }),
      ),
    );
  }

  Widget _cartButtonList(Book book) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) => SizedBox(
        width: 112,
        child: OutlinedButton.icon(
          onPressed: book.isAvailable ? () => cart.toggle(book) : null,
          icon: Icon(
            cart.contains(book.id)
                ? Icons.remove_shopping_cart_outlined
                : Icons.add_shopping_cart,
            size: 16,
          ),
          label: FittedBox(fit: BoxFit.scaleDown, child: Text(cart.contains(book.id) ? 'Remove' : 'Add to Cart')),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            visualDensity: VisualDensity.compact,
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<Book> books) {
    return ListView.separated(
      key: const Key('catalog_list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: books.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final book = books[index];
        return Dismissible(
          key: ValueKey(book.id),
          direction: DismissDirection.endToStart, // right to left
          background: const SwipeDeleteBackground(borderRadius: 16),
          onDismissed: (direction) => _deleteBook(book),
          child: BookListTile(
            book: book,
            onTap: () => widget.onOpenBook(book),
            trailing: _cartButtonList(book),
          ),
        );
      },
    );
  }

  Widget _buildGrid(List<Book> books) {
    return GridView.builder(
      key: const Key('catalog_grid'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: MediaQuery.sizeOf(context).width < 350 ? 180 : 240,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        // width / height of one card: 0.72 = a card taller than it is wide.
        mainAxisExtent: (300 + 60 * (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0.0, 2.0)).toDouble(),
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return Column(
          children: [
            Expanded(
              child: CatalogGridCard(
                book: book,
                onTap: () => widget.onOpenBook(book),
              ),
            ),
            Consumer<CartProvider>(
              builder: (context, cart, child) => SizedBox(
                width: double.infinity,
                height: 38,
                child: OutlinedButton.icon(
                  onPressed: book.isAvailable ? () => cart.toggle(book) : null,
                  icon: Icon(
                    cart.contains(book.id)
                        ? Icons.remove_shopping_cart_outlined
                        : Icons.add_shopping_cart,
                    size: 16,
                  ),
                  label: FittedBox(fit: BoxFit.scaleDown, child: Text(cart.contains(book.id) ? 'In Cart' : 'Add to Cart')),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// A ListView, so pull-to-refresh still works when there is nothing to show.
  Widget _buildMessage(Widget emptyState) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [const SizedBox(height: 32), emptyState],
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleBooks;
    final Widget content;
    if (_allItems.isEmpty) {
      content = _buildMessage(
        EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Catalog is Empty',
          message: 'You deleted every book.',
          actionLabel: 'Reset Catalog',
          onAction: _resetCatalog,
        ),
      );
    } else if (visible.isEmpty) {
      content = _buildMessage(
        EmptyState(
          icon: Icons.search_off,
          title: 'No books match',
          message: 'Try another season, genre or search word.',
          actionLabel: 'Clear filters',
          onAction: _clearFilters,
        ),
      );
    } else if (_isGrid) {
      content = _buildGrid(visible);
    } else {
      content = _buildList(visible);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          CartBadgeButton(onPressed: widget.onOpenCart),
          IconButton(
            tooltip: 'Reset catalog',
            icon: const Icon(Icons.restart_alt),
            onPressed: _resetCatalog,
          ),
          IconButton(
            tooltip: _isGrid ? 'Show list' : 'Show grid',
            icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
        ],
      ),
      body: ResponsiveCenter(
        maxWidth: 700,
        child: LayoutBuilder(builder: (context, constraints) => Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.65),
              child: SingleChildScrollView(child: _buildFilters(context, visible.length)),
            ),
            Expanded(
              child: ScrollConfiguration(
                // lets the mouse drag too (useful when running on web)
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                  },
                ),
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: content,
                ),
              ),
            ),
          ],
        )),
      ),
    );
  }
}
