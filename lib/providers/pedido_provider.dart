import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/database_helper.dart';
import '../models/cliente.dart';
import '../models/produto.dart';
import '../models/pedido.dart';
import '../models/item_pedido.dart';

class PedidoProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final Uuid _uuid = const Uuid();

  Cliente? _clienteSelecionado;
  final List<ItemPedido> _itens = [];
  String _condicaoPagamento = 'À Vista';
  String _observacoes = '';
  double _percentualDescontoGeral = 0.0;

  List<Pedido> _historicoPedidos = [];
  bool _isLoading = false;

  Cliente? get clienteSelecionado => _clienteSelecionado;
  List<ItemPedido> get itens => _itens;
  String get condicaoPagamento => _condicaoPagamento;
  String get observacoes => _observacoes;
  double get percentualDescontoGeral => _percentualDescontoGeral;
  List<Pedido> get historicoPedidos => _historicoPedidos;
  bool get isLoading => _isLoading;

  int get quantidadeItensTotal => _itens.fold(0, (prev, element) => prev + element.quantidade.toInt());

  double get totalBruto => _itens.fold(0.0, (prev, element) => prev + (element.quantidade * element.precoUnitario));

  double get totalDesconto => (totalBruto * (_percentualDescontoGeral / 100)) +
      _itens.fold(0.0, (prev, element) => prev + element.desconto);

  double get totalLiquido => (totalBruto - totalDesconto) > 0 ? (totalBruto - totalDesconto) : 0.0;

  void selecionarCliente(Cliente cliente) {
    _clienteSelecionado = cliente;
    notifyListeners();
  }

  void setCondicaoPagamento(String condicao) {
    _condicaoPagamento = condicao;
    notifyListeners();
  }

  void setObservacoes(String obs) {
    _observacoes = obs;
    notifyListeners();
  }

  void setDescontoGeral(double percentual) {
    _percentualDescontoGeral = percentual;
    notifyListeners();
  }

  void adicionarProduto(Produto produto, {double quantidade = 1.0, double desconto = 0.0}) {
    final index = _itens.indexWhere((i) => i.produtoId == produto.id);
    if (index >= 0) {
      final itemExistente = _itens[index];
      final novaQtd = itemExistente.quantidade + quantidade;
      final subtotal = (novaQtd * produto.precoVenda) - itemExistente.desconto;
      _itens[index] = ItemPedido(
        pedidoGuid: '',
        produtoId: produto.id,
        descricao: produto.descricao,
        quantidade: novaQtd,
        precoUnitario: produto.precoVenda,
        desconto: itemExistente.desconto,
        subtotal: subtotal > 0 ? subtotal : 0,
      );
    } else {
      final subtotal = (quantidade * produto.precoVenda) - desconto;
      _itens.add(ItemPedido(
        pedidoGuid: '',
        produtoId: produto.id,
        descricao: produto.descricao,
        quantidade: quantidade,
        precoUnitario: produto.precoVenda,
        desconto: desconto,
        subtotal: subtotal > 0 ? subtotal : 0,
      ));
    }
    notifyListeners();
  }

  void removerItem(int produtoId) {
    _itens.removeWhere((i) => i.produtoId == produtoId);
    notifyListeners();
  }

  void alterarQuantidade(int produtoId, double novaQtd) {
    if (novaQtd <= 0) {
      removerItem(produtoId);
      return;
    }
    final index = _itens.indexWhere((i) => i.produtoId == produtoId);
    if (index >= 0) {
      final item = _itens[index];
      final subtotal = (novaQtd * item.precoUnitario) - item.desconto;
      _itens[index] = ItemPedido(
        pedidoGuid: '',
        produtoId: item.produtoId,
        descricao: item.descricao,
        quantidade: novaQtd,
        precoUnitario: item.precoUnitario,
        desconto: item.desconto,
        subtotal: subtotal > 0 ? subtotal : 0,
      );
      notifyListeners();
    }
  }

  void limparCarrinho() {
    _clienteSelecionado = null;
    _itens.clear();
    _condicaoPagamento = 'À Vista';
    _observacoes = '';
    _percentualDescontoGeral = 0.0;
    notifyListeners();
  }

  Future<bool> finalizarPedido() async {
    if (_clienteSelecionado == null || _itens.isEmpty) {
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final guid = _uuid.v4();
      final itensComGuid = _itens.map((i) {
        return ItemPedido(
          pedidoGuid: guid,
          produtoId: i.produtoId,
          descricao: i.descricao,
          quantidade: i.quantidade,
          precoUnitario: i.precoUnitario,
          desconto: i.desconto,
          subtotal: i.subtotal,
        );
      }).toList();

      final pedido = Pedido(
        guid: guid,
        clienteId: _clienteSelecionado!.id,
        clienteNome: _clienteSelecionado!.nome,
        dataPedido: DateTime.now(),
        status: 'Pendente',
        condicaoPagamento: _condicaoPagamento,
        totalBruto: totalBruto,
        totalDesconto: totalDesconto,
        totalLiquido: totalLiquido,
        observacoes: _observacoes,
        sincronizado: 0,
        itens: itensComGuid,
      );

      await _db.salvarPedido(pedido);
      await carregarHistoricoPedidos();
      limparCarrinho();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> carregarHistoricoPedidos() async {
    _isLoading = true;
    notifyListeners();
    _historicoPedidos = await _db.getPedidos();
    _isLoading = false;
    notifyListeners();
  }
}
