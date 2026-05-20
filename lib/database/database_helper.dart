import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product.dart';
import '../models/user.dart';

class DatabaseHelper {
  static Database? _database;

  Database? get database => _database;

  Future<void> initDatabase() async {
    if (_database != null) return;

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'basketball_inventory.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );

    await _insertTestData();
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user'
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        imageUrl TEXT,
        status TEXT NOT NULL DEFAULT 'free',
        occupiedBy TEXT,
        occupiedById TEXT,
        takenAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE action_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId TEXT NOT NULL,
        userId TEXT NOT NULL,
        userName TEXT NOT NULL,
        action TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (productId) REFERENCES products (id),
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');
  }

  Future<void> _insertTestData() async {
    final userCount = Sqflite.firstIntValue(
      await _database!.rawQuery('SELECT COUNT(*) FROM users'),
    );
    
    if (userCount == 0) {
      await _database!.insert('users', {
        'id': '1',
        'name': 'Admin User',
        'email': 'admin@example.com',
        'password': 'admin123',
        'role': 'admin',
      });
      
      await _database!.insert('users', {
        'id': '2',
        'name': 'Manager User',
        'email': 'manager@example.com',
        'password': 'manager123',
        'role': 'manager',
      });
      
      await _database!.insert('users', {
        'id': '3',
        'name': 'Regular User',
        'email': 'user@example.com',
        'password': 'user1234',
        'role': 'user',
      });
    }

    final productCount = Sqflite.firstIntValue(
      await _database!.rawQuery('SELECT COUNT(*) FROM products'),
    );

    if (productCount == 0) {
      await _database!.insert('products', {
        'id': '1',
        'name': 'Баскетбольный мяч Spalding NBA',
        'description': 'Официальный мяч NBA, размер 7, резиновая камера, покрытие из композитной кожи. Идеально подходит для профессиональной игры.',
        'imageUrl': 'https://images.unsplash.com/photo-1546519638-68e109acd27d?w=400&h=300&fit=crop',
        'status': 'free',
      });

      await _database!.insert('products', {
        'id': '2',
        'name': 'Кроссовки Nike Air Jordan',
        'description': 'Профессиональные баскетбольные кроссовки, размер 42-46, амортизация Air, высокий верх для защиты голеностопа.',
        'imageUrl': 'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?w=400&h=300&fit=crop',
        'status': 'occupied',
        'occupiedBy': 'Иван Петров',
        'occupiedById': '3',
        'takenAt': DateTime.now().toIso8601String(),
      });

      await _database!.insert('products', {
        'id': '3',
        'name': 'Игровая форма Nike',
        'description': 'Комплект: майка и шорты, дышащий материал Dri-FIT, размеры S-XXL, цвета в ассортименте.',
        'imageUrl': 'https://images.unsplash.com/photo-1584735175315-9d5df23860e6?w=400&h=300&fit=crop',
        'status': 'free',
      });
    }
  }

  Future<int> insertUser(User user, String password) async {
    return await _database!.insert('users', {
      ...user.toMap(),
      'password': password,
    });
  }

  Future<void> updateUserRole(String userId, String newRole) async {
    await _database!.update(
      'users',
      {'role': newRole},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    return _database!.query('users', orderBy: 'name COLLATE NOCASE ASC');
  }

  Future<User?> getUserByEmailAndPassword(String email, String password) async {
    final List<Map<String, dynamic>> maps = await _database!.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<bool> emailExists(String email) async {
    final result = await _database!.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }

  Future<List<Product>> getAllProducts() async {
    final List<Map<String, dynamic>> maps = await _database!.query('products');
    return maps.map((map) => Product.fromMap(map)).toList();
  }

  Future<Product?> getProductById(String id) async {
    final List<Map<String, dynamic>> maps = await _database!.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateProductStatus({
    required String productId,
    required String status,
    String? occupiedBy,
    String? occupiedById,
    DateTime? takenAt,
  }) async {
    final Map<String, dynamic> values = {
      'status': status,
    };

    if (status == 'free') {
      values['occupiedBy'] = null;
      values['occupiedById'] = null;
      values['takenAt'] = null;
    } else {
      values['occupiedBy'] = occupiedBy;
      values['occupiedById'] = occupiedById;
      values['takenAt'] = takenAt?.toIso8601String();
    }

    await _database!.update(
      'products',
      values,
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> insertProduct(Product product) async {
    await _database!.insert('products', product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _database!.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> logAction({
    required String productId,
    required String userId,
    required String userName,
    required String action,
  }) async {
    await _database!.insert('action_log', {
      'productId': productId,
      'userId': userId,
      'userName': userName,
      'action': action,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }


  Future<List<Map<String, dynamic>>> getActionLog() async {
    return await _database!.query('action_log', orderBy: 'timestamp DESC');
  }

  Future<List<Map<String, dynamic>>> getProductActions(String productId) async {
    return await _database!.query(
      'action_log',
      where: 'productId = ?',
      whereArgs: [productId],
      orderBy: 'timestamp DESC',
    );
  }
}
