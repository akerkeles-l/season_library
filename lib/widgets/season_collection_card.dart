import 'package:flutter/material.dart';

import '../models/season.dart';
import '../theme/app_theme.dart';
import '../theme/season_palette.dart';

/// One card of the "Seasonal Collections" section on Discover.
///
/// Every card is painted with ITS OWN season's palette (not the palette of the
/// season that is currently selected), so Winter always looks icy navy, Spring
/// sage green and so on. Tapping it opens that season's catalog.
class SeasonCollectionCard extends StatelessWidget {
  const SeasonCollectionCard({
    super.key,
    required this.season,
    required this.bookCount,
    required this.onTap,
  });

  final Season season;
  final int bookCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SeasonPalette.forSeason(season);
    final dark = Color.lerp(p.terracotta, p.espresso, 0.45)!;
    final bookLabel = bookCount == 1 ? '1 book' : '$bookCount books';

    return Semantics(
      button: true,
      label: 'Open ${season.label} collection, $bookLabel',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        // Ink paints the gradient ON the Material, so the tap ripple stays
        // visible above it (a Container's decoration would hide the ripple).
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.terracotta, dark],
            ),
          ),
          child: InkWell(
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
                        child: Icon(season.icon, size: 22, color: p.cream),
                      ),
                      Icon(Icons.arrow_forward, size: 18, color: p.beige),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    season.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.serif(size: 20, color: p.cream),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    season.tagline,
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
