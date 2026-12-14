import 'package:flutter/material.dart';
import '../core/storage_service.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();

  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> checkAuthStatus() async {
    _token = await _storageService.getToken();
    final name = await _storageService.getUserName();
    if (_token != null && name != null) {
      _user = UserModel(id: '0', name: name, email: '');
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> login(String email, String password) async {
    return _authenticate(() => _authService.login(email, password));
  }

  Future<bool> signup(String name, String email, String password) async {
    return _authenticate(() => _authService.signup(name, email, password));
  }

  Future<bool> _authenticate(Future<Map<String, dynamic>> Function() authCall) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await authCall();
      _token = res['token'];
      _user = UserModel.fromJson(res['user']);
      await _storageService.saveSession(_token!, _user!.name);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _storageService.clearSession();
    _user = null;
    _token = null;
    notifyListeners();
  }
}