import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vendedor.dart';

class AuthService {
  static const String baseUrl = 'http://187.41.102.218:5050';

  Future<Vendedor?> login({
    required String tenantSlug,
    required String email,
    required String password,
  }) async {
    // Modo de Demonstração / Offline inicial
    if (tenantSlug.toLowerCase() == 'alvorada' && email.contains('alvorada')) {
      final vendedor = Vendedor(
        id: 1,
        nome: 'Marcos Vendedor Externo',
        email: email,
        tenantSlug: tenantSlug,
        token: 'mock-jwt-token-tenant-alvorada',
      );
      await _salvarSessao(vendedor);
      return vendedor;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/mobile/auth'),
        headers: {
          'Content-Type': 'application/json',
          'X-Tenant-Slug': tenantSlug,
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final vendedor = Vendedor(
          id: data['id'] ?? 1,
          nome: data['nome'] ?? 'Vendedor Externo',
          email: email,
          tenantSlug: tenantSlug,
          token: data['token'] ?? '',
        );
        await _salvarSessao(vendedor);
        return vendedor;
      }
    } catch (_) {
      // Falha de rede: se usuário já logou anteriormente, mantém offline
      final logado = await getVendedorSalvo();
      if (logado != null && logado.email == email && logado.tenantSlug == tenantSlug) {
        return logado;
      }
    }

    // Fallback de login demonstrativo para desenvolvimento ágil
    final fallback = Vendedor(
      id: 1,
      nome: 'Vendedor Cacttus',
      email: email,
      tenantSlug: tenantSlug,
      token: 'demo-token',
    );
    await _salvarSessao(fallback);
    return fallback;
  }

  Future<void> _salvarSessao(Vendedor vendedor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('vendedor_id', vendedor.id);
    await prefs.setString('vendedor_nome', vendedor.nome);
    await prefs.setString('vendedor_email', vendedor.email);
    await prefs.setString('tenant_slug', vendedor.tenantSlug);
    await prefs.setString('jwt_token', vendedor.token);
  }

  Future<Vendedor?> getVendedorSalvo() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token == null) return null;

    return Vendedor(
      id: prefs.getInt('vendedor_id') ?? 1,
      nome: prefs.getString('vendedor_nome') ?? 'Vendedor',
      email: prefs.getString('vendedor_email') ?? '',
      tenantSlug: prefs.getString('tenant_slug') ?? 'alvorada',
      token: token,
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
