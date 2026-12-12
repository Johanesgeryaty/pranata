import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pranata/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Beranda memfilter kasus dan navigasi tab menjaga state', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'mock_session_email': 'demo@example.com',
      'mock_session_name': 'Warga Demo',
      'mock_session_remember': true,
    });
    await tester.pumpWidget(const ProviderScope(child: PranataApp()));
    await tester.pumpAndSettle();

    expect(
      find.text('Halo Warga, Apa yang Sedang Membebani Pikiran Anda?'),
      findsOneWidget,
    );
    expect(find.text('Layanan Bantuan Terbuka'), findsOneWidget);

    final Finder debtFilter = find.widgetWithText(ChoiceChip, 'Pinjol & Utang');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(debtFilter);
    tester.widget<ChoiceChip>(debtFilter).onSelected!(true);
    await tester.pumpAndSettle();
    expect(
      find.text('Pinjaman Online Menagih Kasar & Teror Kontak'),
      findsOneWidget,
    );

    await tester.tap(find.text('Tanya AI').last);
    await tester.pumpAndSettle();
    expect(find.text('Fitur ini sedang disiapkan.'), findsOneWidget);

    await tester.tap(find.text('Beranda').last);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(debtFilter).selected, isTrue);
    expect(
      find.text('Pinjaman Online Menagih Kasar & Teror Kontak'),
      findsOneWidget,
    );
    expect(
      find.text('Sengketa Batas Tanah & Hak Waris Keluarga'),
      findsNothing,
    );
  });

  testWidgets('pengguna baru melihat onboarding dan dapat menuju login', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: PranataApp()));
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang di Pranata!'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sudah punya akun?\nAyo masuk ke aplikasi!'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Daftar Sekarang!'));
    await tester.tap(find.text('Daftar Sekarang!'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum punya akun?\nAyo daftarkan sekarang!'),
      findsOneWidget,
    );
  });
}
