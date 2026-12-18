import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/api_book.dart';
import '../providers/cart_provider.dart';
import '../services/bookstore_api_service.dart';
import '../theme/season_palette.dart';
import '../widgets/api_book_card.dart';
import '../widgets/cart_badge_button.dart';
import 'cart_screen.dart';

/// Details of one book from Open Library.
///
/// The data of the list is shown at once. If the list had no author or
/// publisher object, two small extra requests (/authors/{id}, /publishers/{id})
/// try to load them. If they fail, "Author #18" simply stays on the screen.
class ApiBookDetailsScreen extends StatefulWidget {
  const ApiBookDetailsScreen({
    super.key,
    required this.book,
    required this.heroTag,
    this.service,
  });

  final ApiBook book;

  /// The same tag as the card the user tapped (Hero animation).
  final String heroTag;

  /// Tests give a fake HTTP client through this service. The app uses the real one.
  final BookstoreApiService? service;

  @override
  State<ApiBookDetailsScreen> createState() => _ApiBookDetailsScreenState();
}

class _ApiBookDetailsScreenState extends State<ApiBookDetailsScreen> {
  late ApiBook _book = widget.book;
  late final BookstoreApiService _service = widget.service ?? BookstoreApiService();

  @override
  void dispose() {
    if (widget.service == null) _service.close();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadMissingInfo();
  }

  Future<void> _loadMissingInfo() async {
    final service = _service;
    final authorId = _book.authorId;
    final publisherId = _book.publisherId;

    if (_book.author == null && authorId != null) {
      try {
        final author = await service.fetchAuthor(authorId);
        if (!mounted) return;
        setState(() => _book = _book.copyWith(author: author));
      } on ApiLoadException {
        // optional data: keep "Author #id"
      }
    }
    if (_book.publisher == null && publisherId != null) {
      try {
        final publisher = await service.fetchPublisher(publisherId);
        if (!mounted) return;
        setState(() => _book = _book.copyWith(publisher: publisher));
      } on ApiLoadException {
        // optional data: keep "Publisher #id"
      }
    }
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartScreen()),
    );
  }

  /// Share the book's facts and stable app link when the API supplies a work key.
  String get _shareText {
    final lines = [
      _book.title,
      'by ${_book.authorName}',
      if (_book.isbn.isNotEmpty) 'ISBN: ${_book.isbn}',
      '${_book.genreLabel} · ${_book.formatLabel}',
      if (_book.deepLinkId != null) 'narxoz://library/book/${_book.deepLinkId}',
    ];
    return lines.join('\n');
  }

  void _showShareSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(child: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Share this book', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SelectableText(_shareText),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: _shareText));
                  if (!sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Book info copied')),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copy'),
              ),
            ),
          ],
        ),
      ))),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: p.terracotta),
          const SizedBox(width: 12),
          SizedBox(
            width: 92,
            child: Text(label, style: TextStyle(color: p.coffee)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final inCart = context.watch<CartProvider>().contains(_book.cartId);
    final publisher = _book.publisherName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book details'),
        actions: [
          IconButton(
            tooltip: 'Share book',
            icon: const Icon(Icons.share_outlined),
            onPressed: _showShareSheet,
          ),
          CartBadgeButton(onPressed: _openCart),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: SizedBox(
                width: 150,
                height: 220,
                child: Hero(
                  tag: widget.heroTag,
                  child: GeneratedApiCover(book: _book, fontSize: 16, borderRadius: 12),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: p.beige,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(_book.genreLabel),
            ),
            const SizedBox(height: 12),
            Text(_book.title, style: textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'by ${_book.authorName}',
              style: textTheme.titleMedium?.copyWith(color: p.coffee),
            ),
            const SizedBox(height: 16),
            _infoRow(Icons.person_outline, 'Author', _book.authorName),
            if (publisher != null)
              _infoRow(Icons.business_outlined, 'Publisher', publisher),
            _infoRow(Icons.category_outlined, 'Genre', _book.genreLabel),
            _infoRow(Icons.menu_book_outlined, 'Format', _book.formatLabel),
            _infoRow(Icons.description_outlined, 'Pages', _book.pagesLabel),
            _infoRow(Icons.event_outlined, 'Published', _book.publishedLabel),
            _infoRow(Icons.qr_code_2, 'ISBN', _book.isbn.isEmpty ? 'Unknown' : _book.isbn),
            const SizedBox(height: 12),
            Text(
              'Book information provided by Open Library. Some metadata, such as '
              'page count, publisher and price, may be unavailable.',
              style: TextStyle(fontSize: 12, color: p.coffee, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
          decoration: BoxDecoration(
            color: p.creamLight,
            border: Border(top: BorderSide(color: p.beige)),
          ),
          child: Row(
            children: [
              Flexible(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_book.priceLabel, style: textTheme.titleLarge),
                  Text('Catalogue information', style: TextStyle(fontSize: 11, color: p.coffee)),
                ],
              )),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  key: const Key('details_cart_button'),
                  onPressed: _book.listPrice <= 0
                      ? null
                      : () => context.read<CartProvider>().toggle(_book.toCartBook()),
                  icon: Icon(
                    inCart
                        ? Icons.remove_shopping_cart_outlined
                        : Icons.add_shopping_cart,
                  ),
                  label: Text(_book.listPrice <= 0
                      ? 'Price unavailable'
                      : (inCart ? 'Remove from Cart' : 'Add to Cart')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
