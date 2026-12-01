<p align="center">
  <img src="assets/branding/lumen_icon.png" alt="Lumen" width="120" />
</p>

<h1 align="center">Lumen</h1>

<p align="center">
  Vida devocional cristã, offline: leitura da Bíblia, ofensiva diária, recitativos e caderno de oração.<br/>
  Pensado para as práticas da Congregação Cristã no Brasil (CCB).
</p>

---

## Baixar e instalar (Android)

**[⬇️ Baixar o Lumen 1.3.0 para Android (APK, 27 MB)](apk/Lumen-1.3.0-android.apk)**

1. No celular, abra o link acima e toque em **Download** (ou em "View raw").
2. Abra o arquivo baixado. O Android vai pedir para **permitir a instalação de apps desconhecidos** pelo navegador ou gerenciador de arquivos: permita só para esta instalação.
3. Toque em **Instalar** e abra o Lumen.

> Serve para celulares Android 7.0 ou mais novos, de 64 bits (praticamente todos os aparelhos de 2017 em diante).
> Para atualizar, instale o APK novo por cima do antigo: seus dados são mantidos.

## Traduções da Bíblia

O Lumen traz **apenas traduções livres**, de domínio público ou com licença aberta, já dentro do app. Na primeira abertura, a **Bíblia Livre** é instalada automaticamente em alguns segundos. Depois disso, tudo funciona sem internet. No site, o texto é baixado do próprio site nessa primeira vez e fica guardado no navegador.

| Tradução | Idioma | Licença |
|---|---|---|
| **BLIVRE**: Bíblia Livre (atualizada a partir de Almeida 1819, Textus Receptus) | Português | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). © 2018 Diego Santos, Mario Sérgio e Marco Teles |
| **KJV**: King James Version (texto de 1769) | Inglês | Domínio público |
| **RV1909**: Reina-Valera 1909 | Espanhol | Domínio público |

Os textos vêm do [eBible.org](https://ebible.org/Scriptures/) (`porbr2018`, `eng-kjv` e `spaRV1909`).

Em **Configurações → Traduções da Bíblia** é possível:
- instalar as outras traduções com um toque;
- escolher a tradução de **leitura**, que também pode ser trocada no topo do leitor;
- escolher a **principal**, usada no texto dos novos recitativos (por padrão, a Bíblia Livre);
- remover traduções que você não usa.

Remover uma tradução não afeta leituras, anotações nem recitativos. A mesma tela mostra os créditos exigidos pelas licenças.

> **Atualizando de versões até a 1.2:** essas versões importavam arquivos `.json` de outras traduções (ARC, NVI, NTLH…), protegidas por direitos autorais. A atualização remove esses textos do aparelho e instala a Bíblia Livre. Leituras, anotações, recitativos (que guardam o próprio texto) e o resto dos dados continuam intactos.

## Funcionalidades

**Bíblia**
- Bíblia Livre (português), King James Version (inglês) e Reina-Valera 1909 (espanhol), embarcadas no app e com troca rápida no leitor.
- Leitura com ajuste de fonte e temas Claro, Sépia, Escuro ou Automático.
- Busca por palavras que ignora acentos e maiúsculas e aceita palavras incompletas ("past" encontra "pastores"); o resultado abre o capítulo no versículo.
- Tocar num versículo: copiar, criar nota devocional ou salvar como recitativo.
- "Concluir e ir para o próximo" sem interromper a leitura; o resumo da sessão aparece ao parar.
- Registro retroativo (outra data ou Bíblia física), com vários capítulos de uma vez.

**Constância**
- Ofensiva diária com Escudos: a cada 15 dias seguidos de leitura, 1 escudo; cada escudo protege a ofensiva num dia sem leitura (cumulativos).
- Histórico em calendário com dias lidos, escudos usados e dias com devocional.
- Jornada Bíblica: capítulos lidos no ciclo, média dos últimos 14 dias e previsão de término.
- Planos de leitura opcionais: Bíblia em 1 ou 2 anos, Novo Testamento em 90 dias, Evangelhos em 30 dias, Salmos e Provérbios em 31 dias.

**Recitativos (Culto de Jovens e Menores)**
- Cadastro com o texto da tradução principal preenchido automaticamente, data do culto, comum congregação e observações.
- Modo treino em 3 níveis, com palavras ocultas reveladas ao toque.
- Lembranças "Há N anos, neste dia, você recitou…".

**Oração e devocional**
- Caderno de oração com "Orei hoje (+1)" e orações respondidas com testemunho.
- Diário com as anotações feitas durante a leitura.

**Outros**
- Widget na tela inicial (Android) com ofensiva, escudos, leitura de hoje e próximo recitativo.
- Lembrete diário de leitura e notificações de lembranças, todos locais.
- Backup e restauração em `.json`.
- Modo escuro e paleta própria "Céu & Linho" / "Noite".
- Login opcional (e-mail/senha ou Google) com sincronização offline-first entre aparelhos; sem conta, tudo fica só no aparelho.
- Web App instalável (PWA) para iPhone, com o banco funcionando offline no navegador.

## Conta e sincronização (opcional)

Com o Supabase configurado, o app pede login na primeira abertura (com a opção **Continuar sem conta**). Depois, faz três perguntas rápidas (nome, idade e igreja) e sincroniza leituras, ciclos, planos, recitativos, orações e notas entre aparelhos. O app continua abrindo na hora e funcionando 100% offline; a nuvem só recebe as alterações quando há internet.

Passo a passo (SQL, Google OAuth, URLs de retorno e builds): **[docs/supabase-setup.md](docs/supabase-setup.md)**. O esquema do banco na nuvem, com RLS, está em [`supabase/schema.sql`](supabase/schema.sql).

## Web App (iPhone)

O mesmo código roda no navegador como PWA. No iPhone, abra o endereço no Safari e toque em **Compartilhar → Adicionar à Tela de Início**. O banco é SQLite em WebAssembly (`web/sqlite3.wasm` e `web/drift_worker.js`, gerados por `tool/setup_web.ps1`) e os dados ficam no próprio navegador. Na web não há lembretes por notificação nem widget.

O site também tem uma página de ajuda estática em `/sobre` (e `/help`), em [`web/sobre/`](web/sobre/index.html), que explica o app com capturas de tela.

### Deploy automático (Cloudflare Pages)

Cada push na `main` roda o workflow [`deploy-web.yml`](.github/workflows/deploy-web.yml): testes, `flutter build web` com as chaves do Supabase e publicação no Cloudflare Pages. Também dá para rodar à mão em **Actions → Deploy web → Run workflow**.

Configuração única no GitHub, no environment **`prod`** (**Settings → Environments → prod**):

| Tipo | Nome | Valor |
|---|---|---|
| Secret | `CLOUDFLARE_API_TOKEN` | Token criado em *Cloudflare → My Profile → API Tokens*, com a permissão **Account → Cloudflare Pages → Edit** |
| Secret | `CLOUDFLARE_ACCOUNT_ID` | ID da conta (aparece na lateral do painel *Workers & Pages*) |
| Secret | `SUPABASE_URL` | O mesmo valor do `supabase.json` local |
| Secret | `SUPABASE_ANON_KEY` | O mesmo valor do `supabase.json` local |
| Variable | `CLOUDFLARE_PROJECT_NAME` | Nome do projeto no Cloudflare Pages |

Build manual, se precisar (publique a pasta `build/web`):

```bash
flutter build web --release --dart-define-from-file=supabase.json
```

## Tecnologias

| Área | Escolha |
|---|---|
| Framework | Flutter 3.50 (Dart 3.14), Material 3 (`material_ui`) |
| Estado | Riverpod 3 (`riverpod_generator`) |
| Banco local | Drift + SQLite, com índice FTS5 para a busca |
| Navegação | go_router (`StatefulShellRoute`, 4 abas) |
| Notificações | flutter_local_notifications + timezone |
| Widget | home_widget (provider nativo em Kotlin) |
| Backup | share_plus + file_picker |
| Nuvem (opcional) | Supabase (Auth + PostgreSQL com RLS), connectivity_plus, uuid |
| Web | Drift WASM (SQLite em WebAssembly, OPFS/IndexedDB) |

## Estrutura

```
lib/
├── app/                 # MaterialApp, abas e portão de inicialização (login, perfil, Bíblia)
├── core/
│   ├── database/        # Tabelas Drift, DAOs, conexão nativa/web, instalação das Bíblias, migrações
│   ├── backup/          # Exportar/importar JSON
│   ├── cloud/           # Chaves e inicialização do Supabase
│   ├── notifications/   # Lembretes locais
│   ├── providers/       # Banco, preferências, sincronização de notificações
│   ├── router/          # Rotas (go_router)
│   ├── settings/        # Preferências do usuário
│   ├── theme/           # Paletas e tema
│   ├── utils/           # Datas, referências bíblicas, formatação
│   └── widgets/         # Componentes visuais (botões 3D, cards…)
└── features/
    ├── auth/            # Login (e-mail e Google), perfil (onboarding), nova senha
    ├── bible/           # Livros, leitor, busca, leitura retroativa
    ├── dashboard/       # Aba Hoje e widget da tela inicial
    ├── reading_plan/    # Ofensiva, projeção, planos, histórico
    ├── recitatives/     # Recitativos, treino, lembranças
    ├── prayer/          # Caderno de oração e calendário de leituras
    ├── devotions/       # Anotações devocionais
    ├── settings/        # Configurações
    └── sync/            # Motor de sincronização Drift ⇄ Supabase (push, pull, LWW)
```

A lógica de regras (ofensiva com escudos, projeção, planos, lembranças e memorização) fica em `domain/` como funções puras e é coberta por testes em `test/`.

## Como rodar

### Pré-requisitos
- Flutter 3.50+ (`flutter doctor` sem erros para Android)
- Android SDK com a plataforma 37 e JDK 17

### Passos

```bash
flutter pub get
dart run build_runner build   # gera os arquivos *.g.dart (Drift e Riverpod)
flutter test
flutter run                                        # sem nuvem
flutter run --dart-define-from-file=supabase.json  # com login e sincronização
```

Os arquivos `*.g.dart` estão versionados; só é preciso rodar o `build_runner` depois de mudar tabelas ou providers.

### Textos bíblicos

Os arquivos `assets/bibles/<código>.json` (uma lista de 66 livros com `name` e `chapters`) são gerados a partir dos arquivos VPL do eBible.org:

```bash
# baixe e descompacte porbr2018_vpl.zip, eng-kjv_vpl.zip e spaRV1909_vpl.zip numa pasta
dart run tool/make_bibles.dart <pasta>
```

O script ignora os livros apócrifos do arquivo da KJV. Ele também tira os colchetes de palavras acrescentadas pelo tradutor e o `¶` de parágrafo. Por fim, remove os versículos vazios no fim de capítulo da RV1909, que aparecem por diferença de numeração: o texto está no capítulo seguinte. Os testes instalam os três arquivos e conferem os 66 livros e os 1.189 capítulos.

> **Direitos autorais:** só entram no app traduções de domínio público ou com licença livre. ARC, ARA, NAA, NTLH, NVI e outras pertencem às editoras (SBB, Biblica…) e só podem ser adicionadas com autorização. A Bíblia Livre exige crédito, mostrado em **Configurações → Traduções da Bíblia**.

## Gerar o APK

```bash
flutter build apk --release --split-per-abi --dart-define-from-file=supabase.json
```

O arquivo para celulares atuais é `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Para publicar uma nova versão para download, suba o `version` no `pubspec.yaml`, copie esse arquivo para `apk/Lumen-<versão>-android.apk` e atualize o link no início deste README.

O APK contém apenas as traduções livres de `assets/bibles/`. Os arquivos antigos `assets/bible_*.json`, de traduções protegidas e usados só no desenvolvimento, continuam no `.gitignore` e fora do `pubspec.yaml`.

**No Windows**, se o Gradle falhar com `Unable to establish loopback connection`, use uma pasta temporária com caminho curto:

```bash
TEMP='D:\tmp' TMP='D:\tmp' flutter build apk --release --split-per-abi
```

### Ícone

A logo fica em `assets/branding/lumen_logo.png`. Para regenerar os ícones (Android adaptativo, iOS e abertura):

```bash
dart run tool/make_icons.dart
dart run flutter_launcher_icons
```

## Banco de dados

Schema Drift na versão 7, com migrações automáticas a partir da 1. A v7 remove os textos de traduções que não são livres. Tabelas: `books`, `verses` (uma linha por versículo e tradução), `installed_translations` (traduções instaladas neste aparelho; não sincroniza), `verses_fts` (índice de busca), `reading_cycles`, `reading_logs`, `recitatives`, `prayer_requests`, `verse_notes`, `plan_enrollments`, `user_profiles` e `app_settings_entries`.

Na v5 as tabelas do usuário passaram a usar `id` UUID e ganharam `updated_at`, `is_synced` e `deleted_at` (exclusão lógica). A migração converte os dados existentes e os deixa pendentes para subir à nuvem no primeiro login. Consultas de leitura sempre filtram `deleted_at IS NULL`.

Notas para quem for mexer:
- Providers que retornam classes geradas pelo Drift (`Book`, `Verse`…) são escritos à mão, sem `@riverpod`, porque o `riverpod_generator` não enxerga tipos de arquivos `part` do Drift (ver `build.yaml`).
- Os recitativos guardam o texto da tradução principal (Bíblia Livre por padrão) no momento do cadastro, independentemente da tradução de leitura.
- O backup usa o formato `devocional-backup` (nome anterior do app); não mude, para manter compatibilidade. A versão 2 do backup usa UUID; backups v1 (ids inteiros) são convertidos na importação.
- Chaves `sync.*` em `app_settings_entries` são estado da sincronização deste aparelho e ficam fora do backup.

## Pendências antes de publicar

- [ ] Trocar o `applicationId` (`com.example.devocional`) em `android/app/build.gradle.kts`. Mudar depois de instalado cria outro app, então os usuários precisam restaurar o backup.
- [ ] Configurar uma chave de assinatura de release (hoje o release usa a chave de depuração).
- [ ] Licença de uso não comercial da SBB para incluir ARC/NAA/NTLH (pedido em andamento).
- [ ] iOS: compilar num Mac com Xcode e criar a extensão do widget (WidgetKit).
- [ ] Política de privacidade: obrigatória nas lojas e recomendada agora que o app coleta nome, idade e igreja.
- [ ] Para login com Google nativo no Android (sem abrir o navegador), seria preciso um cliente OAuth Android com o SHA-1 da chave de assinatura; hoje o login usa o fluxo web do Supabase, que dispensa isso.
