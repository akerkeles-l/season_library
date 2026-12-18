import 'package:flutter/material.dart';

import '../models/book.dart';
import '../models/reading_status.dart';
import '../models/season.dart';
import '../theme/season_palette.dart';
import '../widgets/book_list_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_center.dart';
import '../widgets/section_header.dart';
import '../widgets/swipe_delete_background.dart';

enum _ShelfFilter { saved, wantToRead, reading, finished, cart }

/// Actions in the little "..." menu on each shelf card.
enum _ShelfMenu { wantToRead, reading, finished, clear, toggleSaved }

/// My Shelf tab: saved books, reading lists (by status) and the demo cart.
///
/// Lab 8: a book can also be removed by swiping it from right to left
/// (Dismissible), with an UNDO action in a SnackBar. The "..." menu still works.
class ShelfScreen extends StatefulWidget {
  const ShelfScreen({
    super.key,
    required this.books,
    required this.favoriteIds,
    required this.statuses,
    required this.cartIds,
    required this.showPrices,
    required this.onOpenBook,
    required this.onToggleFavorite,
    required this.onSetStatus,
    required this.onToggleCart,
    required this.onBrowseBooks,
  });

  final List<Book> books;
  final Set<String> favoriteIds;
  final Map<String, ReadingStatus> statuses;
  final Set<String> cartIds;
  final bool showPrices;
  final ValueChanged<Book> onOpenBook;
  final ValueChanged<String> onToggleFavorite;
  final void Function(String bookId, ReadingStatus? status) onSetStatus;
  final ValueChanged<String> onToggleCart;

  /// "Browse Books" button of the empty state: switches to the Discover tab.
  final VoidCallback onBrowseBooks;

  @override
  State<ShelfScreen> createState() => _ShelfScreenState();
}

class _ShelfScreenState extends State<ShelfScreen> {
  _ShelfFilter _filter = _ShelfFilter.saved;

  List<Book> _booksFor(_ShelfFilter filter) {
    switch (filter) {
      case _ShelfFilter.saved:
        return widget.books.where((b) => widget.favoriteIds.contains(b.id)).toList();
      case _ShelfFilter.wantToRead:
        return _byStatus(ReadingStatus.wantToRead);
      case _ShelfFilter.reading:
        return _byStatus(ReadingStatus.reading);
      case _ShelfFilter.finished:
        return _byStatus(ReadingStatus.finished);
      case _ShelfFilter.cart:
        return widget.books.where((b) => widget.cartIds.contains(b.id)).toList();
    }
  }

  List<Book> _byStatus(ReadingStatus status) =>
      widget.books.where((b) => widget.statuses[b.id] == status).toList();

  String _labelFor(_ShelfFilter filter) {
    switch (filter) {
      case _ShelfFilter.saved:
        return 'Saved';
      case _ShelfFilter.wantToRead:
        return 'Want to Read';
      case _ShelfFilter.reading:
        return 'Currently Reading';
      case _ShelfFilter.finished:
        return 'Finished';
      case _ShelfFilter.cart:
        return 'Cart';
    }
  }

  String _emptyMessageFor(_ShelfFilter filter) {
    switch (filter) {
      case _ShelfFilter.saved:
        return 'Tap the heart on any book to save it here.';
      case _ShelfFilter.cart:
        return 'Add a book to your cart from its details page.';
      default:
        return 'Open a book and choose a reading status to fill this list.';
    }
  }

  void _onMenuSelected(Book book, _ShelfMenu action) {
    switch (action) {
      case _ShelfMenu.wantToRead:
        widget.onSetStatus(book.id, ReadingStatus.wantToRead);
      case _ShelfMenu.reading:
        widget.onSetStatus(book.id, ReadingStatus.reading);
      case _ShelfMenu.finished:
        widget.onSetStatus(book.id, ReadingStatus.finished);
      case _ShelfMenu.clear:
        widget.onSetStatus(book.id, null);
      case _ShelfMenu.toggleSaved:
        // Adds or removes the book from Saved; the list updates immediately.
        widget.onToggleFavorite(book.id);
    }
  }

  // ------------------------------------------------------------------
  // Lab 8: swipe to delete + UNDO
  // ------------------------------------------------------------------

  /// Called by Dismissible.onDismissed. The data MUST change in this same call
  /// (here: in AppShell, through the callbacks), otherwise Flutter complains
  /// that a dismissed Dismissible is still in the tree.
  ///
  /// The swipe removes the book from the list that is currently shown:
  ///   Saved view                    -> the book is un-saved ("Remove from Saved")
  ///   Want to Read / Reading / Finished -> its reading status is cleared
  /// Only this shelf data changes (the favorites set / the statuses map). The
  /// seasonal catalogs read the master book list, so they are never affected.
  void _swipeRemove(Book book) {
    final filter = _filter;
    final previousStatus = widget.statuses[book.id];

    if (filter == _ShelfFilter.saved) {
      widget.onToggleFavorite(book.id);
    } else {
      widget.onSetStatus(book.id, null);
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Book removed from My Shelf'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'UNDO',
            textColor: context.palette.caramel,
            onPressed: () => _undoRemove(book, filter, previousStatus),
          ),
        ),
      );
  }

  /// Puts the book back. Every shelf list is built by filtering the master
  /// book list, so the restored book returns to exactly the position it had.
  void _undoRemove(Book book, _ShelfFilter filter, ReadingStatus? previousStatus) {
    if (filter == _ShelfFilter.saved) {
      // Guard: only save it if it is not saved again already (toggle would remove it).
      if (!widget.favoriteIds.contains(book.id)) {
        widget.onToggleFavorite(book.id);
      }
    } else if (previousStatus != null) {
      widget.onSetStatus(book.id, previousStatus);
    }
  }

  /// Wraps a shelf tile in Dismissible (right-to-left only).
  Widget _dismissible(Book book, Widget child) {
    return Dismissible(
      // Mandatory and unique: tells Flutter WHICH book was swiped away.
      key: ValueKey(book.id),
      direction: DismissDirection.endToStart,
      background: const SwipeDeleteBackground(borderRadius: 16),
      onDismissed: (_) => _swipeRemove(book),
      child: child,
    );
  }

  Widget _statusMenu(Book book) {
    return PopupMenuButton<_ShelfMenu>(
      tooltip: 'Status and favorites',
      icon: Icon(Icons.more_vert, color: context.palette.coffee),
      onSelected: (action) => _onMenuSelected(book, action),
      itemBuilder: (context) => [
        const PopupMenuItem(value: _ShelfMenu.wantToRead, child: Text('Mark as Want to Read')),
        const PopupMenuItem(value: _ShelfMenu.reading, child: Text('Mark as Currently Reading')),
        const PopupMenuItem(value: _ShelfMenu.finished, child: Text('Mark as Finished')),
        const PopupMenuItem(value: _ShelfMenu.clear, child: Text('Clear status')),
        PopupMenuItem(
          value: _ShelfMenu.toggleSaved,
          child: Text(
            widget.favoriteIds.contains(book.id)
                ? 'Remove from Saved'
                : 'Save to favorites',
          ),
        ),
      ],
    );
  }

  Widget _statusChip(Book book) {
    final status = widget.statuses[book.id];
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        _smallChip(
          icon: status?.icon ?? Icons.bookmark_border,
          text: status?.label ?? 'No status yet',
          highlighted: status != null,
        ),
        if (widget.favoriteIds.contains(book.id))
          _smallChip(icon: Icons.favorite, text: 'Saved', highlighted: false),
        _smallChip(
          icon: book.season.icon,
          text: book.season.label,
          highlighted: false,
        ),
      ],
    );
  }

  Widget _smallChip({
    required IconData icon,
    required String text,
    required bool highlighted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: highlighted ? context.palette.caramel.withValues(alpha: 0.35) : context.palette.beige,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.palette.espresso),
          const SizedBox(width: 4),
          Flexible(child: Text(
            text,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final shown = _booksFor(_filter);
    final isCart = _filter == _ShelfFilter.cart;
    final cartTotal = shown.fold<double>(0, (sum, b) => sum + b.price);

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text('My Shelf', style: textTheme.headlineMedium),
              Text(
                'Your saved books and reading progress',
                style: textTheme.bodyMedium?.copyWith(color: context.palette.coffee),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final filter in _ShelfFilter.values)
                    ChoiceChip(
                      label: Text('${_labelFor(filter)} (${_booksFor(filter).length})'),
                      selected: filter == _filter,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                ],
              ),
              if (isCart && shown.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.palette.beige,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          color: context.palette.terracotta),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${shown.length} item(s) · total \$${cartTotal.toStringAsFixed(2)}\n'
                          'Demo cart: no real checkout or payment.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              SectionHeader(title: _labelFor(_filter)),
              if (shown.isEmpty && _filter == _ShelfFilter.saved)
                // Lab 8: the empty state of the Saved list invites the reader
                // to go back to Discover and explore the seasonal collections.
                EmptyState(
                  icon: Icons.bookmarks_outlined,
                  title: 'Your shelf is waiting!',
                  message: "You haven't saved any books yet. Explore our "
                      'seasonal collections and find your next favorite read.',
                  actionLabel: 'Browse Books',
                  onAction: widget.onBrowseBooks,
                )
              else if (shown.isEmpty)
                EmptyState(
                  icon: isCart ? Icons.shopping_cart_outlined : Icons.bookmarks_outlined,
                  title: 'Nothing here yet',
                  message: _emptyMessageFor(_filter),
                )
              else
                AdaptiveList(
                  children: [
                    for (final book in shown)
                      isCart
                          ? BookListTile(
                              book: book,
                              onTap: () => widget.onOpenBook(book),
                              showPrice: widget.showPrices,
                              trailing: IconButton(
                                tooltip: 'Remove from cart',
                                icon: Icon(Icons.delete_outline,
                                    color: context.palette.terracotta),
                                onPressed: () => widget.onToggleCart(book.id),
                              ),
                            )
                          : _dismissible(
                              book,
                              BookListTile(
                                book: book,
                                onTap: () => widget.onOpenBook(book),
                                showPrice: widget.showPrices,
                                footer: _statusChip(book),
                                trailing: _statusMenu(book),
                              ),
                            ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
