// Writes docs/ and the store's legal text from lib/legal.dart: dart run tool/site.dart
import 'dart:convert';
import 'dart:io';

import 'package:quillby/legal.dart';

String esc(String s) => const HtmlEscape(HtmlEscapeMode.element).convert(s).replaceAllMapped(RegExp(r'https://\S+'), (m) => '<a href="${m[0]}">${m[0]}</a>');

String page(String title, String body) =>
    '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$title</title>
<meta name="description" content="Quillby is an original offline pin puzzle about a hedgehog rebuilding his tree home.">
<link rel="icon" href="icon.png">
<link rel="stylesheet" href="site.css">
</head>
<body>
<header><a href="index.html">Quillby</a><nav><a href="privacy.html">Privacy</a> <a href="terms.html">Terms</a></nav></header>
<main>
$body
</main>
</body>
</html>
''';

void main() {
  for (final (file, title, parts) in const [('privacy', 'Privacy Policy', privacyPolicy), ('terms', 'Terms of Use', terms)]) {
    final html = parts.map((p) => '<h2>${esc(p.$1)}</h2>\n<p>${esc(p.$2)}</p>').join('\n');
    File('docs/$file.html').writeAsStringSync(
      page('$title - $appTitle', '<h1>$title</h1>\n<p>App: $appTitle<br>Package name: $packageName<br>Effective date: $legalDate</p>\n$html'),
    );
    final text = '$title\n\nApp: $appTitle\nPackage name: $packageName\nEffective date: $legalDate\n\n${parts.map((p) => '${p.$1}\n${p.$2}').join('\n\n')}\n';
    File('store/$file.txt').writeAsStringSync(text);
    if (file == 'privacy') {
      for (final store in ['google_play', 'app_store']) {
        final f = File('store/listing/$store.md');
        f.writeAsStringSync('${f.readAsStringSync().split('## Privacy policy text').first}## Privacy policy text\n\n$text');
      }
    }
  }
  File('docs/index.html').writeAsStringSync(
    page(appTitle, '''
<img class="hero" src="feature.png" width="1024" height="500" alt="Quillby the hedgehog beside his tree home">
<h1>Pull the pins. Save the acorns.</h1>
<p>A storm wrecked Quillby's hollow tree. Solve 40 falling-physics puzzles and rebuild his home, one repair at a time.</p>
<p>No ads, no purchases, no data collection. Plays fully offline.</p>
<p><a href="$supportUrl">Questions and support</a></p>'''),
  );
}
