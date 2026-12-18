import 'package:flutter/material.dart';

import '../models/season.dart';
import '../theme/season_palette.dart';

/// Four compact season buttons: Autumn, Winter, Spring, Summer.
/// The selected one is filled with the accent colour; the others show their
/// own season's accent colour on the icon, so each season has a subtle identity.
class SeasonSelector extends StatelessWidget {
  const SeasonSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Season selected;
  final ValueChanged<Season> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final season in Season.values) ...[
          Expanded(
            child: _SeasonButton(
              season: season,
              isSelected: season == selected,
              onTap: () => onSelected(season),
            ),
          ),
          if (season != Season.values.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _SeasonButton extends StatelessWidget {
  const _SeasonButton({
    required this.season,
    required this.isSelected,
    required this.onTap,
  });

  final Season season;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ownAccent = SeasonPalette.forSeason(season).terracotta;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${season.label} collection',
      excludeSemantics: true,
      child: Material(
        color: isSelected ? p.terracotta : p.creamLight,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? p.terracotta : p.beige,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  season.icon,
                  size: 22,
                  color: isSelected ? p.cream : ownAccent,
                ),
                const SizedBox(height: 4),
                // FittedBox shrinks the label instead of overflowing on very narrow phones.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    season.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? p.cream : p.espresso,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
