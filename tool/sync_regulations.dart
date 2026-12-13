import 'dart:io';
import 'dart:convert';

const source = 'supabase/functions/_shared/legal/regulations.json';
const destination = 'assets/legal/regulations.json';

Future<void> main(List<String> args) async {
  final checkOnly = args.contains('--check');
  final sourceFile = File(source);
  final destinationFile = File(destination);
  final sourceBytes = await sourceFile.readAsBytes();
  final parsed = jsonDecode(String.fromCharCodes(sourceBytes));
  if (parsed is! List) {
    stderr.writeln('Sumber regulations.json harus berupa array.');
    exitCode = 1;
    return;
  }
  final expected = '${const JsonEncoder.withIndent('  ').convert(parsed)}\n';
  if (checkOnly) {
    if (!await destinationFile.exists() || await destinationFile.readAsString() != expected) {
      stderr.writeln('$destination tidak sinkron dengan $source. Jalankan dart run tool/sync_regulations.dart.');
      exitCode = 1;
    }
    return;
  }
  await destinationFile.writeAsString(expected);
}
