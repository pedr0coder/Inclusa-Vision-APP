# Inclusa Vision

[English](README.en.md)

Projeto de acessibilidade no transporte público para pessoas com deficiência visual, mantido por [Pedro (pedr0coder)](https://github.com/pedr0coder).

O projeto é um protótipo que explora leitores de tela, comandos de voz, ampliação de texto, modo escuro e busca de linhas de ônibus com mapas. Não é um serviço de navegação em tempo real validado.

## Estrutura

- [Aplicativo Flutter/Dart](app-inclusa-vision/)
- [Site institucional React/Vite](site-inclusa-vision/)

## Desenvolvimento

```bash
cd app-inclusa-vision
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
```

Para o site, a partir da raiz:

```bash
cd site-inclusa-vision
npm ci
npm run dev
npm run build
```

Não inclua chaves de produção em builds do cliente.

## Comunidade

Consulte o [guia de contribuição](CONTRIBUTING.md) e a [política de segurança](SECURITY.md). A licença de reutilização ainda precisa ser formalizada. A manutenção do repositório é de Pedro; créditos de autoria e direitos preexistentes continuam respeitados.
