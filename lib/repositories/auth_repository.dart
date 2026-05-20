import '../models/user.dart';
import '../database/database_helper.dart';

class AuthRepository {
  final DatabaseHelper databaseHelper;
  User? _currentUser;

  AuthRepository({required this.databaseHelper});

  Future<bool> register(String name, String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final exists = await databaseHelper.emailExists(normalizedEmail);
    if (exists) return false;

    final user = User(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      email: normalizedEmail,
    );

    await databaseHelper.insertUser(user, password);
    return true;
  }

  Future<bool> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = await databaseHelper.getUserByEmailAndPassword(
      normalizedEmail,
      password,
    );
    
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
