import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> loadOrders(int userId) async {
    _isLoading = true;
    notifyListeners();
    _orders = await DatabaseHelper.instance.getOrdersByUser(userId);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> placeOrder(OrderModel order, List<OrderItemModel> items) async {
    try {
      final orderId = await DatabaseHelper.instance.insertOrder(order);
      final itemsWithOrderId = items
          .map((item) => OrderItemModel(
                orderId: orderId,
                menuItemId: item.menuItemId,
                menuItemName: item.menuItemName,
                price: item.price,
                quantity: item.quantity,
              ))
          .toList();
      await DatabaseHelper.instance.insertOrderItems(itemsWithOrderId);

      final newOrder = OrderModel(
        id: orderId,
        userId: order.userId,
        campusBranch: order.campusBranch,
        status: order.status,
        totalPrice: order.totalPrice,
        createdAt: order.createdAt,
        note: order.note,
        items: itemsWithOrderId,
      );
      _orders.insert(0, newOrder);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
