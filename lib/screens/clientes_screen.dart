import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../data/database_helper.dart';
import '../models/cliente.dart';
import '../providers/pedido_provider.dart';
import '../theme/app_theme.dart';
import 'novo_pedido_screen.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  final _searchController = TextEditingController();
  List<Cliente> _clientes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarClientes();
  }

  void _carregarClientes([String? query]) async {
    setState(() => _isLoading = true);
    final list = await DatabaseHelper.instance.getClientes(query: query);
    setState(() {
      _clientes = list;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carteira de Clientes'),
      ),
      body: Column(
        children: [
          // BARRA DE PESQUISA
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _carregarClientes,
              decoration: InputDecoration(
                hintText: 'Buscar por nome, razão social, CNPJ ou cidade...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _carregarClientes();
                        },
                      )
                    : null,
              ),
            ),
          ),

          // LISTA DE CLIENTES
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _clientes.isEmpty
                    ? const Center(
                        child: Text(
                          'Nenhum cliente encontrado.',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _clientes.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final c = _clientes[index];
                          final percentualUtilizado = c.limiteCredito > 0
                              ? (c.saldoUtilizado / c.limiteCredito).clamp(0.0, 1.0)
                              : 0.0;
                          final saldoDisponivel = c.saldoDisponivel;

                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            c.nome,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            c.razaoSocial,
                                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: saldoDisponivel > 0
                                            ? const Color(0xFFECFDF5)
                                            : const Color(0xFFFEF2F2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        saldoDisponivel > 0 ? 'Crédito Ativo' : 'Limite Esgotado',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: saldoDisponivel > 0
                                              ? const Color(0xFF047857)
                                              : const Color(0xFFB91C1C),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),

                                // Detalhes (Cidade, Telefone, CNPJ)
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(c.cidade, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.phone_outlined, size: 14, color: AppTheme.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(c.telefone, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Barra de Limite de Crédito
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Disponível: ${currencyFormat.format(saldoDisponivel)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          'Limite: ${currencyFormat.format(c.limiteCredito)}',
                                          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    LinearProgressIndicator(
                                      value: percentualUtilizado,
                                      backgroundColor: const Color(0xFFF1F5F9),
                                      color: percentualUtilizado > 0.85
                                          ? Colors.red
                                          : AppTheme.primary,
                                      minHeight: 6,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // Botão Iniciar Pedido para este cliente
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      context.read<PedidoProvider>().selecionarCliente(c);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const NovoPedidoScreen()),
                                      );
                                    },
                                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 16, color: AppTheme.primary),
                                    label: const Text(
                                      'Iniciar Pedido para este Cliente',
                                      style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      side: const BorderSide(color: AppTheme.primaryLight),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
