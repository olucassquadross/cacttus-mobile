import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/pedido_provider.dart';
import '../providers/sync_provider.dart';
import '../theme/app_theme.dart';
import 'clientes_screen.dart';
import 'catalogo_screen.dart';
import 'pedidos_screen.dart';

class NovoPedidoScreen extends StatefulWidget {
  const NovoPedidoScreen({super.key});

  @override
  State<NovoPedidoScreen> createState() => _NovoPedidoScreenState();
}

class _NovoPedidoScreenState extends State<NovoPedidoScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  final _obsController = TextEditingController();
  final _descontoController = TextEditingController(text: '0');

  final List<String> _condicoes = ['À Vista', '30 Dias', '30/60 Dias', 'Pix Antecipado'];

  @override
  void dispose() {
    _obsController.dispose();
    _descontoController.dispose();
    super.dispose();
  }

  void _finalizarPedido() async {
    final pedidoProvider = context.read<PedidoProvider>();

    if (pedidoProvider.clienteSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione o cliente para este pedido.')),
      );
      return;
    }

    if (pedidoProvider.itens.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione ao menos um produto ao carrinho.')),
      );
      return;
    }

    pedidoProvider.setObservacoes(_obsController.text);
    final desc = double.tryParse(_descontoController.text) ?? 0.0;
    pedidoProvider.setDescontoGeral(desc);

    final sucesso = await pedidoProvider.finalizarPedido();

    if (sucesso && mounted) {
      context.read<SyncProvider>().atualizarContador();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Text('🎉', style: TextStyle(fontSize: 26)),
              SizedBox(width: 10),
              Text('Pedido Gravado!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'O pedido foi salvo com sucesso no banco de dados SQLite local deste aparelho.',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: Color(0xFF047857), size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Status: Pendente na fila de sincronização. Será transmitido automaticamente para o Cacttus Cloud.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF065F46), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context); // Volta para Home
              },
              child: const Text('Voltar ao Início'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const PedidosScreen()),
                );
              },
              child: const Text('Ver Meus Pedidos'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pedidoProvider = context.watch<PedidoProvider>();
    final cliente = pedidoProvider.clienteSelecionado;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Pedido de Venda'),
        actions: [
          if (pedidoProvider.itens.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
              tooltip: 'Limpar Carrinho',
              onPressed: () {
                pedidoProvider.limparCarrinho();
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // SEÇÃO 1: CLIENTE SELECIONADO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CLIENTE DO PEDIDO',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientesScreen()));
                        },
                        icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                        label: Text(cliente == null ? 'Selecionar' : 'Alterar'),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (cliente != null) ...[
                    Text(
                      cliente.nome,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${cliente.razaoSocial} • ${cliente.cidade}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Limite Disponível: ${currencyFormat.format(cliente.saldoDisponivel)}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryDark),
                    ),
                  ] else ...[
                    InkWell(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientesScreen()));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: const Row(
                          children: [
                            Icon(Icons.person_add_alt_1_outlined, color: AppTheme.primary),
                            SizedBox(width: 10),
                            Text(
                              'Toque aqui para escolher o cliente...',
                              style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // SEÇÃO 2: ITENS DO CARRINHO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ITENS DO PEDIDO (${pedidoProvider.itens.length})',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogoScreen()));
                        },
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                        label: const Text('Adicionar Item'),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (pedidoProvider.itens.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            const Icon(Icons.remove_shopping_cart_outlined, size: 36, color: AppTheme.textSecondary),
                            const SizedBox(height: 8),
                            const Text(
                              'Nenhum item adicionado ao pedido.',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogoScreen()));
                              },
                              icon: const Icon(Icons.search_rounded, size: 16),
                              label: const Text('Abrir Catálogo de Produtos'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: pedidoProvider.itens.length,
                      separatorBuilder: (context, index) => const Divider(height: 16, color: Color(0xFFF1F5F9)),
                      itemBuilder: (context, index) {
                        final item = pedidoProvider.itens[index];

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.descricao,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${currencyFormat.format(item.precoUnitario)} un',
                                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),

                            // Controles de Quantidade (- 1 +)
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
                                  color: AppTheme.textSecondary,
                                  onPressed: () {
                                    pedidoProvider.alterarQuantidade(item.produtoId, item.quantidade - 1);
                                  },
                                ),
                                Text(
                                  '${item.quantidade.toInt()}',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                                  color: AppTheme.primary,
                                  onPressed: () {
                                    pedidoProvider.alterarQuantidade(item.produtoId, item.quantidade + 1);
                                  },
                                ),
                              ],
                            ),

                            // Subtotal do Item
                            SizedBox(
                              width: 80,
                              child: Text(
                                currencyFormat.format(item.subtotal),
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // SEÇÃO 3: CONDIÇÃO DE PAGAMENTO & DESCONTO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CONDIÇÃO DE PAGAMENTO',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: pedidoProvider.condicaoPagamento,
                    items: _condicoes.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) pedidoProvider.setCondicaoPagamento(val);
                    },
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'DESCONTO GERAL (%)',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _descontoController,
                              keyboardType: TextInputType.number,
                              onChanged: (val) {
                                final d = double.tryParse(val) ?? 0.0;
                                pedidoProvider.setDescontoGeral(d);
                              },
                              decoration: const InputDecoration(
                                suffixText: '%',
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'OBSERVAÇÕES DO PEDIDO',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _obsController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'ex: Entregar após as 14h, descarregar nos fundos...',
                      contentPadding: EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // TOTALIZADOR
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Bruto:', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                      Text(currencyFormat.format(pedidoProvider.totalBruto), style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Descontos:', style: TextStyle(color: Colors.red, fontSize: 13)),
                      Text('- ${currencyFormat.format(pedidoProvider.totalDesconto)}',
                          style: const TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Líquido:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(
                        currencyFormat.format(pedidoProvider.totalLiquido),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // BOTÃO FINALIZAR PEDIDO
            ElevatedButton.icon(
              onPressed: pedidoProvider.isLoading ? null : _finalizarPedido,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text(
                pedidoProvider.isLoading ? 'Salvando...' : 'Finalizar Pedido (Gravação Offline)',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
