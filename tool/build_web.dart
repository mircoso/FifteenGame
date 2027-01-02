// Builds the web app into build/web, including the offline service worker.
//
//   dart run tool/build_web.dart
//
// With --no-compile it only repeats the steps after `flutter build`, for
// example after a change to web_ads.json.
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
      'BingSiteAuth.xml',
      'og-image.png',
      'robots.txt',
      'sitemap.xml',
      'sw.js',
      'flutter.js',
      'flutter_service_worker.js',
    }.contains(path);

/// Google publishes no stable list of the servers AdSense uses, so any HTTPS
/// one must be allowed. Only the game page needs this; the other pages keep the
/// strict policy of web/_headers.
const _adHeaders = '''

/
  ! Content-Security-Policy
  Content-Security-Policy: default-src 'none'; script-src 'self' 'unsafe-inline' 'unsafe-eval' 'wasm-unsafe-eval' https:; style-src 'self' 'unsafe-inline' https:; img-src 'self' https: data: blob:; font-src 'self' data: https:; connect-src 'self' https:; frame-src https:; manifest-src 'self'; worker-src 'self'; base-uri 'self'; form-action 'none'; frame-ancestors 'none'
  ! Referrer-Policy
  Referrer-Policy: strict-origin-when-cross-origin
  ! Cross-Origin-Opener-Policy
  Cross-Origin-Opener-Policy: same-origin-allow-popups
''';

/// Writes the pages and headers with or without the ad banner. While
/// "enabled" is false in web_ads.json the site holds no trace of ads.
bool _applyAds() {
  final config = jsonDecode(
    File('web_ads.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final on = config['enabled'] as bool;
  if (on && !RegExp(r'^\d{6,}$').hasMatch(config['slot'] as String)) {
    stderr.writeln('web_ads.json: ads are enabled but "slot" is not a number.');
    exit(1);
  }
  final dropped = on ? 'no-ads' : 'ads';
  String open(String tag) => '(?:<!-- $tag -->|/\\* $tag \\*/)';
  final section = RegExp(
    '^ *${open(dropped)}\n.*?^ *${open('/$dropped')}\n',
    multiLine: true,
    dotAll: true,
  );
  final marker = RegExp('^ *${open('/?(?:no-)?ads')}\n', multiLine: true);

  String source(String path) =>
      File('web/$path').readAsStringSync().replaceAll('\r\n', '\n');
  for (final page in ['index.html', 'privacy/index.html']) {
    final html = source(page)
        .replaceAll(section, '')
        .replaceAll(marker, '')
        .replaceAllMapped(
          RegExp(r'\{\{(\w+)\}\}'),
          (m) => config[m[1]] as String,
        )
        .replaceFirst(r'$FLUTTER_BASE_HREF', '/');
    File('build/web/$page').writeAsStringSync(html);
  }
  File('build/web/_headers')
      .writeAsStringSync(source('_headers') + (on ? _adHeaders : ''));
  final script = File('build/web/ads.js');
  if (on) {
    script.writeAsStringSync(source('ads.js'));
  } else if (script.existsSync()) {
    script.deleteSync();
  }
  return on;
}

Future<void> _compile() async {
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
}

Future<void> main(List<String> args) async {
  if (!args.contains('--no-compile')) await _compile();
  final ads = _applyAds();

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
  stdout.writeln(
    'Service worker $version: ${cached.length} files offline, '
    'ads ${ads ? 'on' : 'off'}.',
  );
}
