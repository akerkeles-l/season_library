import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Shows a book cover that fills the space its parent gives it.
///
/// * If the book has an `imageAsset`, we try to load it.
/// * If there is no image, or loading fails (`errorBuilder`), we draw a
///   generated cover (colour, spine, title, author) instead.
/// So the UI never shows a broken-image icon.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.borderRadius = 12});

  final Book book;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final asset = book.imageAsset;
    final externalUrl = book.externalImageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: externalUrl != null && externalUrl.isNotEmpty
          ? Image.network(
              externalUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) => _GeneratedCover(book: book),
            )
          : asset == null
          ? _GeneratedCover(book: book)
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) =>
                  _GeneratedCover(book: book),
            ),
    );
  }
}

class _GeneratedCover extends StatelessWidget {
  const _GeneratedCover({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final dark = Color.lerp(book.coverColor, AppColors.espresso, 0.4)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [book.coverColor, dark],
        ),
      ),
      // LayoutBuilder lets the cover scale its text to the size it is given,
      // which prevents overflow in both small tiles and the big hero cover.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final titleSize = (w * 0.115).clamp(9.0, 22.0).toDouble();
          final showIcon = h > 120;
          final showAuthor = h > 80;
          final titleLines = h > 160 ? 5 : (h > 100 ? 4 : 3);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The "spine" of the book.
              Container(
                width: (w * 0.07).clamp(4.0, 14.0).toDouble(),
                color: book.accentColor,
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all((w * 0.08).clamp(4.0, 16.0).toDouble()),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (showIcon) ...[
                        Icon(
                          Icons.auto_stories_outlined,
                          size: (w * 0.2).clamp(16.0, 36.0).toDouble(),
                          color: book.accentColor,
                        ),
                        const SizedBox(height: 8),
                      ],
                      Flexible(
                        child: Text(
                          book.title,
                          textAlign: TextAlign.center,
                          maxLines: titleLines,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.serif(
                            size: titleSize,
                            color: AppColors.cream,
                            height: 1.2,
                          ),
                        ),
                      ),
                      if (showAuthor) ...[
                        const SizedBox(height: 6),
                        Text(
                          book.author,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: (titleSize * 0.8).clamp(8.0, 16.0).toDouble(),
                            color: book.accentColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
