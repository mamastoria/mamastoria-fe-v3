import 'dart:io';
import 'dart:async';

void main() async {
  print('================================================================');
  print('       AUTO WATCHER FOR FLUTTER WEB (HOT RESTART)       ');
  print('================================================================');
  print('Starting flutter run -d chrome --web-port=5000 ...');

  // Start flutter run
  // On Windows, 'flutter' is a batch file, so runInShell is safer.
  final process = await Process.start('flutter', [
    'run',
    '-d',
    'chrome',
    '--web-port=5000',
  ], runInShell: true);

  // Pipe stdout/stderr to console
  process.stdout.transform(SystemEncoding().decoder).listen((data) {
    stdout.write(data);
  });
  process.stderr.transform(SystemEncoding().decoder).listen((data) {
    stderr.write(data);
  });

  // Handle user input (so you can still press r/R/q manually)
  stdin.listen((data) {
    process.stdin.add(data);
  });

  // Setup file watcher on 'lib'
  print('Watching lib/ directory for changes...');
  final watcher = Directory('lib').watch(recursive: true);

  Timer? debounceTimer;
  final debounceDuration = Duration(milliseconds: 1000); // 1 second debounce

  watcher.listen((event) {
    // Only care about Modified events to avoid double firing on Create/Modify
    // But FileSystemEvent.modify is tricky, editors do weird things.
    // Just filter by .dart extension.
    if (event.path.endsWith('.dart')) {
      if (debounceTimer?.isActive ?? false) debounceTimer!.cancel();

      debounceTimer = Timer(debounceDuration, () {
        print('\n[AutoWatcher] File change detected: ${event.path}');
        print('[AutoWatcher] Triggering Hot Restart...');
        // Write 'R' to flutter process
        process.stdin.write('R');
      });
    }
  });

  final exitCode = await process.exitCode;
  print('Flutter process exited with code $exitCode');
  exit(exitCode);
}
