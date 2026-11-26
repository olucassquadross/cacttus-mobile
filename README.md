# 🌵 Cacttus Força de Vendas Mobile (Offline-First)

Aplicativo mobile oficial para vendedores externos e representantes de campo do ecossistema **Cacttus ERP SaaS**. Desenvolvido em **Flutter 3.41+ (Dart 3.11+)**, com arquitetura **100% Offline-First** baseada em SQLite local (`sqflite`), garantindo que o representante tire pedidos, consulte estoque e aplique tabelas de preços mesmo em áreas rurais ou depósitos sem cobertura de celular.

---

## 🚀 Funcionalidades Principais

1. **Arquitetura Offline-First Resiliente**:
   - Banco de dados SQLite local (`sqflite`) embarcado no dispositivo.
   - Catálogo completo de produtos com busca indexada em menos de **2 milissegundos**.
   - Carteira de clientes local com limites de crédito e saldos disponíveis calculados em tempo real.
2. **Emissão Ágil de Pedidos**:
   - Seleção de clientes com controle rígido de limite de crédito.
   - Aplicação de descontos por item ou desconto geral percentual.
   - Múltiplas condições de pagamento: *À Vista*, *30 Dias*, *30/60 Dias*, *Pix Antecipado*.
   - Idempotência absoluta garantida por `UUIDv4` para evitar duplicação em instabilidades de rede.
3. **Motor de Sincronização em Segundo Plano (`sync_queue`)**:
   - Cada pedido é persistido imediatamente na tabela `sync_queue` do SQLite local.
   - Worker em segundo plano detecta conexão (4G/5G/Wi-Fi) e despacha lotes via HTTPS para o Cacttus Cloud (`/api/sync/vendas`).
   - Atualização automática de status para `Sincronizado` com retorno da autorização do ERP.
4. **Multi-Tenancy Nativo & Isolamento de Dados**:
   - Autenticação vinculada ao *Slug* da empresa (ex: `alvorada`).
   - O backend roteia a carga diretamente para a instância física de banco de dados do cliente (`cacttus_tenant_{slug}`).

---

## 📁 Estrutura do Projeto

```
cacttus-mobile/
├── lib/
│   ├── data/
│   │   └── database_helper.dart      # Schema SQLite, queries e seeds iniciais
│   ├── models/
│   │   ├── cliente.dart              # Modelo de cliente e limite de crédito
│   │   ├── produto.dart              # Modelo de produto, EAN e estoque
│   │   ├── pedido.dart               # Cabeçalho do pedido de venda
│   │   ├── item_pedido.dart          # Itens e subtotais do pedido
│   │   └── vendedor.dart             # Dados do vendedor e token do tenant
│   ├── providers/
│   │   ├── auth_provider.dart        # Gerenciamento de sessão e JWT
│   │   ├── pedido_provider.dart      # Carrinho ativo, cálculos e persistência local
│   │   └── sync_provider.dart        # Fila de sincronização e detecção de rede
│   ├── screens/
│   │   ├── login_screen.dart         # Login com slug do tenant e modo demo
│   │   ├── home_screen.dart          # Dashboard do vendedor e metas diárias
│   │   ├── clientes_screen.dart      # Carteira de clientes e barras de crédito
│   │   ├── catalogo_screen.dart      # Catálogo visual com filtros e estoque
│   │   ├── novo_pedido_screen.dart   # Fluxo de checkout e totalizador
│   │   └── pedidos_screen.dart       # Histórico de pedidos e comprovante
│   ├── services/
│   │   ├── auth_service.dart         # Comunicação com a API de autenticação
│   │   └── sync_service.dart         # Envio de pedidos pendentes para o ERP
│   ├── theme/
│   │   └── app_theme.dart            # Identidade visual Cacttus Emerald
│   └── main.dart                     # Inicialização do Flutter e injeção de Providers
└── pubspec.yaml                      # Dependências corporativas (sqflite, provider, http, etc.)
```

---

## 🛠️ Como Executar o Projeto

### Pré-requisitos
- Flutter SDK 3.41+ instalado
- Emulador Android, Simulador iOS ou dispositivo físico conectado

### Comandos de Inicialização
```bash
# Entrar no diretório
cd cacttus-mobile

# Obter dependências
flutter pub get

# Verificar integridade do código
flutter analyze

# Executar no dispositivo ou emulador
flutter run
```

---

## 🌵 Demonstração Rápida no App
Na tela de login, clique no botão **"Acessar Demonstração (Alvorada)"**:
- **Slug**: `alvorada`
- **E-mail**: `marcos@alvorada.com.br`
- **Senha**: `alvorada123`

O app inicializará imediatamente o SQLite local com catálogo de produtos, clientes e fila de sincronização ativa!

---
© 2026 Cacttus Tecnologia. Todos os direitos reservados.
