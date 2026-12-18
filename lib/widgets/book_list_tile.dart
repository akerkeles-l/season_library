import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/season_palette.dart';
import 'book_cover.dart';

/// A horizontal card: small cover on the left, details on the right.
/// Used for popular books, search results and the shelf.
class BookListTile extends StatelessWidget {
  const BookListTile({
    super.key,
    required this.book,
    required this.onTap,
    this.showPrice = true,
    this.trailing,
    this.footer,
  });

  final Book book;
  final VoidCallback onTap;

  /// The Profile setting "Show prices" turns the price off in lists.
  final bool showPrice;

  /// Widget shown at the far right (favorite button, menu, ...).
  final Widget? trailing;

  /// Optional extra row under the details (e.g. a reading-status chip).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: context.palette.creamLight,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.palette.beige),
          ),
          child: LayoutBuilder(builder: (context, constraints) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 72, height: 104, child: BookCover(book: book)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: context.palette.coffee),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (book.hasRating) ...[
                          Icon(Icons.star_rounded,
                              size: 16, color: context.palette.caramel),
                          Text(
                            '${book.rating.toStringAsFixed(1)} (${book.ratingCountLabel})',
                            style: textTheme.bodySmall,
                          ),
                        ],
                        if (book.language.isNotEmpty)
                          Text(
                            book.language,
                            style: textTheme.bodySmall
                                ?.copyWith(color: context.palette.coffee),
                          ),
                        Text(
                          book.genre,
                          style: textTheme.bodySmall
                              ?.copyWith(color: context.palette.coffee),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (showPrice)
                          Text(
                            book.priceLabel,
                            style: textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        Text(
                          book.isAvailable ? 'In stock' : 'Unavailable',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: book.isAvailable
                                ? context.palette.olive
                                : context.palette.terracotta,
                          ),
                        ),
                      ],
                    ),
                    if (trailing != null && constraints.maxWidth < 320) ...[
                      const SizedBox(height: 4),
                      Align(alignment: Alignment.centerLeft, child: trailing!),
                    ],
                    if (footer != null) ...[
                      const SizedBox(height: 8),
                      footer!,
                    ],
                  ],
                ),
              ),
              if (trailing != null && constraints.maxWidth >= 320) trailing!,
            ],
          )),
        ),
      ),
    );
  }
}
