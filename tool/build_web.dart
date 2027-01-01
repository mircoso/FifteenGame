// Builds the web app into build/web, including the offline service worker.
//
//   dart run tool/build_web.dart
import 'dart:convert';
import 'dart:io';

/// Not needed offline, or chosen at run time (CanvasKit has one build per
/// browser family; see web/flutter_bootstrap.js).
bool _skip(String path) =>
    path.startsWith('canvaskit/') ||
    path.startsWith('.') ||
    path.endsWith('.map') ||
    const {
      '_headers',
      'sw.js',
      'flutter.js',
      'flutter_service_worker.js',
    }.contains(path);

Future<void> main() async {
  final build = await Process.start(
    'flutter',
    [
      'build',
      'web',
      '--release',
      '--csp',
      '--no-web-resources-cdn',
      '--no-wasm-dry-run',
    ],
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await build.exitCode != 0) exit(1);

  final root = Directory('build/web');
  final files = <String, File>{
    for (final f in root.listSync(recursive: true).whereType<File>())
      f.path.substring(root.path.length + 1).replaceAll(r'\', '/'): f,
  };
  final paths = files.keys.toList()..sort();

  // FNV-1a over every path and content: same files, same version.
  var hash = 0xcbf29ce484222325;
  void mix(List<int> bytes) {
    for (final b in bytes) {
      hash = (hash ^ b) * 0x100000001b3;
    }
  }

  final template = File('tool/sw.template.js').readAsStringSync();
  mix(utf8.encode(template));
  for (final path in paths.where((p) => p != 'sw.js')) {
    mix(utf8.encode(path));
    mix(files[path]!.readAsBytesSync());
  }
  final version = BigInt.from(hash).toUnsigned(64).toRadixString(16);

  // The host serves index.html at the address of its folder.
  final cached = [
    for (final p in paths.where((p) => !_skip(p)))
      p == 'index.html' ? './' : p.replaceFirst(RegExp(r'/index\.html$'), '/'),
  ];
  File('${root.path}/sw.js').writeAsStringSync(
    template
        .replaceFirst('__VERSION__', version)
        .replaceFirst(
          '__FILES__',
          const JsonEncoder.withIndent('  ').convert(cached),
        ),
  );
  stdout.writeln('Service worker $version: ${cached.length} files offline.');
}
