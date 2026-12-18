import 'package:flutter/material.dart';

/// The red area with a trash icon and the word "Delete" that appears behind an
/// item while the user swipes it from right to left (Dismissible.background).
class SwipeDeleteBackground extends StatelessWidget {
  const SwipeDeleteBackground({super.key, this.borderRadius = 0});

  /// Match the radius of the item on top so no red corners stick out.
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.red.shade700,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Delete',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          SizedBox(width: 8),
          Icon(Icons.delete, color: Colors.white, size: 26),
        ],
      ),
    );
  }
}
