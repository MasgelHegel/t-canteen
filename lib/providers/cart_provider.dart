import 'package:flutter/material.dart';
import '../models/menu_item_model.dart';

class CartItem {
  final MenuItemModel menuItem;
  int quantity;

  CartItem({required this.menuItem, this.quantity = 1});

  double get subtotal => menuItem.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String _selectedBranch = 'Kampus Pusat';

  List<CartItem> get items => List.unmodifiable(_items);
  String get selectedBranch => _selectedBranch;

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  void setBranch(String branch) {
    if (_selectedBranch != branch) {
      _selectedBranch = branch;
      _items.clear();
      notifyListeners();
    }
  }

  void addItem(MenuItemModel menuItem) {
    final idx = _items.indexWhere((e) => e.menuItem.id == menuItem.id);
    if (idx >= 0) {
      _items[idx].quantity++;
    } else {
      _items.add(CartItem(menuItem: menuItem));
    }
    notifyListeners();
  }

  void removeItem(MenuItemModel menuItem) {
    final idx = _items.indexWhere((e) => e.menuItem.id == menuItem.id);
    if (idx >= 0) {
      if (_items[idx].quantity > 1) {
        _items[idx].quantity--;
      } else {
        _items.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void deleteItem(MenuItemModel menuItem) {
    _items.removeWhere((e) => e.menuItem.id == menuItem.id);
    notifyListeners();
  }

  int getQuantity(MenuItemModel menuItem) {
    final idx = _items.indexWhere((e) => e.menuItem.id == menuItem.id);
    return idx >= 0 ? _items[idx].quantity : 0;
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
