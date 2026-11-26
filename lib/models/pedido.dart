import 'item_pedido.dart';

class Pedido {
  final int? id;
  final String guid;
  final int clienteId;
  final String clienteNome;
  final DateTime dataPedido;
  final String status; // 'Pendente', 'Sincronizado', 'Cancelado'
  final String condicaoPagamento; // 'À Vista', '30 Dias', '30/60 Dias', 'Pix'
  final double totalBruto;
  final double totalDesconto;
  final double totalLiquido;
  final String observacoes;
  final int sincronizado; // 0 = Não, 1 = Sim
  final List<ItemPedido> itens;

  Pedido({
    this.id,
    required this.guid,
    required this.clienteId,
    required this.clienteNome,
    required this.dataPedido,
    this.status = 'Pendente',
    required this.condicaoPagamento,
    required this.totalBruto,
    this.totalDesconto = 0.0,
    required this.totalLiquido,
    this.observacoes = '',
    this.sincronizado = 0,
    this.itens = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'guid': guid,
      'cliente_id': clienteId,
      'cliente_nome': clienteNome,
      'data_pedido': dataPedido.toIso8601String(),
      'status': status,
      'condicao_pagamento': condicaoPagamento,
      'total_bruto': totalBruto,
      'total_desconto': totalDesconto,
      'total_liquido': totalLiquido,
      'observacoes': observacoes,
      'sincronizado': sincronizado,
    };
  }

  factory Pedido.fromMap(Map<String, dynamic> map, [List<ItemPedido> itens = const []]) {
    return Pedido(
      id: map['id'] != null ? (map['id'] as int) : null,
      guid: map['guid'] ?? '',
      clienteId: map['cliente_id'] is int ? map['cliente_id'] : int.parse(map['cliente_id'].toString()),
      clienteNome: map['cliente_nome'] ?? 'Cliente',
      dataPedido: DateTime.tryParse(map['data_pedido'] ?? '') ?? DateTime.now(),
      status: map['status'] ?? 'Pendente',
      condicaoPagamento: map['condicao_pagamento'] ?? 'À Vista',
      totalBruto: (map['total_bruto'] as num?)?.toDouble() ?? 0.0,
      totalDesconto: (map['total_desconto'] as num?)?.toDouble() ?? 0.0,
      totalLiquido: (map['total_liquido'] as num?)?.toDouble() ?? 0.0,
      observacoes: map['observacoes'] ?? '',
      sincronizado: map['sincronizado'] is int ? map['sincronizado'] : 0,
      itens: itens,
    );
  }
}
