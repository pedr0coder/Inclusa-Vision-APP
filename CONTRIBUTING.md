# Contributing / Como contribuir

Inclusa Vision is a public transport accessibility prototype for people with visual impairments. Contributions in Portuguese or English are welcome, subject to the project's licensing terms.

## Getting started
1. Open an issue describing the problem or proposal before substantial changes.
2. Fork the repository, create a branch and keep changes focused.
3. For the Flutter app, run `flutter pub get`, `flutter analyze` and `flutter test` from `app-inclusa-vision/`.
4. For the institutional website, run `npm ci` and `npm run build` from `site-inclusa-vision/`.
5. Open a pull request describing the change, tests and accessibility impact.

Prioritize screen-reader navigation, meaningful semantic labels, contrast, text scaling and keyboard access. Document manual tests with TalkBack or VoiceOver when applicable. Never include real passenger data, location histories or API keys in examples. Do not claim live transit accuracy without verified data.

## Em português
Abra uma issue antes de mudanças maiores, crie uma branch, execute os testes acima e descreva a alteração no pull request. Priorize leitores de tela, contraste, ampliação de texto e navegação por teclado. Use apenas dados fictícios em testes. A licença ainda precisa ser confirmada pelos titulares dos direitos antes de autorizar reutilização ampla do código.
