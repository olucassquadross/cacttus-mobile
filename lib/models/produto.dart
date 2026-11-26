class Produto {
  final int id;
  final String codigoBarras;
  final String descricao;
  final double precoVenda;
  final double estoque;
  final String unidadeMedida;
  final String categoria;

  Produto({
    required this.id,
    required this.codigoBarras,
    required this.descricao,
    required this.precoVenda,
    required this.estoque,
    required this.unidadeMedida,
    required this.categoria,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'codigo_barras': codigoBarras,
      'descricao': descricao,
      'preco_venda': precoVenda,
      'estoque': estoque,
      'unidade_medida': unidadeMedida,
      'categoria': categoria,
    };
  }

  factory Produto.fromMap(Map<String, dynamic> map) {
    return Produto(
      id: map['id'] is int ? map['id'] : int.parse(map['id'].toString()),
      codigoBarras: map['codigo_barras'] ?? '',
      descricao: map['descricao'] ?? '',
      precoVenda: (map['preco_venda'] as num?)?.toDouble() ?? 0.0,
      estoque: (map['estoque'] as num?)?.toDouble() ?? 0.0,
      unidadeMedida: map['unidade_medida'] ?? 'UN',
      categoria: map['categoria'] ?? 'Geral',
    );
  }
}
