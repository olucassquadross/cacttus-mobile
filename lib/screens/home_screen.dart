import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/pedido_provider.dart';
import '../providers/sync_provider.dart';
import '../theme/app_theme.dart';
import 'clientes_screen.dart';
import 'catalogo_screen.dart';
import 'novo_pedido_screen.dart';
import 'pedidos_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SyncProvider>().inicializar();
      context.read<PedidoProvider>().carregarHistoricoPedidos();
    });
  }

  void _executarSincronizacao() async {
    final auth = context.read<AuthProvider>();
    final sync = context.read<SyncProvider>();

    if (auth.vendedor == null) return;

    final res = await sync.sincronizar(
      auth.vendedor!.tenantSlug,
      auth.vendedor!.token,
    );

    if (mounted) {
      context.read<PedidoProvider>().carregarHistoricoPedidos();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(sync.mensagemStatus ?? 'Sincronização concluída!'),
          backgroundColor: res.containsKey('erro') ? AppTheme.accent : AppTheme.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sync = context.watch<SyncProvider>();
    final pedido = context.watch<PedidoProvider>();

    final totalVendidoHoje = pedido.historicoPedidos.fold(0.0, (prev, p) => prev + p.totalLiquido);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/cacttus-logo.png',
              height: 28,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            Container(width: 1, height: 22, color: AppTheme.border),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    auth.vendedor?.nome ?? 'Vendedor Cacttus',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Instância: ${auth.vendedor?.tenantSlug ?? "alvorada"}',
                    style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.normal),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Botão Logout
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppTheme.textSecondary, size: 20),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await sync.inicializar();
          await pedido.carregarHistoricoPedidos();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // BANNER DE CONEXÃO & FILA DE SINCRONIZAÇÃO
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: sync.qtdPendentes > 0 ? const Color(0xFFFEF9C3) : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: sync.qtdPendentes > 0 ? const Color(0xFFFDE047) : const Color(0xFFBBF7D0),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      sync.qtdPendentes > 0 ? Icons.cloud_upload_outlined : Icons.cloud_done_rounded,
                      color: sync.qtdPendentes > 0 ? AppTheme.accentDark : AppTheme.cacttusGreen,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sync.qtdPendentes > 0
                                ? '${sync.qtdPendentes} pedido(s) pendente(s) no aparelho'
                                : 'Todos os pedidos sincronizados',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: sync.qtdPendentes > 0 ? const Color(0xFF854D0E) : const Color(0xFF14532D),
                            ),
                          ),
                          Text(
                            sync.isOnline ? 'Conexão com servidor ERP ativa' : 'Operando em modo Offline',
                            style: TextStyle(
                              fontSize: 11,
                              color: sync.qtdPendentes > 0 ? const Color(0xFFA16207) : const Color(0xFF166534),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (sync.qtdPendentes > 0)
                      ElevatedButton(
                        onPressed: sync.isSyncing ? null : _executarSincronizacao,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentDark,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: sync.isSyncing
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text('Enviar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // CARD DE MÉTRICAS DO DIA
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF003A64), Color(0xFF0072BC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'DESEMPENHO HOJE',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Icon(Icons.trending_up_rounded, color: Colors.white, size: 20),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currencyFormat.format(totalVendidoHoje),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildMetricChip(
                          icon: Icons.receipt_long_rounded,
                          label: '${pedido.historicoPedidos.length} Pedidos',
                        ),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                          icon: Icons.verified_user_outlined,
                          label: 'PostgreSQL Isolado',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // TÍTULO ATALHOS RÁPIDOS
              const Text(
                'Operações de Campo',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              // GRID DE BOTÕES DE AÇÃO
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
                children: [
                  _buildActionCard(
                    context,
                    title: 'Novo Pedido',
                    subtitle: 'Emitir pedido de venda',
                    icon: Icons.add_shopping_cart_rounded,
                    color: AppTheme.primary,
                    badgeCount: pedido.itens.isNotEmpty ? pedido.quantidadeItensTotal : null,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const NovoPedidoScreen()));
                    },
                  ),
                  _buildActionCard(
                    context,
                    title: 'Clientes',
                    subtitle: 'Limites e cobrança',
                    icon: Icons.people_alt_rounded,
                    color: AppTheme.primaryLight,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientesScreen()));
                    },
                  ),
                  _buildActionCard(
                    context,
                    title: 'Catálogo',
                    subtitle: 'Preços & Estoque',
                    icon: Icons.inventory_2_rounded,
                    color: AppTheme.cacttusGreen,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogoScreen()));
                    },
                  ),
                  _buildActionCard(
                    context,
                    title: 'Histórico',
                    subtitle: 'Pedidos emitidos',
                    icon: Icons.history_rounded,
                    color: AppTheme.accentDark,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PedidosScreen()));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // BOTÃO RÁPIDO DE SINCRONIZAÇÃO GERAL
              OutlinedButton.icon(
                onPressed: sync.isSyncing ? null : _executarSincronizacao,
                icon: const Icon(Icons.sync_rounded, color: AppTheme.primary),
                label: Text(
                  sync.isSyncing ? 'Sincronizando com o ERP...' : 'Forçar Sincronização Agora',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primary),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppTheme.primaryLight),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    int? badgeCount,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  if (badgeCount != null && badgeCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
