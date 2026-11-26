import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/cliente.dart';
import '../models/produto.dart';
import '../models/pedido.dart';
import '../models/item_pedido.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Armazenamento em memória para execução Web
  final List<Cliente> _webClientes = [];
  final List<Produto> _webProdutos = [];
  final List<Pedido> _webPedidos = [];
  final List<Map<String, dynamic>> _webSyncQueue = [];
  bool _webInitialized = false;

  DatabaseHelper._init();

  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDB('cacttus_mobile.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE clientes (
        id INTEGER PRIMARY KEY,
        nome TEXT NOT NULL,
        razao_social TEXT,
        cnpj_cpf TEXT,
        telefone TEXT,
        email TEXT,
        cidade TEXT,
        limite_credito REAL DEFAULT 0,
        saldo_utilizado REAL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE produtos (
        id INTEGER PRIMARY KEY,
        codigo_barras TEXT NOT NULL,
        descricao TEXT NOT NULL,
        preco_venda REAL NOT NULL,
        estoque REAL DEFAULT 0,
        unidade_medida TEXT DEFAULT 'UN',
        categoria TEXT DEFAULT 'Geral'
      )
    ''');

    await db.execute('''
      CREATE TABLE pedidos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        guid TEXT UNIQUE NOT NULL,
        cliente_id INTEGER NOT NULL,
        cliente_nome TEXT NOT NULL,
        data_pedido TEXT NOT NULL,
        status TEXT NOT NULL,
        condicao_pagamento TEXT NOT NULL,
        total_bruto REAL NOT NULL,
        total_desconto REAL DEFAULT 0,
        total_liquido REAL NOT NULL,
        observacoes TEXT,
        sincronizado INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE itens_pedido (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pedido_guid TEXT NOT NULL,
        produto_id INTEGER NOT NULL,
        descricao TEXT NOT NULL,
        quantidade REAL NOT NULL,
        preco_unitario REAL NOT NULL,
        desconto REAL DEFAULT 0,
        subtotal REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        guid TEXT UNIQUE NOT NULL,
        tipo TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        status TEXT DEFAULT 'Pendente',
        tentativas INTEGER DEFAULT 0,
        data_criacao TEXT NOT NULL
      )
    ''');

    await _seedInitialData(db);
  }

  List<Cliente> _getInitialClientes() {
    return [
      Cliente(
        id: 1,
        nome: 'Supermercado Central',
        razaoSocial: 'Comercial Alimentos Central Ltda',
        cnpjCpf: '12.345.678/0001-90',
        telefone: '(11) 98765-4321',
        email: 'compras@central.com.br',
        cidade: 'São Paulo - SP',
        limiteCredito: 15000.0,
        saldoUtilizado: 3200.0,
      ),
      Cliente(
        id: 2,
        nome: 'Padaria & Confeitaria Pão Dourado',
        razaoSocial: 'Padaria Pao Dourado ME',
        cnpjCpf: '98.765.432/0001-10',
        telefone: '(31) 99123-8899',
        email: 'paodourado@gmail.com',
        cidade: 'Belo Horizonte - MG',
        limiteCredito: 8000.0,
        saldoUtilizado: 1450.0,
      ),
      Cliente(
        id: 3,
        nome: 'Mercearia do Bairro',
        razaoSocial: 'Jose Silva Mercearia',
        cnpjCpf: '45.123.789/0001-55',
        telefone: '(41) 99888-7766',
        email: 'mercearia@silva.com',
        cidade: 'Curitiba - PR',
        limiteCredito: 5000.0,
        saldoUtilizado: 4900.0,
      ),
      Cliente(
        id: 4,
        nome: 'Restaurante Sabor & Arte',
        razaoSocial: 'Sabor e Arte Gastronomia Ltda',
        cnpjCpf: '33.222.111/0001-44',
        telefone: '(19) 98444-3322',
        email: 'financeiro@saborearte.com.br',
        cidade: 'Campinas - SP',
        limiteCredito: 25000.0,
        saldoUtilizado: 0.0,
      ),
    ];
  }

  List<Produto> _getInitialProdutos() {
    return [
      Produto(
        id: 101,
        codigoBarras: '7891000100103',
        descricao: 'Arroz Tipo 1 Cristal 5kg',
        precoVenda: 28.90,
        estoque: 140.0,
        unidadeMedida: 'FD',
        categoria: 'Alimentos',
      ),
      Produto(
        id: 102,
        codigoBarras: '7891000200202',
        descricao: 'Feijão Carioca Camil 1kg',
        precoVenda: 8.50,
        estoque: 230.0,
        unidadeMedida: 'FD',
        categoria: 'Alimentos',
      ),
      Produto(
        id: 103,
        codigoBarras: '7891000300301',
        descricao: 'Óleo de Soja Liza 900ml',
        precoVenda: 6.90,
        estoque: 85.0,
        unidadeMedida: 'CX',
        categoria: 'Alimentos',
      ),
      Produto(
        id: 104,
        codigoBarras: '7891000400400',
        descricao: 'Café Melitta Tradicional 500g',
        precoVenda: 19.90,
        estoque: 62.0,
        unidadeMedida: 'FD',
        categoria: 'Matinais',
      ),
      Produto(
        id: 105,
        codigoBarras: '7891000500509',
        descricao: 'Açúcar Refinado União 1kg',
        precoVenda: 4.80,
        estoque: 310.0,
        unidadeMedida: 'FD',
        categoria: 'Alimentos',
      ),
      Produto(
        id: 106,
        codigoBarras: '7891000600608',
        descricao: 'Detergente Líquido Ypê Neutro 500ml',
        precoVenda: 2.75,
        estoque: 195.0,
        unidadeMedida: 'CX',
        categoria: 'Limpeza',
      ),
      Produto(
        id: 107,
        codigoBarras: '7891000700707',
        descricao: 'Sabão em Pó Omo Lavagem Perfeita 1.6kg',
        precoVenda: 23.40,
        estoque: 45.0,
        unidadeMedida: 'CX',
        categoria: 'Limpeza',
      ),
    ];
  }

  Future<void> _seedInitialData(Database db) async {
    for (var c in _getInitialClientes()) {
      await db.insert('clientes', c.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (var p in _getInitialProdutos()) {
      await db.insert('produtos', p.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  void _ensureWebInitialized() {
    if (!_webInitialized) {
      _webClientes.addAll(_getInitialClientes());
      _webProdutos.addAll(_getInitialProdutos());
      _webInitialized = true;
    }
  }

  // Clientes
  Future<List<Cliente>> getClientes({String? query}) async {
    if (kIsWeb) {
      _ensureWebInitialized();
      if (query != null && query.trim().isNotEmpty) {
        final q = query.toLowerCase();
        return _webClientes.where((c) =>
          c.nome.toLowerCase().contains(q) ||
          c.razaoSocial.toLowerCase().contains(q) ||
          c.cnpjCpf.contains(q) ||
          c.cidade.toLowerCase().contains(q)
        ).toList();
      }
      return List.from(_webClientes);
    }

    final db = await database;
    if (query != null && query.trim().isNotEmpty) {
      final res = await db!.query(
        'clientes',
        where: 'nome LIKE ? OR razao_social LIKE ? OR cnpj_cpf LIKE ? OR cidade LIKE ?',
        whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
        orderBy: 'nome ASC',
      );
      return res.map((m) => Cliente.fromMap(m)).toList();
    }
    final res = await db!.query('clientes', orderBy: 'nome ASC');
    return res.map((m) => Cliente.fromMap(m)).toList();
  }

  // Produtos
  Future<List<Produto>> getProdutos({String? query, String? categoria}) async {
    if (kIsWeb) {
      _ensureWebInitialized();
      var list = List<Produto>.from(_webProdutos);
      if (query != null && query.trim().isNotEmpty) {
        final q = query.toLowerCase();
        list = list.where((p) => p.descricao.toLowerCase().contains(q) || p.codigoBarras.contains(q)).toList();
      }
      if (categoria != null && categoria != 'Todos') {
        list = list.where((p) => p.categoria == categoria).toList();
      }
      return list;
    }

    final db = await database;
    String? whereClause;
    List<dynamic> whereArgs = [];

    if (query != null && query.trim().isNotEmpty) {
      whereClause = '(descricao LIKE ? OR codigo_barras LIKE ?)';
      whereArgs.addAll(['%$query%', '%$query%']);
    }

    if (categoria != null && categoria != 'Todos') {
      if (whereClause != null) {
        whereClause += ' AND categoria = ?';
      } else {
        whereClause = 'categoria = ?';
      }
      whereArgs.add(categoria);
    }

    final res = await db!.query(
      'produtos',
      where: whereClause,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'descricao ASC',
    );
    return res.map((m) => Produto.fromMap(m)).toList();
  }

  // Salvar Pedido
  Future<void> salvarPedido(Pedido pedido) async {
    if (kIsWeb) {
      _ensureWebInitialized();
      _webPedidos.insert(0, pedido);

      // Baixa no estoque web
      for (var item in pedido.itens) {
        final idx = _webProdutos.indexWhere((p) => p.id == item.produtoId);
        if (idx >= 0) {
          final prod = _webProdutos[idx];
          final novoEstoque = (prod.estoque - item.quantidade).clamp(0.0, 999999.0);
          _webProdutos[idx] = Produto(
            id: prod.id,
            codigoBarras: prod.codigoBarras,
            descricao: prod.descricao,
            precoVenda: prod.precoVenda,
            estoque: novoEstoque,
            unidadeMedida: prod.unidadeMedida,
            categoria: prod.categoria,
          );
        }
      }

      // Inclusão na fila sync
      final payload = {
        'guid': pedido.guid,
        'clienteId': pedido.clienteId,
        'clienteNome': pedido.clienteNome,
        'dataPedido': pedido.dataPedido.toIso8601String(),
        'condicaoPagamento': pedido.condicaoPagamento,
        'totalLiquido': pedido.totalLiquido,
        'observacoes': pedido.observacoes,
        'itens': pedido.itens.map((i) => i.toMap()).toList(),
      };

      _webSyncQueue.add({
        'guid': pedido.guid,
        'tipo': 'PedidoVenda',
        'payload_json': jsonEncode(payload),
        'status': 'Pendente',
        'tentativas': 0,
        'data_criacao': DateTime.now().toIso8601String(),
      });
      return;
    }

    final db = await database;
    await db!.transaction((txn) async {
      await txn.insert('pedidos', pedido.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);

      for (var item in pedido.itens) {
        await txn.insert('itens_pedido', item.toMap());
        await txn.rawUpdate('''
          UPDATE produtos 
          SET estoque = MAX(0, estoque - ?) 
          WHERE id = ?
        ''', [item.quantidade, item.produtoId]);
      }

      final payload = {
        'guid': pedido.guid,
        'clienteId': pedido.clienteId,
        'clienteNome': pedido.clienteNome,
        'dataPedido': pedido.dataPedido.toIso8601String(),
        'condicaoPagamento': pedido.condicaoPagamento,
        'totalLiquido': pedido.totalLiquido,
        'observacoes': pedido.observacoes,
        'itens': pedido.itens.map((i) => i.toMap()).toList(),
      };

      await txn.insert('sync_queue', {
        'guid': pedido.guid,
        'tipo': 'PedidoVenda',
        'payload_json': jsonEncode(payload),
        'status': 'Pendente',
        'tentativas': 0,
        'data_criacao': DateTime.now().toIso8601String(),
      });
    });
  }

  // Buscar Histórico
  Future<List<Pedido>> getPedidos() async {
    if (kIsWeb) {
      _ensureWebInitialized();
      return List.from(_webPedidos);
    }

    final db = await database;
    final res = await db!.query('pedidos', orderBy: 'data_pedido DESC');
    List<Pedido> pedidos = [];
    for (var m in res) {
      final guid = m['guid'].toString();
      final itemsRes = await db.query('itens_pedido', where: 'pedido_guid = ?', whereArgs: [guid]);
      final itens = itemsRes.map((i) => ItemPedido.fromMap(i)).toList();
      pedidos.add(Pedido.fromMap(m, itens));
    }
    return pedidos;
  }

  // Fila de Sincronização
  Future<List<Map<String, dynamic>>> getSyncQueuePendentes() async {
    if (kIsWeb) {
      return _webSyncQueue.where((s) => s['status'] == 'Pendente').toList();
    }

    final db = await database;
    return await db!.query(
      'sync_queue',
      where: 'status = ?',
      whereArgs: ['Pendente'],
      orderBy: 'data_criacao ASC',
    );
  }

  Future<void> marcarPedidoSincronizado(String guid) async {
    if (kIsWeb) {
      final idxPedido = _webPedidos.indexWhere((p) => p.guid == guid);
      if (idxPedido >= 0) {
        final p = _webPedidos[idxPedido];
        _webPedidos[idxPedido] = Pedido(
          id: p.id,
          guid: p.guid,
          clienteId: p.clienteId,
          clienteNome: p.clienteNome,
          dataPedido: p.dataPedido,
          status: 'Sincronizado',
          condicaoPagamento: p.condicaoPagamento,
          totalBruto: p.totalBruto,
          totalDesconto: p.totalDesconto,
          totalLiquido: p.totalLiquido,
          observacoes: p.observacoes,
          sincronizado: 1,
          itens: p.itens,
        );
      }
      final idxQueue = _webSyncQueue.indexWhere((q) => q['guid'] == guid);
      if (idxQueue >= 0) {
        _webSyncQueue[idxQueue]['status'] = 'Sincronizado';
      }
      return;
    }

    final db = await database;
    await db!.update(
      'pedidos',
      {'sincronizado': 1, 'status': 'Sincronizado'},
      where: 'guid = ?',
      whereArgs: [guid],
    );
    await db.update(
      'sync_queue',
      {'status': 'Sincronizado'},
      where: 'guid = ?',
      whereArgs: [guid],
    );
  }

  Future<int> getQtdPedidosPendentes() async {
    if (kIsWeb) {
      return _webSyncQueue.where((s) => s['status'] == 'Pendente').length;
    }

    final db = await database;
    final res = await db!.rawQuery("SELECT COUNT(*) as qtd FROM sync_queue WHERE status = 'Pendente'");
    return Sqflite.firstIntValue(res) ?? 0;
  }
}
