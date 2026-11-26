import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/app/app.dart';

void main() {
  testWidgets('Orenji App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const OrenjiApp());
    expect(find.byType(OrenjiApp), findsOneWidget);
  });
}
