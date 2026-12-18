import 'package:flutter/material.dart';

import '../models/mood.dart';
import '../theme/season_palette.dart';
import '../theme/app_theme.dart';

/// A tappable mood tile for the horizontal "Pick a mood" list.
/// The parent decides its size (a SizedBox); the content scales down if the
/// user's text size is large, so it never overflows.
class MoodCard extends StatelessWidget {
  const MoodCard({
    super.key,
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  final Mood mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: mood.color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? context.palette.caramel : Colors.transparent,
              width: 3,
            ),
          ),
          // FittedBox shrinks the content (instead of overflowing) when space is tight.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 116,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(mood.icon, color: context.palette.cream, size: 26),
                      if (selected)
                        Icon(Icons.check_circle,
                            color: context.palette.caramel, size: 20),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    mood.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.serif(
                      size: 16,
                      color: context.palette.cream,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mood.tagline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.palette.beige,
                      fontSize: 12,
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
