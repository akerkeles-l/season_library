import 'package:autumn_pages/blocs/cart_bloc.dart';
import 'package:autumn_pages/data/sample_books.dart';
import 'package:autumn_pages/providers/cart_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CartProvider (LW9)', () {
    test('adds and removes a book and updates the total', () {
      final cart = CartProvider();
      final book = sampleBooks.first;

      cart.toggle(book);
      expect(cart.itemCount, 1);
      expect(cart.contains(book.id), isTrue);
      expect(cart.totalPrice, book.price);

      cart.remove(book.id);
      expect(cart.itemCount, 0);
      expect(cart.totalPrice, 0);
    });

    test('notifies listeners (this is what updates the badge)', () {
      final cart = CartProvider();
      var calls = 0;
      cart.addListener(() => calls++);

      cart.add(sampleBooks[0]);
      cart.add(sampleBooks[1]);
      cart.remove(sampleBooks[0].id);

      expect(calls, 3);
    });

    test('the same book is not added twice', () {
      final cart = CartProvider();
      cart.add(sampleBooks[0]);
      cart.add(sampleBooks[0]);
      expect(cart.itemCount, 1);
    });

    test('clear removes every selected book', () {
      final cart = CartProvider();
      cart.add(sampleBooks[0]);
      cart.add(sampleBooks[1]);

      cart.clear();

      expect(cart.itemCount, 0);
      expect(cart.items, isEmpty);
    });
  });

  group('CartBloc (LW12) works on the same cart', () {
    test('AddProductEvent / RemoveProductEvent / ClearCartEvent', () async {
      final cart = CartProvider();
      final bloc = CartBloc(cart);

      bloc.add(AddProductEvent(sampleBooks[0]));
      bloc.add(AddProductEvent(sampleBooks[1]));
      await pumpEventQueue();
      expect(bloc.state.count, 2);
      expect(bloc.state.total, sampleBooks[0].price + sampleBooks[1].price);
      expect(cart.itemCount, 2); // the provider has the same books

      bloc.add(RemoveProductEvent(sampleBooks[0].id));
      await pumpEventQueue();
      expect(bloc.state.count, 1);
      expect(cart.contains(sampleBooks[0].id), isFalse);

      bloc.add(const ClearCartEvent());
      await pumpEventQueue();
      expect(bloc.state.items, isEmpty);
      expect(bloc.state.total, 0);

      await bloc.close();
    });

    test('a change made through the Provider also reaches the bloc', () async {
      final cart = CartProvider();
      final bloc = CartBloc(cart);

      cart.add(sampleBooks[2]); // like the "Add to Cart" button in the Library
      await pumpEventQueue();

      expect(bloc.state.count, 1);
      expect(bloc.state.items.first.id, sampleBooks[2].id);

      await bloc.close();
    });
  });
}
