# Inclusa Vision

Acessibilidade no transporte público para pessoas com deficiência visual: aplicativo Flutter em protótipo, com comando de voz, leitura em voz alta, busca com mapa e favoritos, mais o site com demonstração publicada em [inclusavision.com.br](https://inclusavision.com.br).

![Página inicial do site Inclusa Vision](docs/screenshots/inicio.png)

## O problema

Quem não enxerga o ônibus depende de outras pessoas para saber qual linha está chegando, onde embarcar e onde descer. O Inclusa Vision coloca essa informação em voz: o celular percebe o ônibus chegando, fala qual linha é, acompanha a viagem parada a parada e avisa a hora de descer.

## Demonstração no site, funcionando hoje

Dentro de um celular no desktop e em tela cheia no mobile, sem login:

![Demonstração dentro do celular no desktop](docs/screenshots/demonstracao-celular.png)

- Autocomplete real de origem e destino com lugares do OpenStreetMap, via Photon.
- Destino falado ou digitado por cidade, com rodoviárias reais como opções. Simular sem escolher sugestão leva à rodoviária principal da cidade.
- Localização real do navegador, com cidade, bairro e margem de precisão.
- Rota com trecho a pé pontilhado até o embarque e trajeto viário pelo OSRM, mapa Leaflet e OpenStreetMap.
- Favoritos de um toque, passo a passo e simulação com voz em português em fila, sem cortar frase.

![Mapa com rota na demonstração](docs/screenshots/mapa-rota.png)

Linha e horário na demonstração são estimativa rotulada, não dado real de transporte. Lugares e trajeto são reais.

| Desktop | Mobile |
| --- | --- |
| ![Demonstração no desktop](docs/screenshots/demonstracao-celular.png) | ![Demonstração no mobile](docs/screenshots/mobile-demonstracao.png) |

## Aplicativo Flutter, protótipo

- Comando de voz para falar o destino e leitura em voz alta das telas e rotas, com rótulos para TalkBack e VoiceOver.
- Busca com mapa OpenStreetMap e localização por GPS.
- Favoritos de linhas e rotas, fonte grande, modo escuro, conta e perfil salvos no aparelho.

## Estado do projeto, sem exagero

| Parte | Estado |
| --- | --- |
| Site e demonstração com mapa, busca, voz e localização | Pronto e publicado |
| API Node.js, Express, MySQL e JWT, com testes automatizados e CI | Pronto, em [inclusa-vision-api](https://github.com/pedr0coder/inclusa-vision-api) |
| Aplicativo Flutter | Protótipo neste repositório |
| Detecção do ônibus por radiofrequência | Visão futura, ainda não construída |
| Validação com usuários com deficiência visual | Próximo passo, ainda não feita |

## Stack

| Parte | Tecnologias |
| --- | --- |
| Aplicativo | Flutter, Dart, Provider, speech_to_text, flutter_tts, flutter_map, geolocator |
| Site | React 19, Vite 8, Tailwind CSS 4, Leaflet, Framer Motion, Lucide React |
| API | Node.js, Express, MySQL e JWT, em [inclusa-vision-api](https://github.com/pedr0coder/inclusa-vision-api) |

## Estrutura

```text
Inclusa-Vision-APP/
  app-inclusa-vision/    aplicativo Flutter
  site-inclusa-vision/   site React e Vite, espelho do publicado
  docs/screenshots/      prints reais do site
```

## Como rodar

Aplicativo:

```bash
cd app-inclusa-vision
flutter pub get
flutter run -d chrome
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
