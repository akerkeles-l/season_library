import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/season_palette.dart';

/// The fifth card of "Seasonal Collections": All Books.
///
/// It is built exactly like [SeasonCollectionCard] (gradient, round icon,
/// serif title, tagline, count badge, arrow) so it looks like part of the same
/// family. It uses the colours of the CURRENT theme (coffee -> espresso), a
/// warm library brown, because it belongs to no single season.
class AllBooksCollectionCard extends StatelessWidget {
  const AllBooksCollectionCard({
    super.key,
    required this.bookCount,
    required this.onTap,
  });

  final int bookCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bookLabel = bookCount == 1 ? '1 book' : '$bookCount books';

    return Semantics(
      button: true,
      label: 'Open All Books, $bookLabel',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.coffee, p.espresso],
            ),
          ),
          child: InkWell(
            key: const Key('all_books_card'),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: p.cream.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.collections_bookmark_outlined,
                            size: 22, color: p.cream),
                      ),
                      Icon(Icons.arrow_forward, size: 18, color: p.beige),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'All Books',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.serif(size: 20, color: p.cream),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'The whole library, every season',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: p.beige),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.cream.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      bookLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.cream,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
