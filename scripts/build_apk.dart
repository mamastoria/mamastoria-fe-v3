import 'dart:io';

void main() async {
  print('Building APK with environment variables from .env...');

  // Read .env file
  final envFile = File('.env');
  if (!envFile.existsSync()) {
    print('Error: .env file not found');
    exit(1);
  }

  final envContent = envFile.readAsStringSync();
  final envVars = <String>[];

  // Parse .env file (simple key=value parsing)
  for (final line in envContent.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

    final parts = trimmed.split('=');
    if (parts.length >= 2) {
      final key = parts[0].trim();
      final value = parts.sublist(1).join('=').trim();
      envVars.add('--dart-define=$key=$value');
    }
  }

  print('Environment variables to pass:');
  envVars.forEach((v) => print('  $v'));

  // Build APK
  final args = ['build', 'apk', '--release', ...envVars];

  print('\nRunning: flutter ${args.join(' ')}');

  final process = await Process.start('flutter', args, runInShell: true);

  // Pipe output
  process.stdout.transform(SystemEncoding().decoder).listen((data) {
    stdout.write(data);
  });
  process.stderr.transform(SystemEncoding().decoder).listen((data) {
    stderr.write(data);
  });

  final exitCode = await process.exitCode;
  print('Build completed with exit code: $exitCode');
  exit(exitCode);
}
