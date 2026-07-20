import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import '../utils/session_store.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  Future<void> loadSession() async {
    try {
      final email = await SessionStore.instance.userEmail;
      if (email != null) {
        final user = await DatabaseHelper.instance.getUserByEmail(email);
        _currentUser = user;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('loadSession error: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await DatabaseHelper.instance.login(email.trim(), password);
      if (user == null) {
        _errorMessage = 'Email atau password salah.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _currentUser = user;
      await SessionStore.instance.setUserEmail(user.email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('login error: $e');
      _errorMessage = 'Terjadi kesalahan. Coba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(
      String name, String email, String password, String phone) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Cek apakah email sudah terdaftar
      final existing =
          await DatabaseHelper.instance.getUserByEmail(email.trim());
      if (existing != null) {
        _errorMessage = 'Email sudah terdaftar.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final user = UserModel(
        name: name.trim(),
        email: email.trim(),
        password: password,
        phone: phone.trim(),
      );

      final id = await DatabaseHelper.instance.insertUser(user);
      debugPrint('User registered with id: $id');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e, stack) {
      debugPrint('register error: $e');
      debugPrint('stack: $stack');
      _errorMessage = 'Gagal mendaftar: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await SessionStore.instance.removeUserEmail();
    _currentUser = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
