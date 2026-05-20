import '../models/user.dart';
import '../database/database_helper.dart';

class AuthRepository {
  final DatabaseHelper databaseHelper;
  User? _currentUser;

  AuthRepository({required this.databaseHelper});

  Future<bool> register(String name, String email, String password) async {
    final exists = await databaseHelper.emailExists(email);
    if (exists) return false;

    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
    );

    await databaseHelper.insertUser(user, password);
    return true;
  }

  Future<bool> login(String email, String password) async {
    final user = await databaseHelper.getUserByEmailAndPassword(email, password);
    
    if (user != null) {
      _currentUser = user;
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
  }

  User? get currentUser => _currentUser;
  bool isAuthenticated() => _currentUser != null;
}