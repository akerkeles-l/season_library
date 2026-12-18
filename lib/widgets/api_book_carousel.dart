
import 'package:flutter/material.dart';

import '../models/api_book.dart';
import '../theme/season_palette.dart';
import 'api_book_card.dart';

/// Swipeable carousel of DIFFERENT API books (PageView.builder).
///
/// * Every page is another book, so swiping really changes the book.
/// * No cover images are needed: each page is a card with the book's data.
/// * The counter ("2 / 5") and the dots follow the current page.
/// * Tapping a page calls [onOpenBook] (the screen opens Book Details).
class ApiBookCarousel extends StatefulWidget {
  const ApiBookCarousel({
    super.key,
    required this.books,
    required this.onOpenBook,
    required this.heroPrefix,
  });

  final List<ApiBook> books;
  final void Function(ApiBook book, String heroTag) onOpenBook;
  final String heroPrefix;

  @override
  State<ApiBookCarousel> createState() => _ApiBookCarouselState();
}

class _ApiBookCarouselState extends State<ApiBookCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.9);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final books = widget.books;
    if (books.isEmpty) return const SizedBox.shrink();

    final current = _index >= books.length ? books.length - 1 : _index;

    return Column(
      children: [
        SizedBox(
          height: 200 +
              (MediaQuery.textScalerOf(context).scale(1) - 1)
                      .clamp(0.0, 2.0)
                      .toDouble() *
                  100,
          child: PageView.builder(
            key: const Key('api_carousel'),
            controller: _controller,
            itemCount: books.length,
            onPageChanged: (value) => setState(() => _index = value),
            itemBuilder: (context, index) {
              final book = books[index];
              final tag = '${widget.heroPrefix}${book.id}';
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _CarouselCard(
                  book: book,
                  heroTag: tag,
                  onTap: () => widget.onOpenBook(book, tag),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${current + 1} / ${books.length}',
              key: const Key('carousel_counter'),
              style: TextStyle(color: p.coffee, fontSize: 12),
            ),
            const SizedBox(width: 12),
            for (var i = 0; i < books.length; i++)
              AnimatedContainer(
                key: Key('carousel_dot_$i'),
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: current == i ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: current == i ? p.terracotta : p.beige,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CarouselCard extends StatelessWidget {
  const _CarouselCard({
    required this.book,
    required this.heroTag,
    required this.onTap,
  });

  final ApiBook book;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: p.creamLight,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.beige),
          ),
          child: Row(
            children: [
              SizedBox(
                width: MediaQuery.sizeOf(context).width < 360 ? 68 : 96,
                child: Hero(
                  tag: heroTag,
                  child: GeneratedApiCover(book: book, fontSize: 12),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      book.genreLabel.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        color: p.terracotta,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.coffee),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.formatLabel} · ${book.pagesLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.coffee, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            book.priceLabel,
                            style: textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ApiCartButton(book: book),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
