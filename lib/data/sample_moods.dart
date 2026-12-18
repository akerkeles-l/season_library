import 'package:flutter/material.dart';

import '../models/mood.dart';
import '../theme/app_colors.dart';

/// The six mood collections. They are global (not tied to one season).
/// Books refer to them by `id` in `Book.moodIds`.
const List<Mood> sampleMoods = [
  Mood(
    id: 'rainy',
    label: 'Rainy Day',
    tagline: 'Tea, rain and a thick book',
    icon: Icons.water_drop_outlined,
    color: AppColors.coffee,
  ),
  Mood(
    id: 'comfort',
    label: 'Comfort',
    tagline: 'Warm, familiar stories',
    icon: Icons.local_cafe_outlined,
    color: AppColors.caramelDeep,
  ),
  Mood(
    id: 'heartbreak',
    label: 'Heartbreak',
    tagline: 'For tender, aching hearts',
    icon: Icons.heart_broken_outlined,
    color: AppColors.terracotta,
  ),
  Mood(
    id: 'mystery',
    label: 'Mystery',
    tagline: 'Secrets and dark corners',
    icon: Icons.search,
    color: AppColors.espresso,
  ),
  Mood(
    id: 'motivation',
    label: 'Motivation',
    tagline: 'Courage to begin',
    icon: Icons.bolt_outlined,
    color: AppColors.olive,
  ),
  Mood(
    id: 'slow',
    label: 'Slow Living',
    tagline: 'Unhurried, thoughtful pages',
    icon: Icons.spa_outlined,
    color: AppColors.coffee,
  ),
];
