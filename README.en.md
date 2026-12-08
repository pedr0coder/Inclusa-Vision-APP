# Inclusa Vision

[Português](README.md)

Created and maintained by [Pedro (pedr0coder)](https://github.com/pedr0coder). Existing authorship and third-party rights remain respected.

Inclusa Vision is an accessibility-focused public transportation prototype intended to help people with visual impairments navigate bus services. It includes a Flutter application and an institutional website. The project explores screen-reader semantics, larger text, dark mode, voice commands and map-based route search. It is a prototype, not a verified real-time or safety-critical navigation service.

## Repository
- `app-inclusa-vision/`: Flutter/Dart application for Android and web.
- `site-inclusa-vision/`: React/Vite institutional website.

## Local development
Install Flutter and Node.js as appropriate.

```bash
cd app-inclusa-vision
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
```

For the website, from the repository root:

```bash
cd site-inclusa-vision
npm ci
npm run dev
npm run build
```

Voice integration may require additional configuration. Do not embed production API keys in a client-side build; use a controlled backend for secrets.

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md). Proposed priorities include accessibility testing, transit data validation, documentation and privacy improvements.

## Licensing
Original project software is released under the [MIT License](LICENSE). Third-party dependencies and assets retain their respective licenses.
