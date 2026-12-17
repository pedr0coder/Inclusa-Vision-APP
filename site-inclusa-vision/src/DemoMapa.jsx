import { useEffect, useRef, useState } from "react";
import L from "leaflet";
import "leaflet/dist/leaflet.css";

// Demonstração simulada: lugares reais de Sorocaba, rotas fictícias.
// Não são dados reais de transporte. Destino fora do catálogo não gera rota inventada.
const LUGARES = [
  { nome: "Terminal Santo Antônio", coords: [-23.5015, -47.5261], apelidos: ["terminal santo antonio", "terminal", "rodoviaria"] },
  { nome: "Centro de Sorocaba", coords: [-23.4981, -47.5228], apelidos: ["centro", "centro de sorocaba"] },
  { nome: "UNISO Cidade Universitária", coords: [-23.4622, -47.5068], apelidos: ["uniso", "universidade", "cidade universitaria", "faculdade"] },
  { nome: "Shopping Iguatemi Esplanada", coords: [-23.5389, -47.4628], apelidos: ["iguatemi", "shopping", "esplanada", "shopping iguatemi"] },
  { nome: "Hospital Regional de Sorocaba", coords: [-23.4855, -47.5053], apelidos: ["hospital", "hospital regional"] },
  { nome: "Parque das Águas", coords: [-23.4728, -47.5344], apelidos: ["parque das aguas", "parque"] },
  { nome: "Terminal São Paulo", coords: [-23.496, -47.515], apelidos: ["terminal sao paulo", "sao paulo"] },
  { nome: "Zoológico Municipal", coords: [-23.5036, -47.5165], apelidos: ["zoologico", "zoo"] },
];

const LINHAS = [
  { linha: "Linha 52, Circular Centro", onibus: "Ônibus 52 sentido Centro", paradas: ["Terminal Santo Antônio", "Centro de Sorocaba", "Terminal São Paulo", "Parque das Águas", "UNISO Cidade Universitária"] },
  { linha: "Linha 71, Universitária", onibus: "Ônibus 71 sentido UNISO", paradas: ["Terminal Santo Antônio", "Hospital Regional de Sorocaba", "UNISO Cidade Universitária"] },
  { linha: "Linha 33, Esplanada", onibus: "Ônibus 33 sentido Iguatemi", paradas: ["Centro de Sorocaba", "Parque das Águas", "Shopping Iguatemi Esplanada"] },
  { linha: "Linha 18, Zoológico", onibus: "Ônibus 18 sentido Zoológico", paradas: ["Terminal Santo Antônio", "Zoológico Municipal", "Centro de Sorocaba"] },
];

function normalizar(texto) {
  return texto
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/^(quero ir para|quero ir pra|me leva para|me leva pra|ir para|ir pra|para|pra)\s+/, "")
    .replace(/[.,!?]/g, "")
    .trim();
}

function encontrarLugar(texto) {
  const busca = normalizar(texto || "");
  if (!busca) return null;
  let melhor = null;
  let melhorNota = 0;
  for (const lugar of LUGARES) {
    const candidatos = [normalizar(lugar.nome), ...lugar.apelidos];
    for (const c of candidatos) {
      let nota = 0;
      if (busca === c) nota = 100;
      else if (busca.includes(c) && c.length > 3) nota = 80 + c.length;
      else if (c.includes(busca) && busca.length > 3) nota = 60 + busca.length;
      if (nota > melhorNota) { melhorNota = nota; melhor = lugar; }
    }
  }
  return melhorNota >= 60 ? melhor : null;
}

function montarRota(origemLugar, destinoLugar) {
  for (const linha of LINHAS) {
    const i = linha.paradas.indexOf(origemLugar.nome);
    const j = linha.paradas.indexOf(destinoLugar.nome);
    if (i !== -1 && j !== -1 && i !== j) {
      const paradas = i < j ? linha.paradas.slice(i, j + 1) : linha.paradas.slice(j, i + 1).reverse();
      return { ...linha, paradas, duracao: `${6 + paradas.length * 5} minutos` };
    }
  }
  const hub = "Terminal Santo Antônio";
  const paradas = [origemLugar.nome, ...(origemLugar.nome !== hub && destinoLugar.nome !== hub ? [hub] : []), destinoLugar.nome];
  return { linha: "Linha simulada via Terminal Santo Antônio", onibus: "Ônibus da linha simulada sentido " + destinoLugar.nome, paradas, duracao: `${8 + paradas.length * 6} minutos` };
}

function falar(texto) {
  if (!("speechSynthesis" in window)) return;
  window.speechSynthesis.cancel();
  const u = new SpeechSynthesisUtterance(texto);
  u.lang = "pt-BR";
  u.rate = 0.95;
  window.speechSynthesis.speak(u);
}

export default function DemoMapa() {
  const [origem, setOrigem] = useState("Terminal Santo Antônio, Sorocaba");
  const [destino, setDestino] = useState("UNISO Cidade Universitária");
  const [rota, setRota] = useState(null);
  const [passo, setPasso] = useState(-1);
  const [aviso, setAviso] = useState("");
  const mapaRef = useRef(null);
  const camadaRef = useRef(null);
  const timerRef = useRef(null);

  useEffect(() => {
    if (!mapaRef.current) {
      mapaRef.current = L.map("mapa-demo", { scrollWheelZoom: false }).setView([-23.5015, -47.5261], 13);
      L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
        attribution: "© OpenStreetMap contributors",
        maxZoom: 19,
        className: "tiles-demo",
      }).addTo(mapaRef.current);
      camadaRef.current = L.layerGroup().addTo(mapaRef.current);
    }
    return () => clearInterval(timerRef.current);
  }, []);

  function desenhar(encontrada) {
    const pontos = encontrada.paradas.map((p) => LUGARES.find((l) => l.nome === p).coords);
    camadaRef.current.clearLayers();
    L.polyline(pontos, { color: "#ffffff", weight: 10, opacity: 0.9, lineCap: "round" }).addTo(camadaRef.current);
    L.polyline(pontos, { color: "#7c3aed", weight: 5, lineCap: "round" }).addTo(camadaRef.current);
    encontrada.paradas.forEach((p, i) => {
      const ultimo = i === encontrada.paradas.length - 1;
      const icone = L.divIcon({
        className: "marcador-demo-wrap",
        html: `<span class="marcador-demo${ultimo ? " marcador-destino" : ""}">${ultimo ? "●" : i + 1}</span>`,
        iconSize: [30, 30],
        iconAnchor: [15, 15],
      });
      L.marker(pontos[i], { icon: icone, title: p })
        .bindPopup(`<strong>${i + 1}. ${p}</strong>${ultimo ? "<br>Você desce aqui." : i === 0 ? "<br>Embarque aqui." : ""}`)
        .addTo(camadaRef.current);
    });
    mapaRef.current.fitBounds(pontos, { padding: [44, 44] });
  }

  function buscar(destinoTexto = destino, origemTexto = origem) {
    clearInterval(timerRef.current);
    const destinoLugar = encontrarLugar(destinoTexto);
    if (!destinoLugar) {
      setRota(null);
      setPasso(-1);
      camadaRef.current?.clearLayers();
      const texto = `Não encontrei "${destinoTexto}" na área desta demonstração. Ela cobre só lugares simulados de Sorocaba, como UNISO, Shopping Iguatemi, Hospital Regional, Parque das Águas e Terminal São Paulo. Toque em uma sugestão ou diga outro destino.`;
      setAviso(texto);
      falar(texto);
      return;
    }
    const origemLugar = encontrarLugar(origemTexto) || LUGARES[0];
    if (origemLugar.nome === destinoLugar.nome) {
      setRota(null);
      const texto = `Você já está em ${destinoLugar.nome}. Escolha outro destino para ver uma rota.`;
      setAviso(texto);
      falar(texto);
      return;
    }
    const encontrada = montarRota(origemLugar, destinoLugar);
    setRota(encontrada);
    setPasso(-1);
    desenhar(encontrada);
    const texto = `Rota para ${destinoLugar.nome} encontrada. Pegue o ${encontrada.onibus}. São ${encontrada.paradas.length} paradas, cerca de ${encontrada.duracao}. Você desce em ${destinoLugar.nome}.`;
    setAviso(texto);
    falar(texto);
  }

  function simular() {
    if (!rota) return;
    clearInterval(timerRef.current);
    let i = 0;
    const avancar = () => {
      if (i >= rota.paradas.length) {
        clearInterval(timerRef.current);
        const fim = "Você chegou ao destino. Desça com calma, a porta está à sua direita.";
        setAviso(fim);
        falar(fim);
        return;
      }
      setPasso(i);
      const ultima = i === rota.paradas.length - 1;
      const texto = ultima
        ? `Próxima parada é a sua: ${rota.paradas[i]}. Prepare-se para descer.`
        : `Passando agora por ${rota.paradas[i]}. Faltam ${rota.paradas.length - 1 - i} paradas.`;
      setAviso(texto);
      falar(texto);
      i += 1;
    };
    avancar();
    timerRef.current = setInterval(avancar, 5000);
  }

  function ouvir() {
    const Rec = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (!Rec) {
      setAviso("Seu navegador não suporta reconhecimento de voz aqui. No Chrome funciona. Você também pode digitar o destino ou tocar em uma sugestão.");
      return;
    }
    const rec = new Rec();
    rec.lang = "pt-BR";
    rec.onresult = (e) => {
      const dito = e.results[0][0].transcript;
      setDestino(dito);
      buscar(dito);
    };
    rec.onerror = () => setAviso("Não consegui ouvir. Tente de novo ou digite o destino.");
    rec.start();
    setAviso("Ouvindo. Diga para onde você quer ir, por exemplo: UNISO, Iguatemi ou Terminal São Paulo.");
  }

  return (
    <section id="demo" className="demo-secao" aria-label="Demonstração do mapa e das rotas">
      <div className="secao">
        <h2>Experimente a ideia</h2>
        <p className="secao-sub">
          Demonstração simulada, sem login, com localização fingida em Sorocaba. As rotas são fictícias, feitas para
          mostrar como o aplicativo guia a pessoa com mapa, voz e notificações. Destino fora de Sorocaba não gera
          rota inventada: a demonstração avisa e sugere lugares cobertos.
        </p>
        <form
          className="demo-form"
          onSubmit={(e) => { e.preventDefault(); buscar(); }}
        >
          <div className="demo-campos">
            <label>
              De onde você sai
              <input aria-label="Origem" value={origem} onChange={(e) => setOrigem(e.target.value)} />
            </label>
            <label>
              Para onde você quer ir
              <input aria-label="Destino" value={destino} onChange={(e) => setDestino(e.target.value)} placeholder="Ex.: UNISO, Iguatemi, Terminal São Paulo" />
            </label>
          </div>
          <div className="demo-sugestoes" aria-label="Destinos sugeridos da demonstração">
            {LUGARES.slice(2).map((l) => (
              <button key={l.nome} type="button" onClick={() => { setDestino(l.nome); buscar(l.nome); }}>
                {l.nome}
              </button>
            ))}
          </div>
          <div className="demo-botoes">
            <button type="submit" className="demo-buscar" aria-label="Buscar rota de ônibus">Buscar rota</button>
            <button type="button" onClick={ouvir} aria-label="Falar o destino por voz">Falar destino</button>
            <button type="button" onClick={simular} disabled={!rota} aria-label="Simular a viagem com notificações e voz">Simular viagem</button>
          </div>
        </form>
        <div id="mapa-demo" role="img" aria-label="Mapa de Sorocaba com o trajeto da rota desenhado" />
        {aviso && <p aria-live="polite" className="demo-aviso">{aviso}</p>}
        {rota && (
          <>
            <p className="demo-linha">{rota.linha} · {rota.duracao} · {rota.paradas.length} paradas</p>
            <ol className="demo-passos" aria-label="Passo a passo da rota">
              {rota.paradas.map((p, i) => (
                <li key={p + i} className={i === passo ? "atual" : ""}>
                  {i + 1}. {p}
                  {i === 0 ? `, embarque no ${rota.onibus}` : ""}
                  {i === rota.paradas.length - 1 ? ", desça aqui" : ""}
                </li>
              ))}
            </ol>
          </>
        )}
      </div>
    </section>
  );
}
