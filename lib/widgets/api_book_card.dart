import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/api_book.dart';
import '../providers/cart_provider.dart';
import '../theme/season_palette.dart';

/// Displays an Open Library cover when available, with a generated fallback.
class GeneratedApiCover extends StatelessWidget {
  const GeneratedApiCover({
    super.key,
    required this.book,
    this.fontSize = 10,
    this.borderRadius = 8,
  });

  final ApiBook book;
  final double fontSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: book.coverColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: Text(book.title, textAlign: TextAlign.center, maxLines: 6,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: const Color(0xFFF7F1E8), fontSize: fontSize,
          fontWeight: FontWeight.w700, height: 1.2)),
    );
    final url = book.coverUrl;
    if (url == null || url.isEmpty) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(url, width: double.infinity, height: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => fallback),
    );
  }
}

/// Add / Remove button that works with the shared CartProvider (Lab 9).
class ApiCartButton extends StatelessWidget {
  const ApiCartButton({super.key, required this.book});

  final ApiBook book;

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final inCart = cart.contains(book.cartId);
        return IconButton(
          tooltip: book.listPrice <= 0
              ? 'Price unavailable'
              : (inCart ? 'Remove from Cart' : 'Add to Cart'),
          onPressed: book.listPrice <= 0 ? null : () => cart.toggle(book.toCartBook()),
          icon: Icon(
            inCart ? Icons.remove_shopping_cart_outlined : Icons.add_shopping_cart,
            color: context.palette.terracotta,
          ),
        );
      },
    );
  }
}

/// One row of a book list (Explore and All API Books).
class ApiBookCard extends StatelessWidget {
  const ApiBookCard({
    super.key,
    required this.book,
    required this.heroTag,
    required this.onTap,
  });

  final ApiBook book;

  /// Must be unique on the screen. The details screen uses the same tag.
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.creamLight,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.beige),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 80,
                child: Hero(
                  tag: heroTag,
                  child: GeneratedApiCover(book: book, fontSize: 8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.coffee),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.genreLabel} · ${book.formatLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.coffee, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.priceLabel} · ${book.pagesLabel}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              ApiCartButton(book: book),
            ],
          ),
        ),
      ),
    );
  }
}
