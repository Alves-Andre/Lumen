import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/duo_widgets.dart';

/// Página "Sobre o Lumen" publicada junto com o Web App (web/sobre/index.html).
const helpPageUrl = 'https://lumen-devocional.pages.dev/sobre/';

/// Abre a página de ajuda.
///
/// * Web App: na mesma aba, ao lado do app (`<base href>/sobre/`); a página tem
///   o botão "Abrir o Lumen" para voltar. No iPhone (tela de início) continua
///   dentro do app instalado.
/// * Android: no navegador, sobre o app (o botão voltar retorna ao Lumen).
Future<void> openHelpPage(BuildContext context) async {
  final uri = kIsWeb ? Uri.base.removeFragment().resolve('sobre/') : Uri.parse(helpPageUrl);
  var ok = false;
  try {
    ok = await launchUrl(uri, webOnlyWindowName: '_self');
  } on Exception {
    ok = false;
  }
  if (!ok && context.mounted) {
    showDuoSnack(context, 'Não foi possível abrir a ajuda. Acesse $helpPageUrl');
  }
}
