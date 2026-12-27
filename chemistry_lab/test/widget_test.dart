import 'package:flutter_test/flutter_test.dart';
import 'package:chemistry_lab/main.dart';

void main() {
  testWidgets('ChemistryLabApp builds', (WidgetTester tester) async {
    await tester.pumpWidget(const ChemistryLabApp());
    expect(find.byType(ChemistryLabApp), findsOneWidget);
  });
}
