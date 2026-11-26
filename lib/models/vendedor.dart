class Vendedor {
  final int id;
  final String nome;
  final String email;
  final String tenantSlug;
  final String token;

  Vendedor({
    required this.id,
    required this.nome,
    required this.email,
    required this.tenantSlug,
    required this.token,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'tenant_slug': tenantSlug,
      'token': token,
    };
  }

  factory Vendedor.fromMap(Map<String, dynamic> map) {
    return Vendedor(
      id: map['id'] is int ? map['id'] : int.parse(map['id'].toString()),
      nome: map['nome'] ?? '',
      email: map['email'] ?? '',
      tenantSlug: map['tenant_slug'] ?? '',
      token: map['token'] ?? '',
    );
  }
}
