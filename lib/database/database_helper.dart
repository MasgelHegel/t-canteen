import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/user_model.dart';
import '../models/menu_item_model.dart';
import '../models/order_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('t_canteen.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    debugPrint('DB path: $path');

    return await openDatabase(
      path,
      version: 6,
      onCreate: (db, version) async {
        await _createDB(db, version);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE orders ADD COLUMN paymentMethod TEXT NOT NULL DEFAULT \'cash\'');
          await db.execute('ALTER TABLE orders ADD COLUMN paymentStatus TEXT NOT NULL DEFAULT \'unpaid\'');
        }
        if (oldVersion < 3) {
          await db.delete('menu_items');
          final batch = db.batch();
          for (final item in _getSeedData()) {
            batch.insert('menu_items', item);
          }
          await batch.commit(noResult: true);
        }
        if (oldVersion < 4) {
          await db.delete('menu_items');
          final batch = db.batch();
          for (final item in _getSeedData()) {
            batch.insert('menu_items', item);
          }
          await batch.commit(noResult: true);
        }
        if (oldVersion < 5) {
          // Update imagePath Kampus B yang sebelumnya kosong
          await db.delete('menu_items', where: 'campusBranch = ?', whereArgs: ['Kampus B']);
          final batch = db.batch();
          for (final item in _getSeedData().where((i) => i['campusBranch'] == 'Kampus C')) {
            batch.insert('menu_items', item);
          }
          await batch.commit(noResult: true);
          debugPrint('Migrated: Kampus B images updated');
        }
        if (oldVersion < 6) {
          // Rename Kampus A → Kampus Pusat, Kampus B → Kampus C
          await db.execute("UPDATE menu_items SET campusBranch = 'Kampus Pusat' WHERE campusBranch = 'Kampus A'");
          await db.execute("UPDATE menu_items SET campusBranch = 'Kampus C' WHERE campusBranch = 'Kampus B'");
          await db.execute("UPDATE orders SET campusBranch = 'Kampus Pusat' WHERE campusBranch = 'Kampus A'");
          await db.execute("UPDATE orders SET campusBranch = 'Kampus C' WHERE campusBranch = 'Kampus B'");
          debugPrint('Migrated: Kampus A→Kampus Pusat, Kampus B→Kampus C');
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE menu_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        campusBranch TEXT NOT NULL,
        imagePath TEXT NOT NULL,
        isAvailable INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        campusBranch TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        totalPrice REAL NOT NULL,
        createdAt TEXT NOT NULL,
        note TEXT,
        paymentMethod TEXT NOT NULL DEFAULT 'cash',
        paymentStatus TEXT NOT NULL DEFAULT 'unpaid'
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderId INTEGER NOT NULL,
        menuItemId INTEGER NOT NULL,
        menuItemName TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL
      )
    ''');

    await _seedMenuItems(db);
    await _seedDefaultUser(db);
  }

  Future<void> _seedDefaultUser(Database db) async {
    await db.insert('users', {
      'name': 'Demo User',
      'email': 'demo@canteen.com',
      'password': '123456',
      'phone': '081234567890',
    });
    debugPrint('Default user seeded: demo@canteen.com / 123456');
  }

  Future<void> _seedMenuItems(Database db) async {
    final batch = db.batch();
    final items = _getSeedData();
    for (final item in items) {
      batch.insert('menu_items', item);
    }
    await batch.commit(noResult: true);
    debugPrint('Seeded ${items.length} menu items');
  }

  List<Map<String, dynamic>> _getSeedData() {
    return <Map<String, dynamic>>[
      {'name': 'Nasi Goreng Spesial', 'description': 'Nasi goreng dengan telur, ayam, dan sayuran segar', 'price': 18000.0, 'category': 'food', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/nasi-goreng.png', 'isAvailable': 1},
      {'name': 'Mie Ayam Bakso', 'description': 'Mie ayam dengan bakso sapi dan pangsit goreng', 'price': 15000.0, 'category': 'food', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/mie-ayam.png', 'isAvailable': 1},
      {'name': 'Soto Ayam', 'description': 'Soto ayam kuah bening dengan nasi dan perkedel', 'price': 14000.0, 'category': 'food', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/soto-ayam.png', 'isAvailable': 1},
      {'name': 'Ayam Geprek', 'description': 'Ayam goreng crispy geprek dengan sambal level pedas', 'price': 20000.0, 'category': 'food', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/ayam-geprek.png', 'isAvailable': 1},
      {'name': 'Gado-Gado', 'description': 'Sayuran segar dengan bumbu kacang dan kerupuk', 'price': 13000.0, 'category': 'food', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/gado-gado.png', 'isAvailable': 1},
      {'name': 'Es Teh Manis', 'description': 'Teh manis dingin segar', 'price': 5000.0, 'category': 'drink', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/es-teh.png', 'isAvailable': 1},
      {'name': 'Es Jeruk', 'description': 'Jeruk peras segar dengan es batu', 'price': 7000.0, 'category': 'drink', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/es-jeruk.png', 'isAvailable': 1},
      {'name': 'Jus Alpukat', 'description': 'Jus alpukat segar dengan susu dan coklat', 'price': 12000.0, 'category': 'drink', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/alpukat.png', 'isAvailable': 1},
      {'name': 'Air Mineral', 'description': 'Air mineral kemasan 600ml', 'price': 4000.0, 'category': 'drink', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/air-mineral.png', 'isAvailable': 1},
      {'name': 'Pisang Goreng', 'description': 'Pisang goreng crispy toping meses dan keju', 'price': 10000.0, 'category': 'food', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/pisang-goreng.png', 'isAvailable': 1},
      {'name': 'Roti Bakar', 'description': 'Roti bakar dengan meses dan susu kental manis', 'price': 10000.0, 'category': 'food', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/roti-bakar.png', 'isAvailable': 1},
      {'name': 'Ice Tea', 'description': 'Teh manis dingin dengan tambahan es batu', 'price': 6000.0, 'category': 'drink', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/ice-tea.png', 'isAvailable': 1},
      {'name': 'Good Day', 'description': 'Kopi kemasan Good Day dengan rasa kopi klasik', 'price': 5000.0, 'category': 'drink', 'campusBranch': 'Kampus Pusat', 'imagePath': 'lib/image/good-day.png', 'isAvailable': 1},
      {'name': 'Nasi Padang', 'description': 'Nasi dengan lauk rendang, gulai, dan sayur', 'price': 22000.0, 'category': 'food', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/nasi-padang.png', 'isAvailable': 1},
      {'name': 'Bakso Malang', 'description': 'Bakso sapi kenyal dengan mie, tahu, dan kuah kaldu', 'price': 16000.0, 'category': 'food', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/bakso-malang.png', 'isAvailable': 1},
      {'name': 'Nasi Uduk', 'description': 'Nasi uduk dengan ayam goreng, tempe, dan sambal kacang', 'price': 17000.0, 'category': 'food', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/nasi-uduk.png', 'isAvailable': 1},
      {'name': 'Pecel Lele', 'description': 'Lele goreng crispy dengan nasi, lalapan, dan sambal', 'price': 18000.0, 'category': 'food', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/pecel-lele.png', 'isAvailable': 1},
      {'name': 'Sandwich Telur', 'description': 'Roti tawar dengan telur dadar, selada, dan tomat', 'price': 12000.0, 'category': 'food', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/sandwich-telur.png', 'isAvailable': 1},
      {'name': 'Es Kopi Susu', 'description': 'Kopi hitam dengan susu kental manis dan es batu', 'price': 10000.0, 'category': 'drink', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/es-kopi-susu.png', 'isAvailable': 1},
      {'name': 'Matcha Latte', 'description': 'Minuman matcha dengan susu dan gula aren', 'price': 15000.0, 'category': 'drink', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/matcha.png', 'isAvailable': 1},
      {'name': 'Jus Mangga', 'description': 'Jus mangga manis segar tanpa gula tambahan', 'price': 10000.0, 'category': 'drink', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/jus-mangga.png', 'isAvailable': 1},
      {'name': 'Teh Tarik', 'description': 'Teh susu khas Malaysia yang creamy dan manis', 'price': 8000.0, 'category': 'drink', 'campusBranch': 'Kampus C', 'imagePath': 'lib/image/teh tarik.png', 'isAvailable': 1},
    ];
  }

  // ── USER ──────────────────────────────────────────────────────────────────

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> login(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  // ── MENU ITEMS ────────────────────────────────────────────────────────────

  Future<List<MenuItemModel>> getMenuItems(String campusBranch) async {
    final db = await database;
    final maps = await db.query(
      'menu_items',
      where: 'campusBranch = ? AND isAvailable = 1',
      whereArgs: [campusBranch],
    );
    return maps.map((m) => MenuItemModel.fromMap(m)).toList();
  }

  Future<List<MenuItemModel>> getMenuByCategory(
    String campusBranch,
    String category,
  ) async {
    final db = await database;
    final maps = await db.query(
      'menu_items',
      where: 'campusBranch = ? AND category = ? AND isAvailable = 1',
      whereArgs: [campusBranch, category],
    );
    return maps.map((m) => MenuItemModel.fromMap(m)).toList();
  }

  // ── ORDERS ────────────────────────────────────────────────────────────────

  Future<int> insertOrder(OrderModel order) async {
    final db = await database;
    return await db.insert('orders', order.toMap());
  }

  Future<void> insertOrderItems(List<OrderItemModel> items) async {
    final db = await database;
    final batch = db.batch();
    for (final item in items) {
      batch.insert('order_items', item.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<OrderModel>> getOrdersByUser(int userId) async {
    final db = await database;
    final orderMaps = await db.query(
      'orders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );

    final orders = <OrderModel>[];
    for (final map in orderMaps) {
      final order = OrderModel.fromMap(map);
      final itemMaps = await db.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [order.id],
      );
      order.items = itemMaps.map((m) => OrderItemModel.fromMap(m)).toList();
      orders.add(order);
    }
    return orders;
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    final db = await database;
    await db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<void> resetDatabase() async {
    final db = await database;
    await db.delete('order_items');
    await db.delete('orders');
    await db.delete('users');
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
