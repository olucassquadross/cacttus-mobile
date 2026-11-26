import 'package:flutter/material.dart';
import '../models/vendedor.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  Vendedor? _vendedor;
  bool _isLoading = false;
  String? _errorMessage;

  Vendedor? get vendedor => _vendedor;
  bool get isAuthenticated => _vendedor != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> carregarSessao() async {
    _isLoading = true;
    notifyListeners();
    _vendedor = await _authService.getVendedorSalvo();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String tenantSlug, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _vendedor = await _authService.login(
        tenantSlug: tenantSlug,
        email: email,
        password: password,
      );
      _isLoading = false;
      notifyListeners();
      return _vendedor != null;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _vendedor = null;
    notifyListeners();
  }
}
