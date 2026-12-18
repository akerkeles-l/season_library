import 'package:flutter/material.dart';

/// The four seasonal collections of Autumn Pages.
/// Autumn is the default and keeps the original, approved look.
enum Season { autumn, winter, spring, summer }

/// Text and icon for each season. Colours live in theme/season_palette.dart,
/// so this model stays free of styling decisions.
extension SeasonInfo on Season {
  String get label => switch (this) {
        Season.autumn => 'Autumn',
        Season.winter => 'Winter',
        Season.spring => 'Spring',
        Season.summer => 'Summer',
      };

  /// "Autumn Collection", "Winter Collection", ...
  String get title => '$label Collection';

  String get tagline => switch (this) {
        Season.autumn => 'Cozy, Mysterious & Thought-Provoking',
        Season.winter => 'Cozy, Emotional & Magical',
        Season.spring => 'Romantic, Hopeful & Beautiful',
        Season.summer => 'Adventures, Romance & Freedom',
      };

  /// The literary niche of the collection, shown as small tags.
  List<String> get niche => switch (this) {
        Season.autumn => ['Dark academia', 'Mystery', 'Classics'],
        Season.winter => ['Nostalgia', 'Emotional', 'Magical'],
        Season.spring => ['Romance', 'Hope', 'Self-discovery'],
        Season.summer => ['Adventure', 'Travel', 'Summer romance'],
      };

  /// Short seasonal introduction (the quote from the project brief).
  String get intro => switch (this) {
        Season.autumn =>
          'For rainy afternoons, warm tea, dark academia, deep thoughts and '
              'beautiful storytelling.',
        Season.winter =>
          'For snowy evenings, warm blankets, hot chocolate, nostalgia and '
              'heartwarming stories.',
        Season.spring =>
          'For blooming flowers, fresh beginnings, love, self-discovery and '
              'new opportunities.',
        Season.summer =>
          'For sunny days, travelling, unforgettable memories, summer romance '
              'and adventures.',
      };

  IconData get icon => switch (this) {
        Season.autumn => Icons.eco_outlined,
        Season.winter => Icons.ac_unit,
        Season.spring => Icons.local_florist_outlined,
        Season.summer => Icons.wb_sunny_outlined,
      };
}
