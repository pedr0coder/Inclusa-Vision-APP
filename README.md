# Inclusa Vision — Repositório Completo de Entrega

O **Inclusa Vision** é uma solução tecnológica de acessibilidade no transporte público voltada para pessoas com deficiência visual, oferecendo navegação acessível, acompanhamento de linhas de ônibus, comando de voz e informações em tempo real.

Este repositório reúne **todos os entregáveis do projeto em um único lugar**, separados em pastas claras para facilitar a consulta, avaliação e entrega pela equipe:

```text
Inclusa-Vision-APP/
├── README.md                     # Este guia explicando todas as pastas e arquivos
├── relatorio-slides-e-pitch/     # Documentação escrita, apresentação em slides e vídeo pitch
│   ├── Cópia de Relatorio_Inclusa_Vision.docx
│   ├── slides-InclusaVision.pdf
│   └── video-pitch.mp4
├── app-inclusa-vision/           # Código-fonte do aplicativo (Flutter — Android e Web)
└── site-inclusa-vision/          # Código-fonte do site institucional (React + Vite — origem: InclusaV2)
```

---

## Resumo Rápido das Pastas

| Pasta | O que contém | Para que serve |
| --- | --- | --- |
| [`relatorio-slides-e-pitch/`](./relatorio-slides-e-pitch/) | Relatório (`.docx`), slides (`.pdf`) e vídeo pitch (`.mp4`) | Materiais de documentação e apresentação do projeto |
| [`app-inclusa-vision/`](./app-inclusa-vision/) | Código-fonte do aplicativo em Flutter/Dart | Protótipo funcional do app mobile (Android) e Web |
| [`site-inclusa-vision/`](./site-inclusa-vision/) | Código-fonte do site (React + Vite + Tailwind CSS) | Site oficial de apresentação do Inclusa Vision (`InclusaV2`) |

---

## 1. Documentação e Apresentação (`relatorio-slides-e-pitch/`)

Esta pasta concentra todos os materiais não-código usados para documentar e apresentar o projeto:

- **Cópia do Relatório (`Cópia de Relatorio_Inclusa_Vision.docx`)**: documento escrito completo do projeto Inclusa Vision, contendo o contexto do problema, objetivos, fundamentação, arquitetura proposta, requisitos funcionais/não funcionais e detalhamento da entrega.
- **Slides do Inclusa Vision ([`slides-InclusaVision.pdf`](./relatorio-slides-e-pitch/slides-InclusaVision.pdf))**: apresentação visual em PDF usada como apoio na exposição do projeto, resumindo o problema, a proposta de valor, o funcionamento da solução e os resultados.
- **Vídeo Pitch ([`video-pitch.mp4`](./relatorio-slides-e-pitch/video-pitch.mp4))**: vídeo curto de apresentação (*pitch*) explicando de forma direta a dor enfrentada por pessoas com deficiência visual no transporte público, como o Inclusa Vision resolve o problema e o impacto esperado.

---

## 2. Código do Aplicativo (`app-inclusa-vision/`)

Contém o código-fonte do aplicativo **Inclusa Vision**, desenvolvido em **Flutter (Dart)** com foco em acessibilidade (rótulos `Semantics` para TalkBack/VoiceOver, opção de fonte grande, modo escuro, busca de linhas com mapa OpenStreetMap/Nominatim, localização por GPS e comando de voz integrado ao Gemini).

### Principais pastas e arquivos do aplicativo

- **`lib/`** — Código-fonte principal em Dart:
  - `lib/main.dart`: ponto de entrada do app, temas (claro/escuro), escala de fonte e rotas.
  - `lib/core/models/`: modelos de dados (`bus_line.dart`, `favorite_route.dart`, `user_model.dart`).
  - `lib/core/providers/`: gerenciamento de estado com `Provider` (`auth_provider.dart`, `favorites_provider.dart`, `accessibility_provider.dart`).
  - `lib/core/services/`: serviços de voz (`voice_service.dart`, `tts_route_observer.dart`).
  - `lib/core/theme/`: paleta de cores (`app_colors.dart`) e configuração de tema (`app_theme.dart`).
  - `lib/core/widgets/`: componentes reutilizáveis, incluindo o botão de voz (`voice_fab.dart`) e cartões acessíveis (`accessible_card.dart`, `app_scaffold.dart`).
  - `lib/features/`: telas do aplicativo organizadas por funcionalidade:
    - `auth/`: login (`login_screen.dart`) e cadastro (`register_screen.dart`).
    - `dashboard/`: tela inicial (`dashboard_screen.dart`).
    - `bus_search/`: busca de linhas (`bus_search_screen.dart`) e mapa interativo com OpenStreetMap, Nominatim e GPS (`map_view_widget.dart`).
    - `favorites/`: linhas e rotas favoritas (`favorites_screen.dart`).
    - `accessibility/`: configurações de fonte grande e modo escuro (`accessibility_screen.dart`).
    - `help/`: perguntas frequentes (FAQ) e chat de ajuda (`help_screen.dart`).
    - `profile/`: dados e saída da conta (`profile_screen.dart`).
  - `lib/services/gemini_service.dart`: integração com a API do Gemini para extrair destinos a partir de comandos de voz (lê a chave via `--dart-define=GEMINI_API_KEY=...` para não expor credenciais no repositório público).
- **`android/`** — Configurações nativas do build Android (`AndroidManifest.xml`, `build.gradle.kts`, ícones e permissões de internet, áudio e localização).
- **`web/`** — Arquivos de suporte para execução do app no navegador (`index.html`, `manifest.json`, ícones).
- **`test/`** — Testes automatizados básicos do Flutter (`widget_test.dart`).
- **`pubspec.yaml` e `pubspec.lock`** — Lista de dependências e versões travadas do projeto Flutter.
- **`analysis_options.yaml`** — Regras de lint e análise estática do Dart.

### Como rodar o aplicativo localmente

```bash
cd app-inclusa-vision
flutter pub get

# Rodar no navegador (Web)
flutter run -d chrome

# Ou passar a chave do Gemini para testar o comando de voz com IA
flutter run -d chrome --dart-define=GEMINI_API_KEY=SUA_CHAVE_AQUI

# Gerar APK Android (release)
flutter build apk --release
```

---

## 3. Código do Site Institucional (`site-inclusa-vision/`)

Contém o código-fonte completo do **site oficial do Inclusa Vision** (importado do repositório [`pedr0coder/InclusaV2`](https://github.com/pedr0coder/InclusaV2) para entrega conjunta). O site apresenta o projeto, sua arquitetura (RF, NFC e acessibilidade WCAG) e está publicado em [inclusavision.com.br](https://inclusavision.com.br).

**Stack utilizada:** React 19, Vite, Tailwind CSS, Framer Motion e Lucide React.

### Principais pastas e arquivos do site

- **`src/`** — Código-fonte da aplicação web:
  - `src/App.jsx`: componentes principais e seções da landing page do Inclusa Vision.
  - `src/main.jsx`: ponto de entrada do React.
  - `src/index.css` e `src/App.css`: estilos globais e configurações do Tailwind CSS.
  - `src/assets/`: imagens e vetores usados nas seções do site.
- **`public/`** — Arquivos estáticos públicos (logo, mockups e ícones).
- **`index.html`** — Página HTML base carregada pelo Vite.
- **`package.json` e `package-lock.json`** — Scripts e dependências Node/React do site.
- **`vite.config.js`, `tailwind.config.js`, `postcss.config.js` e `eslint.config.js`** — Configurações de build, estilização e lint.
- **`CNAME`** — Configuração de domínio personalizado (`inclusavision.com.br`) para o GitHub Pages.
- **`.github/`** — Workflow de deploy automatizado (GitHub Actions) herdado do repositório `InclusaV2`.
- **`README.md`** — Documentação original específica do site.

### Como rodar o site localmente

```bash
cd site-inclusa-vision
npm install
npm run dev
```

Para gerar o build de produção:

```bash
npm run build
```
