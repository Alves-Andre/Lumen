import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/seed/bible_seed_service.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/duo_colors.dart';
import '../../../../core/widgets/duo_widgets.dart';
import '../../../bible/presentation/providers/bible_providers.dart';

enum _Action { read, primary, remove }

/// Configurações → Traduções da Bíblia: escolher a tradução de leitura e a
/// principal (recitativos), instalar as outras traduções livres do app e
/// remover as que não usa.
class TranslationsScreen extends ConsumerStatefulWidget {
  const TranslationsScreen({super.key});

  @override
  ConsumerState<TranslationsScreen> createState() => _TranslationsScreenState();
}

class _TranslationsScreenState extends ConsumerState<TranslationsScreen> {
  /// Tradução sendo instalada ou removida (uma por vez).
  String? _busy;
  double _progress = 0;

  Future<void> _set(String key, String value) => ref.read(settingsDaoProvider).setValue(key, value);

  void _refresh() => ref
    ..invalidate(availableTranslationsProvider)
    ..invalidate(allBooksProvider);

  Future<void> _install(BibleTranslation t) async {
    setState(() {
      _busy = t.code;
      _progress = 0;
    });
    try {
      await ref.read(bibleSeedServiceProvider).installBundled(
            t,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      _refresh();
      if (mounted) showDuoSnack(context, '${t.fullName} instalada.');
    } on BibleSeedException catch (e) {
      if (mounted) showDuoSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _remove(BibleTranslation t) async {
    final ok = await confirmDialog(
      context,
      title: 'Remover a ${t.abbrev}?',
      message: 'O texto da ${t.fullName} sai deste aparelho (libera cerca de 5 MB). '
          'Suas leituras, anotações e recitativos não são afetados. Você pode instalar de novo quando quiser.',
      confirmLabel: 'Remover',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = t.code);
    try {
      await ref.read(bibleSeedServiceProvider).removeTranslation(t);
      _refresh();
      if (mounted) showDuoSnack(context, '${t.abbrev} removida.');
    } on BibleSeedException catch (e) {
      if (mounted) showDuoSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _onAction(BibleTranslation t, _Action action) async {
    switch (action) {
      case _Action.read:
        await _set(AppSettings.kTranslation, t.code);
      case _Action.primary:
        await _set(AppSettings.kPrimaryTranslation, t.code);
        if (mounted) showDuoSnack(context, 'Novos recitativos usarão a ${t.abbrev}.');
      case _Action.remove:
        await _remove(t);
    }
  }

  Widget _spinner() => SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2.5, value: _progress == 0 ? null : _progress),
      );

  @override
  Widget build(BuildContext context) {
    final c = DuoColors.of(context);
    final installed = ref.watch(availableTranslationsProvider).value ?? const <BibleTranslation>[];
    final reading = ref.watch(readingTranslationProvider);
    final primary = ref.watch(primaryTranslationProvider);
    final available = [
      for (final t in BibleTranslation.catalog)
        if (!installed.contains(t)) t,
    ];
    const title = TextStyle(fontWeight: FontWeight.w800);

    return Scaffold(
      appBar: AppBar(title: const Text('Traduções da Bíblia')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'A tradução de leitura aparece no leitor e na busca (dá para trocar também pelo topo do leitor). '
            'A principal é usada no texto dos novos recitativos.',
            style: TextStyle(color: c.textMuted, height: 1.4),
          ),
          const SizedBox(height: 20),
          SectionTitle('Instaladas (${installed.length})'),
          DuoCard(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Column(
              children: [
                for (final t in installed)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    leading: DuoIconBadge(icon: Icons.menu_book_rounded, tone: c.success, size: 40),
                    title: Text('${t.abbrev} · ${t.fullName}', style: title),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (t == reading) DuoChip(label: 'Leitura', tone: c.primary, icon: Icons.chrome_reader_mode_rounded),
                          if (t == primary) DuoChip(label: 'Recitativos', tone: c.gold, icon: Icons.record_voice_over_rounded),
                          Text(t.language, style: TextStyle(color: c.textFaint, fontSize: 12)),
                        ],
                      ),
                    ),
                    trailing: _busy == t.code
                        ? _spinner()
                        : PopupMenuButton<_Action>(
                            tooltip: 'Opções da ${t.abbrev}',
                            onSelected: (a) => _onAction(t, a),
                            itemBuilder: (_) => [
                              if (t != reading)
                                const PopupMenuItem(value: _Action.read, child: Text('Usar na leitura')),
                              if (t != primary)
                                const PopupMenuItem(value: _Action.primary, child: Text('Usar nos recitativos')),
                              if (installed.length > 1)
                                const PopupMenuItem(value: _Action.remove, child: Text('Remover do aparelho')),
                            ],
                          ),
                    onTap: t == reading ? null : () => _onAction(t, _Action.read),
                  ),
              ],
            ),
          ),
          if (available.isNotEmpty) ...[
            const SizedBox(height: 8),
            const SectionTitle('Disponíveis'),
            DuoCard(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                children: [
                  for (final t in available)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      leading: DuoIconBadge(icon: Icons.download_rounded, tone: c.primary, size: 40),
                      title: Text('${t.abbrev} · ${t.fullName}', style: title),
                      subtitle: Text(t.language, style: TextStyle(color: c.textFaint, fontSize: 12)),
                      trailing: _busy == t.code
                          ? _spinner()
                          : TextButton(onPressed: _busy == null ? () => _install(t) : null, child: const Text('Instalar')),
                      onTap: _busy == null ? () => _install(t) : null,
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          const SectionTitle('Créditos e licenças'),
          DuoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final t in BibleTranslation.catalog) ...[
                  Text(t.fullName, style: title),
                  const SizedBox(height: 4),
                  Text(t.credit, style: TextStyle(color: c.textMuted, fontSize: 12, height: 1.4)),
                  if (t != BibleTranslation.catalog.last) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'O Lumen traz apenas traduções de domínio público ou de licença livre. '
            'Outras traduções dependem de autorização das editoras.',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textFaint, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}
