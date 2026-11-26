import 'package:flutter_test/flutter_test.dart';
import 'package:cacttus_mobile/main.dart';

void main() {
  testWidgets('App initialization test', (WidgetTester tester) async {
    await tester.pumpWidget(const CacttusMobileApp());
    expect(find.text('Cacttus Força de Vendas'), findsOneWidget);
  });
}
