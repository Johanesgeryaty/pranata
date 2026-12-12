import 'dart:io';

void main() {
  final ProcessResult result = Process.runSync('git', <String>[
    'diff',
    '--cached',
    '--no-ext-diff',
    '--unified=0',
  ]);

  if (result.exitCode != 0) {
    stderr.writeln('Gagal membaca perubahan Git yang akan di-commit.');
    exitCode = 2;
    return;
  }

  final List<String> addedLines = (result.stdout as String)
      .split('\n')
      .where((String line) => line.startsWith('+') && !line.startsWith('+++'))
      .toList();
  final List<RegExp> secretPatterns = <RegExp>[
    RegExp(r'AIza[0-9A-Za-z_-]{35}'),
    RegExp(r'AKIA[0-9A-Z]{16}'),
    RegExp(r'gh[pousr]_[A-Za-z0-9]{30,}'),
    RegExp(r'sk-[A-Za-z0-9_-]{24,}'),
    RegExp(r'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'),
    RegExp(
      r'(?:api[_-]?key|client[_-]?secret|service[_-]?role|access[_-]?token)\s*[:=]\s*["\x27]?[A-Za-z0-9_./+=-]{24,}',
      caseSensitive: false,
    ),
  ];

  final List<String> matches = <String>[];
  for (final String line in addedLines) {
    if (secretPatterns.any((RegExp pattern) => pattern.hasMatch(line))) {
      matches.add(line.substring(1).trim());
    }
  }

  if (matches.isNotEmpty) {
    stderr.writeln('Pemindaian secret menemukan baris yang perlu diperiksa:');
    for (final String match in matches) {
      stderr.writeln('  $match');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln(
    'Pemindaian secret staged selesai: tidak ada pola yang cocok.',
  );
}
