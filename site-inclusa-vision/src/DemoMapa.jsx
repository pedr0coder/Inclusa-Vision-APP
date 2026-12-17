import { useEffect, useRef, useState } from "react";
import L from "leaflet";
import "leaflet/dist/leaflet.css";

// Demonstração simulada: rotas fictícias para mostrar a ideia.
// Não são dados reais de transporte de Sorocaba.
const LOCAIS = {
  "Terminal Santo Antônio": [-23.5015, -47.5261],
  "Centro de Sorocaba": [-23.4981, -47.5228],
  "UNISO Cidade Universitária": [-23.4622, -47.5068],
  "Shopping Iguatemi Esplanada": [-23.5389, -47.4628],
  "Hospital Regional de Sorocaba": [-23.4855, -47.5053],
  "Parque das Águas": [-23.4728, -47.5344],
};

const ROTAS = [
  {
    linha: "Linha 52, Circular Centro",
    onibus: "Ônibus 52 sentido Centro",
    duracao: "18 minutos",
    paradas: ["Terminal Santo Antônio", "Centro de Sorocaba", "Parque das Águas", "UNISO Cidade Universitária"],
  },
  {
    linha: "Linha 71, Universitária",
    onibus: "Ônibus 71 sentido UNISO",
    duracao: "24 minutos",
    paradas: ["Terminal Santo Antônio", "Hospital Regional de Sorocaba", "UNISO Cidade Universitária"],
  },
  {
    linha: "Linha 33, Esplanada",
    onibus: "Ônibus 33 sentido Iguatemi",
    duracao: "27 minutos",
    paradas: ["Centro de Sorocaba", "Parque das Águas", "Shopping Iguatemi Esplanada"],
  },
];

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
      mapaRef.current = L.map("mapa-demo").setView([-23.5015, -47.5261], 13);
      L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
        attribution: "© OpenStreetMap",
        maxZoom: 19,
      }).addTo(mapaRef.current);
      camadaRef.current = L.layerGroup().addTo(mapaRef.current);
    }
    return () => clearInterval(timerRef.current);
  }, []);

  function buscar() {
    const encontrada =
      ROTAS.find((r) => r.paradas.some((p) => destino.toLowerCase().includes(p.split(" ")[0].toLowerCase()))) || ROTAS[0];
    setRota(encontrada);
    setPasso(-1);
    const pontos = encontrada.paradas.map((p) => LOCAIS[p]);
    camadaRef.current.clearLayers();
    L.polyline(pontos, { color: "#0b6e4f", weight: 6 }).addTo(camadaRef.current);
    encontrada.paradas.forEach((p, i) => {
      L.circleMarker(LOCAIS[p], { radius: 9, color: "#fff", weight: 2, fillColor: "#0b6e4f", fillOpacity: 1 })
        .bindPopup(`${i + 1}. ${p}`)
        .addTo(camadaRef.current);
    });
    mapaRef.current.fitBounds(pontos, { padding: [40, 40] });
    const texto = `Rota encontrada. Pegue o ${encontrada.onibus}. São ${encontrada.paradas.length} paradas, cerca de ${encontrada.duracao}. Você desce em ${encontrada.paradas[encontrada.paradas.length - 1]}.`;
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
      setAviso("Seu navegador não suporta reconhecimento de voz. Digite o destino no campo.");
      return;
    }
    const rec = new Rec();
    rec.lang = "pt-BR";
    rec.onresult = (e) => {
      const dito = e.results[0][0].transcript;
      setDestino(dito);
      setAviso(`Entendi: ${dito}. Toque em buscar rota.`);
    };
    rec.start();
    setAviso("Ouvindo. Diga para onde você quer ir.");
  }

  return (
    <section id="demo" className="py-32 bg-[#f4f1e8] relative" aria-label="Demonstração do mapa e das rotas">
      <div className="max-w-6xl mx-auto px-6">
        <h2 className="text-4xl md:text-5xl font-bold text-[#14201a] mb-4">Experimente a ideia</h2>
        <p className="text-[#3d4a43] mb-2 max-w-3xl">
          Demonstração simulada, sem login, com localização fingida em Sorocaba. As rotas são fictícias, feitas para
          mostrar como o aplicativo guia a pessoa com mapa, voz e notificações.
        </p>
        <div className="grid md:grid-cols-2 gap-4 my-8">
          <label className="text-[#14201a]">
            De onde você sai
            <input
              aria-label="Origem"
              value={origem}
              onChange={(e) => setOrigem(e.target.value)}
              className="mt-2 w-full rounded-lg bg-white border border-[#14201a] text-[#14201a] px-4 py-3"
            />
          </label>
          <label className="text-[#14201a]">
            Para onde você quer ir
            <input
              aria-label="Destino"
              value={destino}
              onChange={(e) => setDestino(e.target.value)}
              className="mt-2 w-full rounded-lg bg-white border border-[#14201a] text-[#14201a] px-4 py-3"
            />
          </label>
        </div>
        <div className="flex flex-wrap gap-3 mb-8">
          <button onClick={buscar} className="rounded-lg bg-[#0b6e4f] hover:bg-[#095c42] text-white text-[#14201a] font-semibold px-6 py-3" aria-label="Buscar rota de ônibus">
            Buscar rota
          </button>
          <button onClick={ouvir} className="rounded-lg bg-[#14201a] hover:bg-black text-white text-[#14201a] font-semibold px-6 py-3" aria-label="Falar o destino por voz">
            Falar destino
          </button>
          <button onClick={simular} disabled={!rota} className="rounded-lg bg-[#f2b705] hover:bg-[#d9a404] disabled:opacity-40 text-[#14201a] font-semibold px-6 py-3" aria-label="Simular a viagem com notificações e voz">
            Simular viagem
          </button>
        </div>
        <div id="mapa-demo" style={{ height: 420, borderRadius: 16 }} role="img" aria-label="Mapa de Sorocaba com o trajeto da rota desenhado" />
        {aviso && (
          <p aria-live="polite" className="mt-6 rounded-lg bg-white border-2 border-[#0b6e4f] text-[#14201a] px-5 py-4">
            {aviso}
          </p>
        )}
        {rota && (
          <ol className="mt-8 space-y-3" aria-label="Passo a passo da rota">
            {rota.paradas.map((p, i) => (
              <li
                key={p}
                className={`rounded-lg px-5 py-3 text-[#14201a] ${i === passo ? "bg-[#0b6e4f] text-white" : "bg-white border border-[#c9c2ae]"}`}
              >
                {i + 1}. {p}
                {i === 0 ? `, embarque no ${rota.onibus}` : ""}
                {i === rota.paradas.length - 1 ? ", desça aqui" : ""}
              </li>
            ))}
          </ol>
        )}
      </div>
    </section>
  );
}
