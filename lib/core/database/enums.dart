import 'package:flutter/foundation.dart' show immutable;

/// Tradução da Bíblia. Só entram no app traduções livres (domínio público ou
/// licença aberta), embarcadas em `assets/bibles/<code>.json` e instaladas no
/// banco com um toque. Persistida pelo [code] em `verses.translation` e nas
/// preferências.
@immutable
class BibleTranslation {
  const BibleTranslation({
    required this.code,
    required this.abbrev,
    required this.fullName,
    this.language = 'Português',
    this.credit = '',
  });

  final String code;
  final String abbrev;
  final String fullName;
  final String language;

  /// Crédito e licença exibidos no app (exigência da licença, quando houver).
  final String credit;

  /// Arquivo embarcado com o texto (lista de 66 livros com "name" e "chapters").
  String get assetPath => 'assets/bibles/$code.json';

  /// Faz parte do [catalog] (as demais vieram de versões antigas do app e são
  /// removidas na atualização).
  bool get isBundled => fromCatalog(code) != null;

  static const blivre = BibleTranslation(
    code: 'blivre',
    abbrev: 'BLIVRE',
    fullName: 'Bíblia Livre',
    credit: 'Bíblia Livre (BLIVRE), Copyright © 2018 Diego Santos, Mario Sérgio e Marco Teles. '
        'Atualizada a partir da tradução de 1819 de João Ferreira de Almeida (Textus Receptus). '
        'Licença Creative Commons Atribuição 4.0 (creativecommons.org/licenses/by/4.0). '
        'Texto obtido em eBible.org (porbr2018); apenas colchetes de edição foram retirados.',
  );
  static const kjv = BibleTranslation(
    code: 'kjv',
    abbrev: 'KJV',
    fullName: 'King James Version',
    language: 'Inglês',
    credit: 'King James Version (texto padronizado de 1769). Domínio público. Texto obtido em eBible.org (eng-kjv).',
  );
  static const rv1909 = BibleTranslation(
    code: 'rv1909',
    abbrev: 'RV1909',
    fullName: 'Reina-Valera 1909',
    language: 'Espanhol',
    credit: 'Santa Biblia Reina-Valera 1909. Domínio público. Texto obtido em eBible.org (spaRV1909).',
  );

  /// Traduções disponíveis no app, na ordem exibida.
  static const List<BibleTranslation> catalog = [blivre, kjv, rv1909];

  /// Instalada na primeira abertura e usada nos recitativos quando o usuário
  /// não escolheu outra.
  static const BibleTranslation preferredPrimary = blivre;

  static BibleTranslation? fromCatalog(String code) {
    for (final t in catalog) {
      if (t.code == code) return t;
    }
    return null;
  }

  /// Tradução registrada no banco ([code] + nome gravado na instalação).
  factory BibleTranslation.stored({required String code, required String abbrev, required String fullName}) =>
      fromCatalog(code) ?? BibleTranslation(code: code, abbrev: abbrev, fullName: fullName);

  /// Escolhe a tradução principal entre as instaladas: a escolhida, senão a
  /// [preferredPrimary], senão a primeira. `null` se nada estiver instalado.
  static BibleTranslation? pickPrimary(List<BibleTranslation> installed, String? chosenCode) {
    if (installed.isEmpty) return null;
    for (final t in installed) {
      if (t.code == chosenCode) return t;
    }
    return installed.contains(preferredPrimary) ? preferredPrimary : installed.first;
  }

  @override
  bool operator ==(Object other) => other is BibleTranslation && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => abbrev;
}

/// Origem do registro de leitura. Persistido como `'app'` / `'physical_bible'`.
enum ReadingSource {
  app('app', 'No aplicativo'),
  physicalBible('physical_bible', 'Bíblia física');

  const ReadingSource(this.value, this.label);

  final String value;
  final String label;

  static ReadingSource fromValue(String value) =>
      values.firstWhere((e) => e.value == value, orElse: () => ReadingSource.app);
}

/// Persistido pelo nome do enum: `'pending'` / `'recited'`.
enum RecitativeStatus {
  pending('A recitar'),
  recited('Recitado');

  const RecitativeStatus(this.label);

  final String label;
}

/// Persistido pelo nome do enum: `'active'` / `'answered'`.
enum PrayerStatus {
  active('Em oração'),
  answered('Respondida');

  const PrayerStatus(this.label);

  final String label;
}

/// Persistido pelo rótulo em português (ex.: `'Família'`).
enum PrayerCategory {
  family('Família'),
  church('Igreja'),
  personal('Pessoal'),
  intercession('Intercessão'),
  gratitude('Gratidão');

  const PrayerCategory(this.label);

  final String label;

  static PrayerCategory fromLabel(String label) =>
      values.firstWhere((e) => e.label == label, orElse: () => PrayerCategory.personal);
}
