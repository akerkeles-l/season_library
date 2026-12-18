import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/season_palette.dart';
import 'book_cover.dart';
import 'rating_label.dart';

/// One card of the seasonal catalog's Grid view: large cover, title, author,
/// rating and price.
///
/// The grid uses childAspectRatio 0.72 (width / height), so each card is a bit
/// taller than wide. The cover (the existing BookCover widget, with its image
/// fallback) takes ALL the height that is left after the text (Expanded), which
/// is why the card cannot overflow vertically. The text scale is capped at 1.3
/// so very large system fonts cannot squeeze the cover to nothing.
class CatalogGridCard extends StatelessWidget {
  const CatalogGridCard({super.key, required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final media = MediaQuery.of(context);

    return MediaQuery(
      data: media.copyWith(textScaler: media.textScaler.clamp(maxScaleFactor: 1.3)),
      child: Card(
        margin: EdgeInsets.zero,
        color: p.creamLight,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.beige),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SizedBox.expand(
                  child: BookCover(book: book, borderRadius: 0),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: p.coffee),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (book.hasRating) RatingLabel(rating: book.rating),
                        const Spacer(),
                        Text(
                          book.priceLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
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
