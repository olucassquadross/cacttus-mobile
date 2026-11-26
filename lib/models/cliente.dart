class Cliente {
  final int id;
  final String nome;
  final String razaoSocial;
  final String cnpjCpf;
  final String telefone;
  final String email;
  final String cidade;
  final double limiteCredito;
  final double saldoUtilizado;

  Cliente({
    required this.id,
    required this.nome,
    required this.razaoSocial,
    required this.cnpjCpf,
    required this.telefone,
    required this.email,
    required this.cidade,
    required this.limiteCredito,
    required this.saldoUtilizado,
  });

  double get saldoDisponivel => limiteCredito - saldoUtilizado;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'razao_social': razaoSocial,
      'cnpj_cpf': cnpjCpf,
      'telefone': telefone,
      'email': email,
      'cidade': cidade,
      'limite_credito': limiteCredito,
      'saldo_utilizado': saldoUtilizado,
    };
  }

  factory Cliente.fromMap(Map<String, dynamic> map) {
    return Cliente(
      id: map['id'] is int ? map['id'] : int.parse(map['id'].toString()),
      nome: map['nome'] ?? '',
      razaoSocial: map['razao_social'] ?? '',
      cnpjCpf: map['cnpj_cpf'] ?? '',
      telefone: map['telefone'] ?? '',
      email: map['email'] ?? '',
      cidade: map['cidade'] ?? '',
      limiteCredito: (map['limite_credito'] as num?)?.toDouble() ?? 0.0,
      saldoUtilizado: (map['saldo_utilizado'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
