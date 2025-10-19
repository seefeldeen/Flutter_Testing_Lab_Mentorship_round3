import 'package:flutter/material.dart';

// Model class
class CartItem {
  final String id;
  final String name;
  final double price;
  int quantity;
  final double discount;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
    this.discount = 0.0,
  });
}

// Logic-only class
class CartManager {
  final List<CartItem> _items = [];

  void addItem(String id, String name, double price, {double discount = 0.0}) {
    final existingIndex = _items.indexWhere((item) => item.id == id);
    if (existingIndex != -1) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(id: id, name: name, price: price, discount: discount));
    }
  }
  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
  }
  void updateQuantity(String id, int newQuantity) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      if (newQuantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = newQuantity;
      }
    }
  }

  void clear() => _items.clear();

  double get subtotal => _items.fold(0, (sum, item) => sum + item.price * item.quantity);
  double get totalDiscount => _items.fold(0, (sum, item) => sum + item.discount * item.price * item.quantity);
  double get totalAmount => subtotal - totalDiscount;
  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  List<CartItem> get items => List.unmodifiable(_items);
}

// Widget
class ShoppingCart extends StatefulWidget {
  const ShoppingCart({super.key});



  @override
  State<ShoppingCart> createState() => _ShoppingCartState();
}

class _ShoppingCartState extends State<ShoppingCart> {
  final CartManager _cart = CartManager();

  void _addItem(String id, String name, double price, {double discount = 0.0}) {
    setState(() {
      _cart.addItem(id, name, price, discount: discount);
    });
  }

  void _updateQty(String id, int newQty) {
    setState(() {
      _cart.updateQuantity(id, newQty);
    });
  }

  void _removeItem(String id) {
    setState(() {
      _cart.removeItem(id);
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            children: [
              ElevatedButton(
                onPressed: () => _addItem('1', 'Apple iPhone', 999.99, discount: 0.1),
                child: const Text('Add iPhone'),
              ),
              ElevatedButton(
                onPressed: () => _addItem('2', 'Samsung Galaxy', 899.99, discount: 0.15),
                child: const Text('Add Galaxy'),
              ),
              ElevatedButton(
                onPressed: () => _addItem('3', 'iPad Pro', 1099.99),
                child: const Text('Add iPad'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Items: ${_cart.totalItems}'),
                    ElevatedButton(
                      onPressed: _clearCart,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Clear Cart'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Subtotal: \$${_cart.subtotal.toStringAsFixed(2)}'),
                Text('Discount: \$${_cart.totalDiscount.toStringAsFixed(2)}'),
                const Divider(),
                Text(
                  'Total: \$${_cart.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _cart.items.isEmpty
              ? const Text('🛒 Cart is empty')
              : ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: _cart.items.length,
            itemBuilder: (context, index) {
              final item = _cart.items[index];
              final itemTotal =
                  item.price * item.quantity - (item.discount * item.price * item.quantity);
              return Card(
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Price: \$${item.price.toStringAsFixed(2)}'),
                      if (item.discount > 0)
                        Text('Discount: ${(item.discount * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(color: Colors.green)),
                      Text('Item Total: \$${itemTotal.toStringAsFixed(2)}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => _updateQty(item.id, item.quantity - 1),
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => _updateQty(item.id, item.quantity + 1),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeItem(item.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}