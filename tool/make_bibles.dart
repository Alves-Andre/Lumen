// Gera assets/bibles/<codigo>.json a partir dos arquivos VPL do eBible.org.
//
// Só traduções livres (domínio público ou licença aberta) entram no app:
//   blivre  ← https://eBible.org/Scriptures/porbr2018_vpl.zip  (CC BY 4.0)
//   kjv     ← https://eBible.org/Scriptures/eng-kjv_vpl.zip    (domínio público)
//   rv1909  ← https://eBible.org/Scriptures/spaRV1909_vpl.zip  (domínio público)
//
// Uso (descompacte os zips numa pasta qualquer):
//   dart run tool/make_bibles.dart <pasta-com-os-vpl>
//
// Ajustes no texto:
// * colchetes de palavras acrescentadas pelo tradutor saem, as palavras ficam
//   ("para [que eu saiba]" → "para que eu saiba"), e o ¶ de parágrafo da KJV também;
// * livros apócrifos (presentes no arquivo da KJV) são ignorados;
// * versículos vazios no fim de um capítulo (diferença de numeração: o texto
//   está no capítulo seguinte, como em Jonas 1:17 → 2:1 na RV1909) saem.
import 'dart:convert';
import 'dart:io';

const _sources = {
  'blivre': 'porbr2018_vpl.txt',
  'kjv': 'eng-kjv_vpl.txt',
  'rv1909': 'spaRV1909_vpl.txt',
};

/// Códigos dos 66 livros nos arquivos VPL, na ordem canônica.
const _codes = [
  'GEN', 'EXO', 'LEV', 'NUM', 'DEU', 'JOS', 'JDG', 'RUT', '1SA', '2SA', '1KI', '2KI', '1CH', '2CH', 'EZR', //
  'NEH', 'EST', 'JOB', 'PSA', 'PRO', 'ECC', 'SOL', 'ISA', 'JER', 'LAM', 'EZE', 'DAN', 'HOS', 'JOE', 'AMO', //
  'OBA', 'JON', 'MIC', 'NAH', 'HAB', 'ZEP', 'HAG', 'ZEC', 'MAL', 'MAT', 'MAR', 'LUK', 'JOH', 'ACT', 'ROM', //
  '1CO', '2CO', 'GAL', 'EPH', 'PHI', 'COL', '1TH', '2TH', '1TI', '2TI', 'TIT', 'PHM', 'HEB', 'JAM', '1PE', //
  '2PE', '1JO', '2JO', '3JO', 'JUD', 'REV',
];

/// Nomes em português (o app é em português; valem para todas as traduções).
const _names = [
  'Gênesis', 'Êxodo', 'Levítico', 'Números', 'Deuteronômio', 'Josué', 'Juízes', 'Rute', '1 Samuel', //
  '2 Samuel', '1 Reis', '2 Reis', '1 Crônicas', '2 Crônicas', 'Esdras', 'Neemias', 'Ester', 'Jó', 'Salmos', //
  'Provérbios', 'Eclesiastes', 'Cânticos', 'Isaías', 'Jeremias', 'Lamentações de Jeremias', 'Ezequiel', //
  'Daniel', 'Oséias', 'Joel', 'Amós', 'Obadias', 'Jonas', 'Miquéias', 'Naum', 'Habacuque', 'Sofonias', 'Ageu', //
  'Zacarias', 'Malaquias', 'Mateus', 'Marcos', 'Lucas', 'João', 'Atos', 'Romanos', '1 Coríntios', //
  '2 Coríntios', 'Gálatas', 'Efésios', 'Filipenses', 'Colossenses', '1 Tessalonicenses', '2 Tessalonicenses', //
  '1 Timóteo', '2 Timóteo', 'Tito', 'Filemom', 'Hebreus', 'Tiago', '1 Pedro', '2 Pedro', '1 João', '2 João', //
  '3 João', 'Judas', 'Apocalipse',
];

const _chaptersPerBook = [
  50, 40, 27, 36, 34, 24, 21, 4, 31, 24, 22, 25, 29, 36, 10, 13, 10, 42, 150, 31, 12, 8, 66, 52, 5, 48, 12, 14, //
  3, 9, 1, 4, 7, 3, 3, 3, 2, 14, 4, 28, 16, 24, 21, 28, 16, 16, 13, 6, 6, 4, 4, 5, 3, 6, 4, 3, 1, 13, 5, 5, 3, 5, //
  1, 1, 1, 22,
];

final _line = RegExp(r'^(\w{3}) (\d+):(\d+) ?(.*)$');

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Uso: dart run tool/make_bibles.dart <pasta-com-os-vpl>');
    exit(64);
  }
  final out = Directory('assets/bibles')..createSync(recursive: true);
  for (final MapEntry(key: code, value: fileName) in _sources.entries) {
    final file = Directory(args.single)
        .listSync(recursive: true)
        .whereType<File>()
        .firstWhere((f) => f.uri.pathSegments.last == fileName, orElse: () => throw 'Não achei $fileName');
    final books = _convert(file.readAsLinesSync());
    final target = File('${out.path}/$code.json')..writeAsStringSync(jsonEncode(books));
    stdout.writeln('$code: ${target.lengthSync() ~/ 1024} KB');
  }
}

List<Map<String, Object>> _convert(List<String> lines) {
  // livro → capítulo → versículo → texto
  final text = <String, Map<int, Map<int, String>>>{};
  for (final raw in lines) {
    final m = _line.firstMatch(raw.replaceFirst('﻿', ''));
    if (m == null) continue;
    final book = m[1]!;
    if (!_codes.contains(book)) continue; // apócrifos
    // ¶ (KJV) marca início de parágrafo.
    final verse = m[4]!.replaceAll(RegExp(r'[\[\]¶]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
    text.putIfAbsent(book, () => {}).putIfAbsent(int.parse(m[2]!), () => {})[int.parse(m[3]!)] = verse;
  }

  return [
    for (var b = 0; b < _codes.length; b++)
      {
        'name': _names[b],
        'chapters': _chapters(_codes[b], text[_codes[b]] ?? const {}, _chaptersPerBook[b]),
      },
  ];
}

List<List<String>> _chapters(String book, Map<int, Map<int, String>> chapters, int expected) {
  if (chapters.length != expected) throw '$book: ${chapters.length} capítulos (esperado $expected)';
  return [
    for (var c = 1; c <= expected; c++) _verses('$book $c', chapters[c] ?? (throw '$book $c ausente')),
  ];
}

List<String> _verses(String ref, Map<int, String> verses) {
  final last = verses.keys.reduce((a, b) => a > b ? a : b);
  final list = [for (var v = 1; v <= last; v++) verses[v] ?? (throw '$ref:$v ausente')];
  while (list.isNotEmpty && list.last.isEmpty) {
    list.removeLast();
  }
  final empty = list.indexWhere((v) => v.isEmpty);
  if (list.isEmpty || empty >= 0) throw '$ref:${empty + 1} vazio';
  return list;
}
