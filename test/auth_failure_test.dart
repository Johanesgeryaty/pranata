import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pranata/core/errors/app_failure.dart';
import 'package:pranata/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('auth failures map to clear Indonesian messages', () async {
    final strings = await AppLocalizations.delegate.load(const Locale('id'));

    expect(
      appFailureMessage(
        strings,
        const AppFailure(AppFailureType.invalidCredentials),
      ),
      'Email atau kata sandi salah.',
    );
    expect(
      appFailureMessage(strings, const AppFailure(AppFailureType.network)),
      'Tidak ada koneksi. Periksa internet Anda lalu coba lagi.',
    );
    expect(
      appFailureMessage(strings, StateError('private server detail')),
      'Akun belum dapat diproses. Periksa data Anda lalu coba lagi.',
    );
  });
}
