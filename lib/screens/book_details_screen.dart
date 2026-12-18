import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/shelf_provider.dart';

import '../models/book.dart';
import '../models/reading_status.dart';
import '../theme/season_palette.dart';
import '../theme/app_theme.dart';
import '../widgets/book_cover.dart';
import '../widgets/rating_stars.dart';

/// Adaptive Item Detail screen (Lab 5).
///
/// * Narrow screens (phones): one scrolling column - hero cover on top.
/// * Wide screens (tablet/browser, >= 720 px): two columns - cover on the left,
///   scrolling details on the right. Chosen with LayoutBuilder.
/// * A Stack overlays badges on the cover and buttons on the hero.
/// * A sticky bottom bar holds the Add to Cart button inside an Expanded.
class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({
    super.key,
    required this.book,
    required this.initialFavorite,
    required this.initialStatus,
    required this.initialInCart,
    required this.onToggleFavorite,
    required this.onStatusChanged,
    required this.onToggleCart,
  });

  final Book book;
  final bool initialFavorite;
  final ReadingStatus? initialStatus;
  final bool initialInCart;
  final VoidCallback onToggleFavorite;
  final ValueChanged<ReadingStatus?> onStatusChanged;
  final VoidCallback onToggleCart;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  // Local copies so this screen updates instantly; the callbacks keep the
  // parent (AppShell) in sync so the Shelf tab shows the same data.
  late bool _isFavorite;
  late ReadingStatus? _status;
  late bool _inCart;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.initialFavorite;
    _status = widget.initialStatus;
    _inCart = widget.initialInCart;
  }

  void _toggleFavorite() {
    final current = context.read<ShelfProvider?>()?.favorites.contains(widget.book.id) ?? _isFavorite;
    setState(() => _isFavorite = !current);
    widget.onToggleFavorite();
    _showMessage(_isFavorite ? 'Saved to My Shelf' : 'Removed from My Shelf');
  }

  void _toggleCart() {
    final current = context.read<CartProvider?>()?.contains(widget.book.id) ?? _inCart;
    setState(() => _inCart = !current);
    widget.onToggleCart();
    _showMessage(
      _inCart
          ? '"${widget.book.title}" added to your cart'
          : 'Removed from your cart',
    );
  }

  void _chooseStatus(ReadingStatus status) {
    // Tapping the selected chip again clears the status.
    final shelf = context.read<ShelfProvider?>();
    final current = shelf == null ? _status : shelf.statuses[widget.book.id];
    final newStatus = current == status ? null : status;
    setState(() => _status = newStatus);
    widget.onStatusChanged(newStatus);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    context.watch<CartProvider?>();
    context.watch<ShelfProvider?>();
    return Scaffold(
      // Standard AppBar: because this screen was opened with Navigator.push,
      // Flutter adds the back arrow automatically. A second, labelled Back
      // button sits on the cover (see _buildBackButton).
      appBar: AppBar(
        title: const Text('Book details'),
        actions: [
          IconButton(
            tooltip: 'Copy book link',
            icon: const Icon(Icons.link),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(
                  text: 'narxoz://library/book/${widget.book.id}'));
              if (mounted) _showMessage('Book link copied');
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: 380, child: _buildHero()),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: _buildDetails(context),
                  ),
                ),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 400, child: _buildHero()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: _buildDetails(context),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  // ---------------------------------------------------------------
  // Hero: coloured backdrop + the cover + overlay buttons (Stack).
  // ---------------------------------------------------------------
  Widget _buildHero() {
    final book = widget.book;
    final favorite = context.read<ShelfProvider?>()?.favorites.contains(book.id) ?? _isFavorite;
    return Stack(
      children: [
        // Backdrop gradient fills the whole hero.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(book.coverColor, context.palette.espresso, 0.55)!,
                  book.coverColor,
                ],
              ),
            ),
          ),
        ),
        // The cover, with its own Stack for ribbon + rating overlay.
        Center(
          child: Padding(
            // Extra bottom space keeps the "Available" pill clear of the cover.
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 56),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200, maxHeight: 300),
              child: AspectRatio(
                aspectRatio: 2 / 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: _buildCoverWithOverlay(),
                ),
              ),
            ),
          ),
        ),
        // In-body Back button (top-left): Navigator.pop returns to the
        // previous screen with its state intact.
        Positioned(
          top: 0,
          left: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: _buildBackButton(),
            ),
          ),
        ),
        // Favorite button (top-right).
        Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: _roundOverlayButton(
                icon: favorite ? Icons.favorite : Icons.favorite_border,
                tooltip: favorite ? 'Remove from shelf' : 'Save to shelf',
                onPressed: _toggleFavorite,
              ),
            ),
          ),
        ),
        // Availability pill (bottom-center) overlaid on the hero.
        Positioned(
          left: 0,
          right: 0,
          bottom: 14,
          child: Center(
            child: _pill(
              icon: book.isAvailable ? Icons.check_circle : Icons.remove_circle,
              text: book.isAvailable ? 'Available now' : 'Currently unavailable',
              background: book.isAvailable ? context.palette.olive : context.palette.terracotta,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCoverWithOverlay() {
    final book = widget.book;
    final ribbon = book.isFeatured ? 'Featured' : (book.isPopular ? 'Popular' : null);
    return Stack(
      children: [
        Positioned.fill(child: BookCover(book: book, borderRadius: 14)),
        if (ribbon != null)
          Positioned(
            top: 10,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: context.palette.caramel,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                ribbon,
                style: TextStyle(
                  color: context.palette.espresso,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 18, 10, 8),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.language, color: context.palette.beige, size: 18),
                const SizedBox(width: 4),
                Text(
                  book.language.isEmpty ? book.genre : book.language,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackButton() {
    return Material(
      color: context.palette.cream.withValues(alpha: 0.92),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => Navigator.of(context).pop(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back, size: 18, color: context.palette.terracotta),
              const SizedBox(width: 6),
              Text(
                'Back',
                style: TextStyle(
                  color: context.palette.espresso,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roundOverlayButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: context.palette.cream.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: context.palette.terracotta),
      ),
    );
  }

  Widget _pill({
    required IconData icon,
    required String text,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: context.palette.cream),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: context.palette.cream,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // Details: title, rating, facts, tags, status, synopsis, reviews.
  // ---------------------------------------------------------------
  Widget _buildDetails(BuildContext context) {
    final book = widget.book;
    final textTheme = Theme.of(context).textTheme;
    final shelf = context.read<ShelfProvider?>();
    final selectedStatus = shelf == null ? _status : shelf.statuses[book.id];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(book.title, style: textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'by ${book.author}',
          style: textTheme.titleMedium?.copyWith(
            color: context.palette.coffee,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        // Ratings only appear when we really have one (never invented).
        if (book.hasRating) ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RatingStars(rating: book.rating),
              Text(
                '${book.rating.toStringAsFixed(1)} · ${book.ratingCountLabel} ratings',
                style: textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _factTile(Icons.sell_outlined, 'Demo price', book.priceLabel),
            if (book.language.isNotEmpty)
              _factTile(Icons.language, 'Language', book.language),
            if (book.pages > 0)
              _factTile(Icons.menu_book_outlined, 'Pages', '${book.pages}'),
            _factTile(Icons.category_outlined, 'Category', book.genre),
            _factTile(
              book.isAvailable ? Icons.inventory_2_outlined : Icons.block,
              'Availability',
              book.isAvailable ? 'In stock' : 'Unavailable',
            ),
          ],
        ),
        if (book.tags.isNotEmpty) ...[
          _sectionTitle(context, 'Tags'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in book.tags)
                Chip(
                  label: Text(tag),
                  avatar: const Icon(Icons.local_offer_outlined, size: 16),
                ),
            ],
          ),
        ],
        _sectionTitle(context, 'Reading status'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in ReadingStatus.values)
              ChoiceChip(
                avatar: Icon(status.icon, size: 18),
                label: Text(status.label),
                selected: selectedStatus == status,
                showCheckmark: false,
                onSelected: (_) => _chooseStatus(status),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Tap a status to add this book to your shelf; tap again to clear it.',
            style: textTheme.bodySmall?.copyWith(color: context.palette.coffee),
          ),
        ),
        _sectionTitle(context, 'Synopsis'),
        Text(book.synopsis, style: textTheme.bodyLarge?.copyWith(height: 1.5)),
        if (book.reviews.isNotEmpty) ...[
          _sectionTitle(context, 'Reader reviews'),
          for (final review in book.reviews) _reviewCard(context, review),
        ],
        const SizedBox(height: 8),
        Text(
          'The price is a demo price: there is no real checkout in this project.',
          style: textTheme.bodySmall?.copyWith(
            color: context.palette.coffee,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _factTile(IconData icon, String label, String value) {
    return Container(
      constraints: const BoxConstraints(minWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.palette.creamLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.palette.beige),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: context.palette.terracotta),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: context.palette.coffee),
                ),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewCard(BuildContext context, Review review) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.palette.creamLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.palette.beige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: context.palette.caramel,
                child: Text(
                  review.reader[0],
                  style: TextStyle(
                    color: context.palette.espresso,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.reader,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              RatingStars(rating: review.stars.toDouble(), size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.comment, style: const TextStyle(height: 1.4)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // Sticky bottom action bar (Lab 5): the Add to Cart button is wrapped in
  // Expanded so it takes all the width the favorite button and price leave.
  // ---------------------------------------------------------------
  Widget _buildBottomBar(BuildContext context) {
    final book = widget.book;
    final inCart = context.read<CartProvider?>()?.contains(book.id) ?? _inCart;
    final favorite = context.read<ShelfProvider?>()?.favorites.contains(book.id) ?? _isFavorite;
    return Material(
      elevation: 12,
      color: context.palette.creamLight,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              IconButton.outlined(
                tooltip: favorite ? 'Remove from shelf' : 'Save to shelf',
                onPressed: _toggleFavorite,
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: context.palette.terracotta,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Price',
                    style: TextStyle(fontSize: 11, color: context.palette.coffee),
                  ),
                  Text(
                    book.priceLabel,
                    style: AppTheme.serif(size: 20),
                  ),
                ],
              )),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: book.isAvailable ? _toggleCart : null,
                  icon: Icon(
                    inCart
                        ? Icons.remove_shopping_cart_outlined
                        : Icons.shopping_cart_outlined,
                  ),
                  label: Text(
                    !book.isAvailable
                        ? 'Unavailable'
                        : (inCart ? 'Remove from Cart' : 'Add to Cart'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
