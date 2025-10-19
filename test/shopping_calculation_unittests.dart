import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_testing_lab/widgets/shopping_cart.dart';
void main() {
  group('CartManager Unit Tests', () {
    late CartManager cart;

    setUp(() {
      cart = CartManager();
    });

    test('adds new item correctly', () {
      cart.addItem('1', 'iPhone', 1000);
      expect(cart.totalItems, 1);
      expect(cart.subtotal, 1000);
    });

    test('updates quantity for duplicate item', () {
      cart.addItem('1', 'iPhone', 1000);
      cart.addItem('1', 'iPhone', 1000);
      expect(cart.items.first.quantity, 2);
      expect(cart.subtotal, 2000);
    });

    test('applies discount properly', () {
      cart.addItem('1', 'iPhone', 1000, discount: 0.1);
      expect(cart.totalDiscount, 100);
      expect(cart.totalAmount, 900);
    });

    test('removes item correctly', () {
      cart.addItem('1', 'iPhone', 1000);
      cart.removeItem('1');
      expect(cart.totalItems, 0);
    });

    test('clears cart completely', () {
      cart.addItem('1', 'iPhone', 1000);
      cart.clear();
      expect(cart.items.length, 0);
    });

    test('handles 100% discount correctly', () {
      cart.addItem('1', 'Free Item', 100, discount: 1.0);
      expect(cart.totalAmount, 0);
    });

    test('handles empty cart safely', () {
      expect(cart.subtotal, 0);
      expect(cart.totalAmount, 0);
    });
  });
}
