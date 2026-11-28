import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/database/seed/bible_seed_service.dart';
import '../core/providers/app_providers.dart';
import '../core/providers/database_providers.dart';
import '../core/theme/duo_colors.dart';
import '../core/widgets/duo_button.dart';
import '../core/widgets/duo_widgets.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/auth/presentation/screens/auth_screen.dart';
import '../features/auth/presentation/screens/new_password_screen.dart';
import '../features/auth/presentation/screens/onboarding_profile_screen.dart';
import '../features/bible/presentation/providers/bible_providers.dart';
import '../features/dashboard/presentation/providers/home_widget_sync.dart';
import '../features/sync/presentation/sync_controller.dart';

/// Segura o app até tudo estar pronto e então libera o [child] (router):
///
/// 1. com a nuvem configurada: nova senha (link de recuperação), login (ou
///    "continuar sem conta"), preparação da conta e perfil (onboarding);
/// 2. ao menos uma tradução da Bíblia instalada (na primeira abertura a
///    Bíblia Livre, embarcada no app, é instalada automaticamente).
///
/// Tudo é decidido com dados locais, então o app abre na hora mesmo offline;
/// só o primeiro login num aparelho novo consulta a nuvem (com limite de tempo).
class StartupGate extends ConsumerWidget {
  const StartupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(cloudEnabledProvider)) {
      final blocker = _accountStep(ref);
      if (blocker != null) return blocker;
    }

    final installed = ref.watch(availableTranslationsProvider);
    final c = DuoColors.of(context);
    return installed.when(
      data: (translations) {
        if (translations.isEmpty) return const _InstallBible();
        // Lembretes, widget e sincronização rodam em segundo plano; falhas não bloqueiam o app.
        ref
          ..watch(notificationSyncProvider)
          ..watch(homeWidgetSyncProvider)
          ..watch(syncControllerProvider);
        return child;
      },
      loading: () => const _Splash(),
      error: (error, _) => _Centered([
        DuoIconBadge(icon: Icons.error_outline_rounded, tone: c.danger, size: 88),
        const SizedBox(height: 24),
        Text(
          'Não foi possível abrir o banco de dados',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text('$error', textAlign: TextAlign.center, style: TextStyle(color: c.textMuted)),
        const SizedBox(height: 24),
        DuoButton(label: 'Tentar novamente', onPressed: () => ref.invalidate(availableTranslationsProvider)),
      ]),
    );
  }

  /// Tela de conta que precisa aparecer antes do app, ou `null` se está tudo pronto.
  Widget? _accountStep(WidgetRef ref) {
    if (ref.watch(passwordRecoveryProvider)) return const _Standalone(NewPasswordScreen());

    final userAsync = ref.watch(authUserProvider);
    if (!userAsync.hasValue) return const _Splash();
    final user = userAsync.value;

    if (user == null) {
      final guest = ref.watch(guestModeProvider);
      if (!guest.hasValue) return const _Splash();
      return guest.value! ? null : const _Standalone(AuthScreen());
    }

    final setup = ref.watch(accountSetupProvider(user.id));
    if (setup.isLoading) return const _Splash(message: 'Preparando sua conta…');

    final profile = ref.watch(userProfileProvider(user.id));
    if (!profile.hasValue) return const _Splash();
    if (profile.value == null) {
      return _Standalone(OnboardingProfileScreen(userId: user.id, email: user.email));
    }
    return null;
  }
}

/// Tela fora do router com o próprio Navigator (para diálogos e teclado).
class _Standalone extends StatelessWidget {
  const _Standalone(this.screen);

  final Widget screen;

  @override
  Widget build(BuildContext context) => Navigator(
        pages: [MaterialPage<void>(child: screen)],
        onDidRemovePage: (_) {},
      );
}

class _Centered extends StatelessWidget {
  const _Centered(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
      );
}

class _Splash extends StatelessWidget {
  const _Splash({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) => _Centered([
        Image.asset('assets/branding/lumen_mark.png', width: 120),
        const SizedBox(height: 16),
        Text('Lumen', style: Theme.of(context).textTheme.headlineMedium),
        if (message != null) ...[
          const SizedBox(height: 12),
          Text(message!, style: TextStyle(color: DuoColors.of(context).textMuted)),
        ],
      ]);
}

/// Primeira abertura (ou depois da atualização que removeu as traduções não
/// livres): instala a Bíblia Livre, embarcada no app. Leva alguns segundos;
/// na web, o arquivo vem do próprio site e precisa de internet só desta vez.
class _InstallBible extends ConsumerStatefulWidget {
  const _InstallBible();

  @override
  ConsumerState<_InstallBible> createState() => _InstallBibleState();
}

class _InstallBibleState extends ConsumerState<_InstallBible> {
  double _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _install();
  }

  Future<void> _install() async {
    setState(() {
      _error = null;
      _progress = 0;
    });
    try {
      await ref.read(bibleSeedServiceProvider).installBundled(
            BibleTranslation.preferredPrimary,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      ref
        ..invalidate(availableTranslationsProvider)
        ..invalidate(allBooksProvider);
    } on BibleSeedException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on Exception catch (e) {
      if (mounted) setState(() => _error = 'Não foi possível preparar a Bíblia: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = DuoColors.of(context);
    final error = _error;
    return _Centered([
      Image.asset('assets/branding/lumen_mark.png', width: 110),
      const SizedBox(height: 16),
      Text('Preparando a Bíblia', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text(
        '${BibleTranslation.preferredPrimary.fullName} · só na primeira vez',
        textAlign: TextAlign.center,
        style: TextStyle(color: c.textMuted),
      ),
      const SizedBox(height: 24),
      if (error == null) ...[
        SizedBox(
          width: 220,
          child: LinearProgressIndicator(
            value: _progress == 0 ? null : _progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ] else ...[
        Text(error, textAlign: TextAlign.center, style: TextStyle(color: c.danger.fill, fontWeight: FontWeight.w700)),
        const SizedBox(height: 20),
        DuoButton(label: 'Tentar novamente', onPressed: _install),
      ],
    ]);
  }
}
