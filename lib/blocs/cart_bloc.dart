import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/book.dart';
import '../providers/cart_provider.dart';

// ---------------------------------------------------------------------------
// LW12: the cart as a BLoC (events in, states out).
//
// There is only ONE cart in the app: the CartProvider from LW9. The CartBloc
// does not keep a second list. It sends every event to the CartProvider and
// copies the provider's data into a CartState. It also LISTENS to the
// provider, so when a book is added somewhere else (Library, Book Details),
// the BLoC state is updated too and both always show the same cart.
//
//   Library / Details  --Provider-->  CartProvider  <--events--  Cart screen
//                                          |
//                                          +--listener--> CartBloc --> CartState
// ---------------------------------------------------------------------------

// ----- Events -----

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class AddProductEvent extends CartEvent {
  const AddProductEvent(this.book);

  final Book book;

  @override
  List<Object?> get props => [book.id];
}

class RemoveProductEvent extends CartEvent {
  const RemoveProductEvent(this.bookId);

  final String bookId;

  @override
  List<Object?> get props => [bookId];
}

class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}

/// Sent by the bloc itself when the CartProvider changed.
class CartChangedEvent extends CartEvent {
  const CartChangedEvent();
}

// ----- State -----

class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.total = 0,
    this.count = 0,
  });

  final List<Book> items;
  final double total;
  final int count;

  @override
  List<Object?> get props => [items, total, count];
}

// ----- Bloc -----

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._cart) : super(_stateFrom(_cart)) {
    on<AddProductEvent>((event, emit) {
      _cart.add(event.book);
      emit(_stateFrom(_cart));
    });
    on<RemoveProductEvent>((event, emit) {
      _cart.remove(event.bookId);
      emit(_stateFrom(_cart));
    });
    on<ClearCartEvent>((event, emit) {
      _cart.clear();
      emit(_stateFrom(_cart));
    });
    on<CartChangedEvent>((event, emit) => emit(_stateFrom(_cart)));

    _cart.addListener(_onProviderChanged);
  }

  final CartProvider _cart;

  void _onProviderChanged() => add(const CartChangedEvent());

  static CartState _stateFrom(CartProvider cart) {
    return CartState(
      items: List<Book>.unmodifiable(cart.items),
      total: cart.totalPrice,
      count: cart.itemCount,
    );
  }

  @override
  Future<void> close() {
    _cart.removeListener(_onProviderChanged);
    return super.close();
  }
}
