import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../services/sync_service.dart';

class SyncProvider extends ChangeNotifier {
  final SyncService _syncService = SyncService();
  final DatabaseHelper _db = DatabaseHelper.instance;

  int _qtdPendentes = 0;
  bool _isSyncing = false;
  bool _isOnline = true;
  DateTime? _ultimaSincronizacao;
  String? _mensagemStatus;

  int get qtdPendentes => _qtdPendentes;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  DateTime? get ultimaSincronizacao => _ultimaSincronizacao;
  String? get mensagemStatus => _mensagemStatus;

  Future<void> inicializar() async {
    await atualizarContador();
    await testarConectividade();
  }

  Future<void> testarConectividade() async {
    _isOnline = await _syncService.verificarConexao();
    notifyListeners();
  }

  Future<void> atualizarContador() async {
    _qtdPendentes = await _db.getQtdPedidosPendentes();
    notifyListeners();
  }

  Future<Map<String, dynamic>> sincronizar(String tenantSlug, String token) async {
    _isSyncing = true;
    _mensagemStatus = 'Enviando pedidos para o Cacttus Cloud...';
    notifyListeners();

    try {
      final resultado = await _syncService.sincronizarTudo(
        tenantSlug: tenantSlug,
        token: token,
      );

      _ultimaSincronizacao = DateTime.now();
      _isOnline = true;
      _mensagemStatus = 'Sincronização concluída com sucesso!';
      await atualizarContador();

      _isSyncing = false;
      notifyListeners();
      return resultado;
    } catch (e) {
      _isOnline = false;
      _mensagemStatus = 'Falha de conexão. Pedidos continuam seguros no SQLite local.';
      _isSyncing = false;
      notifyListeners();
      return {'erro': e.toString()};
    }
  }
}
