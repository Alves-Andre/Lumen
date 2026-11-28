import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../constants/bible_constants.dart';
import '../../settings/app_settings.dart';
import '../app_database.dart';

class BibleSeedException implements Exception {
  const BibleSeedException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Livro como lido do JSON de uma versão.
class SeedBook {
  const SeedBook({
    required this.id,
    required this.name,
    required this.abbrev,
    required this.testament,
    required this.chapters,
  });

  final int id;
  final String name;
  final String abbrev;
  final String testament;

  /// `chapters[c][v]` = texto do versículo `v + 1` do capítulo `c + 1`.
  final List<List<String>> chapters;
}

/// Instala os textos bíblicos embarcados no app (só traduções livres: veja
/// [BibleTranslation.catalog]).
///
/// Cada instalação roda numa única transação — ou a tradução entra inteira,
/// ou nada muda — e termina reconstruindo o índice de busca.
class BibleSeedService {
  BibleSeedService(this._db, {AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AppDatabase _db;
  final AssetBundle _bundle;

  /// Instala [translation] a partir do arquivo embarcado ([BibleTranslation.assetPath]).
  /// Na web o arquivo é baixado do próprio site na primeira vez e fica em cache.
  Future<void> installBundled(BibleTranslation translation, {void Function(double progress)? onProgress}) async {
    if (!translation.isBundled) {
      throw BibleSeedException('A ${translation.abbrev} não está disponível no app.');
    }
    if (await _db.bibleDao.isInstalled(translation.code)) return;
    final String raw;
    try {
      raw = await _bundle.loadString(translation.assetPath, cache: false);
    } on Object {
      // Arquivo ausente vira FlutterError; falha de rede na web, exceção.
      throw BibleSeedException(
        'Não foi possível carregar o texto da ${translation.abbrev}. Verifique a internet e tente de novo.',
      );
    }
    await importJson(translation, raw, onProgress: onProgress);
  }

  /// Valida e grava [raw] como [translation].
  Future<void> importJson(
    BibleTranslation translation,
    String raw, {
    bool replace = false,
    void Function(double progress)? onProgress,
  }) async {
    // compute() envia só a função top-level e a string ao isolate; uma closure
    // aqui capturaria o contexto do método (incluindo a conexão do banco).
    final books = await compute(parseBibleJson, raw);
    validateBooks(books);

    if (!replace && await _db.bibleDao.isInstalled(translation.code)) {
      throw BibleSeedException('A ${translation.abbrev} já está instalada.');
    }

    await _db.transaction(() async {
      if (replace) {
        await (_db.delete(_db.verses)..where((v) => v.translation.equalsValue(translation))).go();
      }
      await _db.into(_db.installedTranslations).insertOnConflictUpdate(InstalledTranslationsCompanion.insert(
        code: translation.code,
        abbrev: translation.abbrev,
        fullName: translation.fullName,
      ));
      for (var i = 0; i < books.length; i++) {
        final book = books[i];
        await _db.batch((batch) {
          // Livros: o primeiro import define nomes e abreviações (insertOrIgnore).
          batch.insert(
            _db.books,
            BooksCompanion(
              id: Value(book.id),
              name: Value(book.name),
              abbrev: Value(book.abbrev),
              testament: Value(book.testament),
              chaptersCount: Value(book.chapters.length),
            ),
            mode: InsertMode.insertOrIgnore,
          );
          batch.insertAll(
            _db.verses,
            [
              for (var c = 0; c < book.chapters.length; c++)
                for (var v = 0; v < book.chapters[c].length; v++)
                  VersesCompanion(
                    translation: Value(translation),
                    bookId: Value(book.id),
                    chapter: Value(c + 1),
                    verse: Value(v + 1),
                    verseText: Value(book.chapters[c][v]),
                  ),
            ],
            mode: InsertMode.insertOrIgnore,
          );
        });
        onProgress?.call((i + 1) / books.length);
      }
    });
    await _db.rebuildSearchIndex();
  }

  /// Remove o texto de [translation] do aparelho. É preciso manter pelo menos
  /// uma tradução. Se ela era a da leitura ou a principal, as preferências
  /// voltam ao padrão. Recitativos já cadastrados guardam o próprio texto e
  /// não mudam.
  Future<void> removeTranslation(BibleTranslation translation) async {
    final installed = await _db.bibleDao.getInstalled();
    if (installed.length <= 1 && installed.contains(translation)) {
      throw const BibleSeedException('Mantenha pelo menos uma tradução instalada.');
    }
    await _db.transaction(() async {
      await (_db.delete(_db.verses)..where((v) => v.translation.equalsValue(translation))).go();
      await (_db.delete(_db.installedTranslations)..where((t) => t.code.equals(translation.code))).go();
      for (final key in [AppSettings.kTranslation, AppSettings.kPrimaryTranslation]) {
        if (await _db.settingsDao.getValue(key) == translation.code) await _db.settingsDao.removeValue(key);
      }
    });
    await _db.rebuildSearchIndex();
  }
}

/// Converte o JSON bruto. Função top-level para rodar em outro isolate.
///
/// Aceita dois formatos:
/// * `{"books": [{"id", "name", "abbrev", "testament", "chapters"}, ...]}`
/// * `[{"name", "chapters", "abbrev"?, "id"?}, ...]` em ordem canônica — o `id`
///   numérico vem da posição, o testamento é derivado (os 39 primeiros são AT)
///   e, sem `abbrev`, vale a abreviação canônica.
List<SeedBook> parseBibleJson(String raw) {
  final Object? root;
  try {
    root = jsonDecode(raw.startsWith('﻿') ? raw.substring(1) : raw);
  } on FormatException {
    throw const BibleSeedException('O arquivo selecionado não é um JSON válido.');
  }
  final List<dynamic> booksJson;
  if (root is List<dynamic>) {
    booksJson = root;
  } else if (root is Map<String, dynamic> && root['books'] is List<dynamic>) {
    booksJson = root['books'] as List<dynamic>;
  } else {
    throw const BibleSeedException('Formato não reconhecido: esperada uma lista de livros da Bíblia.');
  }
  final result = <SeedBook>[];
  for (var i = 0; i < booksJson.length; i++) {
    final book = booksJson[i];
    final name = book is Map<String, dynamic> ? book['name'] : null;
    final rawChapters = book is Map<String, dynamic> ? book['chapters'] : null;
    if (name is! String || rawChapters is! List<dynamic>) {
      throw BibleSeedException(
        'Formato não reconhecido: o ${i + 1}º livro do arquivo precisa de "name" (texto) e "chapters" (lista).',
      );
    }
    final chapters = <List<String>>[];
    for (var c = 0; c < rawChapters.length; c++) {
      final chapter = rawChapters[c];
      if (chapter is! List<dynamic>) {
        throw BibleSeedException('${name.trim()} ${c + 1}: o capítulo deveria ser uma lista de versículos.');
      }
      final verses = <String>[];
      for (var v = 0; v < chapter.length; v++) {
        final verse = chapter[v];
        if (verse is! String) {
          throw BibleSeedException(
            '${name.trim()} ${c + 1}:${v + 1}: o versículo deveria ser um texto, mas está em outro formato. '
            'O arquivo parece estar com defeito: baixe de novo ou use outro arquivo desta tradução.',
          );
        }
        verses.add(verse.trim());
      }
      chapters.add(verses);
    }
    result.add(
      SeedBook(
        // `id` pode faltar ou ser um código ("gn"): vale a posição canônica.
        id: book['id'] is int ? book['id'] as int : i + 1,
        name: name.trim(),
        abbrev: (book['abbrev'] is String ? (book['abbrev'] as String).trim() : null) ??
            (i < BibleConstants.bookAbbreviations.length ? BibleConstants.bookAbbreviations[i] : ''),
        testament: (book['testament'] is String ? (book['testament'] as String).trim().toUpperCase() : null) ??
            (i < BibleConstants.oldTestamentBooks ? 'AT' : 'NT'),
        chapters: chapters,
      ),
    );
  }
  return result;
}

/// Garante a integridade canônica antes de gravar qualquer coisa.
void validateBooks(List<SeedBook> books) {
  if (books.length != BibleConstants.totalBooks) {
    throw BibleSeedException('Esperados ${BibleConstants.totalBooks} livros, encontrados ${books.length}.');
  }
  final ids = books.map((b) => b.id).toSet();
  for (var id = BibleConstants.firstBookId; id <= BibleConstants.lastBookId; id++) {
    if (!ids.contains(id)) throw BibleSeedException('Livro com id $id ausente.');
  }
  var totalChapters = 0;
  for (final b in books) {
    if (b.testament != 'AT' && b.testament != 'NT') {
      throw BibleSeedException('${b.name}: testament deve ser "AT" ou "NT".');
    }
    if (b.chapters.isEmpty) throw BibleSeedException('${b.name}: sem capítulos.');
    for (var c = 0; c < b.chapters.length; c++) {
      if (b.chapters[c].isEmpty) throw BibleSeedException('${b.name} ${c + 1}: sem versículos.');
      if (b.chapters[c].any((v) => v.isEmpty)) {
        throw BibleSeedException('${b.name} ${c + 1}: versículo vazio.');
      }
    }
    final expected = BibleConstants.chaptersPerBook[b.id - 1];
    if (b.chapters.length != expected) {
      throw BibleSeedException(
        '${b.name} tem ${b.chapters.length} capítulos no arquivo, mas o esperado são $expected. '
        'O arquivo parece estar com defeito: baixe de novo ou use outro arquivo desta tradução.',
      );
    }
    totalChapters += b.chapters.length;
  }
  if (totalChapters != BibleConstants.totalChapters) {
    throw BibleSeedException('Esperados ${BibleConstants.totalChapters} capítulos, encontrados $totalChapters.');
  }
}
