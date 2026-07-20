import 'package:flutter_test/flutter_test.dart';
import 'package:t_canteen/database/database_helper.dart';
import 'package:t_canteen/models/user_model.dart';
import 'package:t_canteen/models/order_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.resetDatabase();
  });

  group('DatabaseHelper Authentication Tests', () {
    test('Should insert and retrieve user by email', () async {
      final user = UserModel(
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123',
        phone: '081234567890',
      );

      final id = await DatabaseHelper.instance.insertUser(user);
      expect(id, isNotNull);

      final retrieved = await DatabaseHelper.instance.getUserByEmail('test@example.com');
      expect(retrieved, isNotNull);
      expect(retrieved!.name, 'Test User');
      expect(retrieved.email, 'test@example.com');
    });

    test('Should authenticate user on login', () async {
      final user = UserModel(
        name: 'Login User',
        email: 'login@example.com',
        password: 'password123',
        phone: '081234567890',
      );

      await DatabaseHelper.instance.insertUser(user);

      final loggedIn = await DatabaseHelper.instance.login('login@example.com', 'password123');
      expect(loggedIn, isNotNull);
      expect(loggedIn!.name, 'Login User');

      final failedLogin = await DatabaseHelper.instance.login('login@example.com', 'wrong_password');
      expect(failedLogin, isNull);
    });

    test('Should insert and retrieve order with items', () async {
      final user = UserModel(
        name: 'Order Tester',
        email: 'order@example.com',
        password: 'password123',
        phone: '081234567890',
      );
      final userId = await DatabaseHelper.instance.insertUser(user);

      final order = OrderModel(
        userId: userId,
        campusBranch: 'Kampus Pusat',
        status: 'pending',
        totalPrice: 23000.0,
        createdAt: DateTime.now().toIso8601String(),
        note: 'Extra spicy',
        paymentMethod: 'qris',
        paymentStatus: 'paid',
      );

      final orderId = await DatabaseHelper.instance.insertOrder(order);
      expect(orderId, isNotNull);

      final items = [
        OrderItemModel(
          orderId: orderId,
          menuItemId: 1,
          menuItemName: 'Nasi Goreng Spesial',
          price: 18000.0,
          quantity: 1,
        ),
        OrderItemModel(
          orderId: orderId,
          menuItemId: 6,
          menuItemName: 'Es Teh Manis',
          price: 5000.0,
          quantity: 1,
        ),
      ];

      await DatabaseHelper.instance.insertOrderItems(items);

      final orders = await DatabaseHelper.instance.getOrdersByUser(userId);
      expect(orders, hasLength(1));
      expect(orders[0].id, orderId);
      expect(orders[0].paymentMethod, 'qris');
      expect(orders[0].paymentStatus, 'paid');
      expect(orders[0].items, hasLength(2));
      expect(orders[0].items[0].menuItemName, 'Nasi Goreng Spesial');
      expect(orders[0].items[1].menuItemName, 'Es Teh Manis');
    });
  });
}
