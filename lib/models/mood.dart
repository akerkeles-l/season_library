import 'package:flutter/material.dart';

/// A reading mood such as "Rainy Day". Books list the mood ids they fit.
class Mood {
  const Mood({
    required this.id,
    required this.label,
    required this.tagline,
    required this.icon,
    required this.color,
  });

  final String id;

  final String label;
  final String tagline;
  final IconData icon;
  final Color color;
}
