class ItemPedido {
  final int? id;
  final String pedidoGuid;
  final int produtoId;
  final String descricao;
  final double quantidade;
  final double precoUnitario;
  final double desconto;
  final double subtotal;

  ItemPedido({
    this.id,
    required this.pedidoGuid,
    required this.produtoId,
    required this.descricao,
    required this.quantidade,
    required this.precoUnitario,
    this.desconto = 0.0,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pedido_guid': pedidoGuid,
      'produto_id': produtoId,
      'descricao': descricao,
      'quantidade': quantidade,
      'preco_unitario': precoUnitario,
      'desconto': desconto,
      'subtotal': subtotal,
    };
  }

  factory ItemPedido.fromMap(Map<String, dynamic> map) {
    return ItemPedido(
      id: map['id'] != null ? (map['id'] as int) : null,
      pedidoGuid: map['pedido_guid'] ?? '',
      produtoId: map['produto_id'] is int ? map['produto_id'] : int.parse(map['produto_id'].toString()),
      descricao: map['descricao'] ?? '',
      quantidade: (map['quantidade'] as num?)?.toDouble() ?? 1.0,
      precoUnitario: (map['preco_unitario'] as num?)?.toDouble() ?? 0.0,
      desconto: (map['desconto'] as num?)?.toDouble() ?? 0.0,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
