import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _sessionKey = 'loggedInUser';

  // ---------------- Hive (Register/Login) -----------------
  Future<Box<User>> get _userBox async => await Hive.openBox<User>('users');

  // Logika tombol "Register": Menyimpan data user baru ke HIVE (5 Poin)
  Future<void> registerUser(String username, String password) async {
    final box = await _userBox;
    final newUser = User(username: username, password: password);
    await box.put(username, newUser); // Gunakan username sebagai key
  }

  // Logika tombol "Login": Memvalidasi username & password dengan data di HIVE (5 Poin)
  Future<bool> validateUser(String username, String password) async {
    final box = await _userBox;
    final user = box.get(username);
    return user != null && user.password == password;
  }


  // Menyimpan status login (misal username) ke Shared Preferences (5 Poin)
  Future<void> saveSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, username);
  }

  // Menampilkan data dinamis
  Future<String?> getSessionUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  // Logika tombol "Logout"
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}