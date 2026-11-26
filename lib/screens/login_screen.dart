import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tenantController = TextEditingController(text: 'alvorada');
  final _emailController = TextEditingController(text: 'marcos@alvorada.com.br');
  final _passwordController = TextEditingController(text: 'alvorada123');

  @override
  void dispose() {
    _tenantController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fazerLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final sucesso = await auth.login(
      _tenantController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (sucesso && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Falha ao autenticar. Verifique seus dados.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo Cacttus
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          '🌵',
                          style: TextStyle(fontSize: 36),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Títulos
                  const Text(
                    'Cacttus Força de Vendas',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Aplicativo Offline-First para Vendedores Externos',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Campo Identificador da Empresa (Slug Multi-tenant)
                  const Text(
                    'Identificador da Empresa (Slug)',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _tenantController,
                    decoration: const InputDecoration(
                      hintText: 'ex: alvorada, matriz, filial',
                      prefixIcon: Icon(Icons.business_rounded, color: AppTheme.primary),
                    ),
                    validator: (v) => v!.trim().isEmpty ? 'Informe o identificador da empresa' : null,
                  ),
                  const SizedBox(height: 16),

                  // Campo E-mail
                  const Text(
                    'E-mail do Vendedor',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'vendedor@empresa.com.br',
                      prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primary),
                    ),
                    validator: (v) => v!.trim().isEmpty ? 'Informe seu e-mail' : null,
                  ),
                  const SizedBox(height: 16),

                  // Campo Senha
                  const Text(
                    'Senha de Acesso',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: '••••••••',
                      prefixIcon: Icon(Icons.lock_outline_rounded, color: AppTheme.primary),
                    ),
                    validator: (v) => v!.trim().isEmpty ? 'Informe sua senha' : null,
                  ),
                  const SizedBox(height: 28),

                  // Botão Entrar
                  ElevatedButton(
                    onPressed: auth.isLoading ? null : _fazerLogin,
                    child: auth.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text('Entrar no Sistema'),
                  ),
                  const SizedBox(height: 16),

                  // Botão de Demonstração Rápida
                  OutlinedButton.icon(
                    onPressed: () {
                      _tenantController.text = 'alvorada';
                      _emailController.text = 'marcos@alvorada.com.br';
                      _passwordController.text = 'alvorada123';
                      _fazerLogin();
                    },
                    icon: const Icon(Icons.flash_on_rounded, size: 18, color: AppTheme.primary),
                    label: const Text(
                      'Acessar Demonstração (Alvorada)',
                      style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: const BorderSide(color: AppTheme.primaryLight),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Nota de rodapé sobre o offline-first
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.wifi_off_rounded, size: 20, color: AppTheme.accent),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Modo Offline Habilitado: Seus pedidos são salvos no SQLite do aparelho e sincronizados ao retornar a internet.',
                            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
