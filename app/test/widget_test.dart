import 'package:flutter_test/flutter_test.dart';
import 'package:play/main.dart';

void main() {
  testWidgets('Carrega tela inicial do play', (WidgetTester tester) async {
    await tester.pumpWidget(const MeuApp());
    expect(find.text('Destaque do Catálogo'), findsOneWidget);
  });
}
