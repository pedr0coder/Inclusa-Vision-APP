# Inclusa Vision

Acessibilidade no transporte público para pessoas com deficiência visual: aplicativo Flutter com comando de voz, leitura em voz alta, busca de linhas com mapa e favoritos, mais site institucional em React publicado em [inclusavision.com.br](https://inclusavision.com.br).

![Tela do aplicativo Inclusa Vision](site-inclusa-vision/public/app.png)

## Telas

![Página inicial do site](docs/screenshots/inicio.png)

![Seção da solução](docs/screenshots/solucao.png)

![Funcionalidades](docs/screenshots/funcionalidades.png)

![Tela do aplicativo no site](docs/screenshots/app.png)

![Como funciona](docs/screenshots/como-funciona.png)

## O problema

Quem não enxerga depende de outras pessoas para saber qual ônibus está chegando, onde descer e qual linha pegar. Informação visual em ponto e painel não resolve. O Inclusa Vision coloca essa informação em voz e em telas pensadas para leitor de tela.

## A solução

- **Comando de voz:** a pessoa fala o destino e o app interpreta a intenção.
- **Leitura em voz alta:** telas e rotas são anunciadas, com rótulos de acessibilidade para TalkBack e VoiceOver.
- **Busca de linhas com mapa:** mapa OpenStreetMap, busca de lugares e localização por GPS.
- **Favoritos:** linhas e rotas salvas para acesso rápido.
- **Acessibilidade ajustável:** fonte grande e modo escuro.
- **Conta e perfil:** login, cadastro e preferências salvas no aparelho.

## Stack

| Parte | Tecnologias |
| --- | --- |
| Aplicativo | Flutter, Dart, Provider, speech_to_text, flutter_tts, flutter_map, geolocator |
| Site | React, Vite, Tailwind CSS, Framer Motion, Lucide React |
| API | Node.js, Express, MySQL e JWT, no repositório [inclusa-vision-api](https://github.com/pedr0coder/inclusa-vision-api) |

## Estrutura

```text
Inclusa-Vision-APP/
  app-inclusa-vision/    aplicativo Flutter, Android e Web
  site-inclusa-vision/   site institucional React e Vite
```

No aplicativo, `lib/features` organiza as telas por funcionalidade: autenticação, dashboard, busca de linhas, favoritos, acessibilidade, ajuda e perfil. `lib/core` guarda modelos, estado com Provider, tema, serviços de voz e componentes acessíveis reutilizáveis.

## Como rodar

Aplicativo:

```bash
cd app-inclusa-vision
flutter pub get
flutter run -d chrome
```

Para o comando de voz com IA, passe a chave sem commitar segredo:

```bash
flutter run -d chrome --dart-define=GEMINI_API_KEY=SUA_CHAVE_AQUI
```

Site:

```bash
cd site-inclusa-vision
npm install
npm run dev
npm run build
```

## Links

- Site: https://inclusavision.com.br
- API: https://github.com/pedr0coder/inclusa-vision-api
- Autor: Pedro Cortez Missão, https://github.com/pedr0coder
## Demonstração com mapa e voz

O site tem uma seção demonstrável, sem login, com localização fingida em Sorocaba: mapa gratuito Leaflet e OpenStreetMap, busca de rota, passo a passo, assistente de voz em português e simulação de viagem com notificações a cada parada. As rotas são fictícias, feitas para mostrar a ideia, não são dados reais de transporte.

![Demonstração com mapa e rota](docs/screenshots/demo-mapa.png)
