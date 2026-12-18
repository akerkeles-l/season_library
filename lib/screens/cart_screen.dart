import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/cart_bloc.dart';
import '../theme/season_palette.dart';
import '../widgets/book_cover.dart';

/// The shopping cart screen.
///
/// LW9 (Provider): the badge and the Add/Remove buttons in the Library and on
/// Book Details use CartProvider.
/// LW12 (BLoC): THIS screen reads CartState from the CartBloc and sends
/// RemoveProductEvent / AddProductEvent (undo) / ClearCartEvent to it.
/// The bloc forwards the events to the same CartProvider, so there is only
/// one cart and both sides always agree.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cart) {
        final books = cart.items;
        return Scaffold(
          appBar: AppBar(title: const Text('My Cart')),
          body: books.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shopping_bag_outlined,
                            size: 58, color: context.palette.caramel),
                        const SizedBox(height: 12),
                        Text('Your cart is empty',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        const Text('Add a book from a seasonal collection.'),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: books.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.palette.creamLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: context.palette.beige),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 54, height: 78,
                              child: BookCover(book: book)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(book.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(book.author,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: context.palette.coffee)),
                                const SizedBox(height: 5),
                                Text(book.priceLabel,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove from cart',
                            onPressed: () {
                              context.read<CartBloc>().add(RemoveProductEvent(book.id));
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text('"${book.title}" removed'),
                                    action: SnackBarAction(
                                      label: 'UNDO',
                                      onPressed: () => context
                                          .read<CartBloc>()
                                          .add(AddProductEvent(book)),
                                    ),
                                  ),
                                );
                            },
                            icon: Icon(Icons.delete_outline,
                                color: context.palette.terracotta),
                          ),
                        ],
                      ),
                    );
                  },
                ),
          bottomNavigationBar: books.isEmpty
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                    decoration: BoxDecoration(
                      color: context.palette.creamLight,
                      border: Border(top: BorderSide(color: context.palette.beige)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text('Total (${cart.count} ${cart.count == 1 ? 'book' : 'books'})',
                                style: const TextStyle(fontWeight: FontWeight.w600))),
                            const SizedBox(width: 8),
                            Flexible(child: Text('\$${cart.total.toStringAsFixed(2)}',
                                textAlign: TextAlign.end, style: Theme.of(context).textTheme.titleLarge)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => context.read<CartBloc>().add(const ClearCartEvent()),
                            icon: const Icon(Icons.delete_sweep_outlined),
                            label: const Text('Clear All'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
