import 'package:flutter_test/flutter_test.dart';
import 'package:pranata/app.dart';

void main() {
  testWidgets('menampilkan tagline berbahasa Indonesia', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PranataApp());

    expect(find.text('Bantuan Hukum Terbuka & Ramah'), findsOneWidget);
  });
}
