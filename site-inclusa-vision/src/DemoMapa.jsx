import { useEffect, useId, useRef, useState } from "react";
import L from "leaflet";
import "leaflet/dist/leaflet.css";

// Demonstração: lugares e trajeto geográfico reais via OpenStreetMap.
// Autocomplete pelo Photon (feito para busca enquanto digita; o Nominatim
// público proíbe autocomplete). Rota viária pelo OSRM público da FOSSGIS,
// uso leve e não comercial. Horário e linha não são reais: estimativa.
const SOROCABA = [-23.5015, -47.5261];

const LUGARES = [
  { nome: "Terminal Santo Antônio", cidade: "Sorocaba", coords: [-23.5015, -47.5261], apelidos: ["terminal santo antonio"] },
  { nome: "Centro de Sorocaba", cidade: "Sorocaba", coords: [-23.4981, -47.5228], apelidos: ["centro de sorocaba"] },
  { nome: "UNISO Cidade Universitária", cidade: "Sorocaba", coords: [-23.4622, -47.5068], apelidos: ["uniso", "cidade universitaria"] },
  { nome: "Shopping Iguatemi Esplanada", cidade: "Sorocaba", coords: [-23.5389, -47.4628], apelidos: ["iguatemi", "shopping iguatemi"] },
  { nome: "Hospital Regional de Sorocaba", cidade: "Sorocaba", coords: [-23.4855, -47.5053], apelidos: ["hospital regional"] },
  { nome: "Parque das Águas", cidade: "Sorocaba", coords: [-23.4728, -47.5344], apelidos: ["parque das aguas"] },
  { nome: "Terminal São Paulo", cidade: "Sorocaba", coords: [-23.496, -47.515], apelidos: ["terminal sao paulo"] },
  { nome: "Residencial Parque Sicília", cidade: "Sorocaba", coords: [-23.549237, -47.4739361], apelidos: ["sicilia", "parque sicilia"] },
  { nome: "Zoológico Municipal", cidade: "Sorocaba", coords: [-23.5036, -47.5165], apelidos: ["zoologico"] },
];

// Rodoviárias reais, coordenadas conferidas no OpenStreetMap via Photon.
const RODOVIARIAS = {
  "sao paulo": [
    { nome: "Terminal Rodoviário Tietê", cidade: "São Paulo", coords: [-23.5165965, -46.6241002], principal: true },
    { nome: "Terminal Rodoviário Barra Funda", cidade: "São Paulo", coords: [-23.5248959, -46.6674133] },
    { nome: "Terminal Rodoviário Jabaquara", cidade: "São Paulo", coords: [-23.6460729, -46.6421467] },
  ],
  joinville: [
    { nome: "Rodoviária de Joinville Harold Nielson", cidade: "Joinville", coords: [-26.3150091, -48.8573947], principal: true },
  ],
  campinas: [
    { nome: "Terminal Rodoviário de Campinas, Ramos de Azevedo", cidade: "Campinas", coords: [-22.9058921, -47.0725672], principal: true },
  ],
  sorocaba: [
    { nome: "Terminal Rodoviário Sorocaba", cidade: "Sorocaba", coords: [-23.5067081, -47.4566008], principal: true },
  ],
};

const cacheBusca = new Map();

function normalizar(texto) {
  return (texto || "")
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[.,!?]/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

function interpretar(texto) {
  let t = normalizar(texto);
  t = t.replace(/^(eu )?(quero|preciso|vou|gostaria de)? ?(ir|descer|chegar|viajar)? ?(para|pra|em|na|no|ao|a)? ?/, "").trim();
  const querRodoviaria = /rodoviaria|terminal rodoviario/.test(t);
  const cidade = t.replace(/^(a |o )?(rodoviaria|terminal rodoviario)( de| do| da)? /, "").trim();
  return { querRodoviaria, cidade, texto: t };
}

function rotuloLugar(p) {
  const partes = [p.nome];
  const jaTem = (valor) => partes.some((parte) => normalizar(parte) === normalizar(valor || ""));
  if (p.rua && normalizar(p.rua) !== normalizar(p.nome)) partes.push(p.rua);
  if (p.bairro && !jaTem(p.bairro)) partes.push(p.bairro);
  if (p.cidade && !jaTem(p.cidade)) partes.push(p.cidade);
  if (p.estado && normalizar(p.estado) !== normalizar(p.cidade || "")) partes.push(p.estado);
  return partes.filter(Boolean).join(", ");
}

async function buscarPhoton(consulta, bias) {
  const chave = normalizar(consulta);
  if (cacheBusca.has(chave)) return cacheBusca.get(chave);
  const params = new URLSearchParams({ q: consulta, limit: "8" });
  if (bias) { params.set("lat", String(bias[0])); params.set("lon", String(bias[1])); }
  const resp = await fetch(`https://photon.komoot.io/api/?${params}`);
  if (!resp.ok) throw new Error("photon");
  const dados = await resp.json();
  const lugares = (dados.features || [])
    .filter((f) => f.properties.countrycode === "BR")
    .map((f) => {
      const p = f.properties;
      return {
        nome: p.name || p.street || p.city || consulta,
        rua: p.street,
        bairro: p.district || p.locality,
        cidade: p.city,
        estado: p.state,
        tipo: p.osm_value,
        coords: [f.geometry.coordinates[1], f.geometry.coordinates[0]],
      };
    });
  const vistos = new Set();
  const unicos = lugares.filter((l) => {
    const k = normalizar(rotuloLugar(l));
    if (vistos.has(k)) return false;
    vistos.add(k);
    return true;
  });
  cacheBusca.set(chave, unicos);
  return unicos;
}

async function sugerir(texto, bias) {
  const { querRodoviaria, cidade } = interpretar(texto);
  const locais = [];
  if (RODOVIARIAS[cidade] && (querRodoviaria || cidade === normalizar(texto))) {
    locais.push(...RODOVIARIAS[cidade]);
  }
  const palavras = normalizar(texto).split(" ").filter((p) => p.length >= 4);
  const locaisPontuados = LUGARES
    .map((lugar) => {
      const candidatos = [normalizar(lugar.nome), normalizar(lugar.cidade || ""), ...lugar.apelidos];
      const pontos = palavras.reduce((soma, palavra) => soma + (candidatos.some((c) => c.includes(palavra)) ? palavra.length : 0), 0);
      return { lugar, pontos };
    })
    .filter(({ pontos }) => pontos > 0)
    .sort((a, b) => b.pontos - a.pontos);
  locais.push(...locaisPontuados.map(({ lugar }) => lugar));
  let remotos;
  try {
    remotos = await buscarPhoton(querRodoviaria && cidade ? `rodoviaria ${cidade}` : texto, bias);
    if (querRodoviaria && cidade) {
      remotos = remotos.filter((l) => normalizar(l.cidade || "") === cidade || normalizar(l.nome).includes(cidade));
    }
  } catch {
    remotos = [];
  }
  const vistos = new Set();
  return [...locais, ...remotos].filter((l) => {
    const k = normalizar(l.nome) + "|" + normalizar(l.cidade || "");
    if (vistos.has(k)) return false;
    vistos.add(k);
    return true;
  }).slice(0, 7);
}

async function resolverTexto(texto, bias) {
  const { querRodoviaria, cidade } = interpretar(texto);
  if (RODOVIARIAS[cidade]) {
    return RODOVIARIAS[cidade].find((r) => r.principal) || RODOVIARIAS[cidade][0];
  }
  const sugestoes = await sugerir(texto, bias);
  if (querRodoviaria) {
    const estacao = sugestoes.find((s) => s.tipo === "bus_station");
    if (estacao) return estacao;
  }
  return sugestoes[0] || null;
}

function distanciaKm(a, b) {
  const rad = (g) => (g * Math.PI) / 180;
  const dLat = rad(b[0] - a[0]);
  const dLon = rad(b[1] - a[1]);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a[0])) * Math.cos(rad(b[0])) * Math.sin(dLon / 2) ** 2;
  return 6371 * 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h));
}

async function rodoviariaPerto(origemLugar) {
  const candidatas = Object.values(RODOVIARIAS).flat()
    .map((r) => ({ ...r, km: distanciaKm(origemLugar.coords, r.coords) }))
    .filter((r) => r.km > 0.3 && r.km < 15);
  {
    try {
      const achadas = await buscarPhoton(origemLugar.cidade ? `rodoviaria ${origemLugar.cidade}` : "rodoviaria", origemLugar.coords);
      for (const lugar of achadas) {
        const km = distanciaKm(origemLugar.coords, lugar.coords);
        const ehTerminal = ["bus_station", "bus_stop"].includes(lugar.tipo) || /rodoviari|terminal/i.test(lugar.nome);
        if (ehTerminal && km > 0.3 && km < 15) candidatas.push({ ...lugar, km });
      }
    } catch { /* usa a lista conhecida */ }
  }
  candidatas.sort((a, b) => a.km - b.km);
  return candidatas[0] || null;
}

async function rotaOSRM(perfil, de, para) {
  const coords = `${de[1]},${de[0]};${para[1]},${para[0]}`;
  const resp = await fetch(
    `https://routing.openstreetmap.de/routed-${perfil}/route/v1/driving/${coords}?overview=full&geometries=geojson`
  );
  if (!resp.ok) throw new Error("osrm");
  const dados = await resp.json();
  const rota = dados.routes?.[0];
  if (!rota) throw new Error("sem rota");
  return {
    pontos: rota.geometry.coordinates.map(([lon, lat]) => [lat, lon]),
    km: rota.distance / 1000,
    minutos: Math.max(1, Math.round(rota.duration / 60)),
  };
}

// Fala em fila: nunca corta a frase anterior. Resolve no onend, com
// tempo estimado de reserva se o navegador não disparar o evento.
let filaFala = Promise.resolve();
let geracaoFala = 0;
function falar(texto) {
  if (!("speechSynthesis" in window)) return Promise.resolve();
  const minhaGeracao = geracaoFala;
  filaFala = filaFala.then(() => new Promise((resolve) => {
    if (minhaGeracao !== geracaoFala) { resolve(); return; }
    const u = new SpeechSynthesisUtterance(texto);
    u.lang = "pt-BR";
    u.rate = 0.95;
    let feito = false;
    const fim = () => { if (!feito) { feito = true; resolve(); } };
    u.onend = fim;
    u.onerror = fim;
    window.speechSynthesis.speak(u);
    setTimeout(fim, Math.max(2500, texto.length * 110));
  }));
  return filaFala;
}
function pararFala() {
  geracaoFala += 1;
  filaFala = Promise.resolve();
  if ("speechSynthesis" in window) window.speechSynthesis.cancel();
}

function CampoLugar({ rotulo, valor, aoMudar, aoEscolher, bias, placeholder, children }) {
  const [sugestoes, setSugestoes] = useState([]);
  const [aberto, setAberto] = useState(false);
  const [ativo, setAtivo] = useState(-1);
  const [buscando, setBuscando] = useState(false);
  const timer = useRef(null);
  const id = useId().replace(/:/g, "");

  function agendar(texto) {
    clearTimeout(timer.current);
    if (normalizar(texto).length < 3) { setSugestoes([]); setAberto(false); return; }
    setBuscando(true);
    timer.current = setTimeout(async () => {
      const achadas = await sugerir(texto, bias);
      setSugestoes(achadas);
      setAberto(true);
      setAtivo(-1);
      setBuscando(false);
    }, 350);
  }

  function escolher(lugar) {
    aoEscolher(lugar);
    setAberto(false);
    setSugestoes([]);
  }

  return (
    <div className="demo-campo">
      <label htmlFor={id}>{rotulo}</label>
      <div className="demo-input-wrap">
        <input
          id={id}
          role="combobox"
          aria-expanded={aberto}
          aria-controls={`${id}-lista`}
          aria-activedescendant={ativo >= 0 ? `${id}-op-${ativo}` : undefined}
          aria-autocomplete="list"
          autoComplete="off"
          value={valor}
          placeholder={placeholder}
          onChange={(e) => { aoMudar(e.target.value); agendar(e.target.value); }}
          onFocus={() => { if (sugestoes.length) setAberto(true); else agendar(valor); }}
          onBlur={() => setTimeout(() => setAberto(false), 180)}
          onKeyDown={(e) => {
            if (e.key === "ArrowDown") { e.preventDefault(); setAberto(true); setAtivo((a) => Math.min(a + 1, sugestoes.length - 1)); }
            else if (e.key === "ArrowUp") { e.preventDefault(); setAtivo((a) => Math.max(a - 1, -1)); }
            else if (e.key === "Enter" && aberto && ativo >= 0) { e.preventDefault(); escolher(sugestoes[ativo]); }
            else if (e.key === "Escape") setAberto(false);
          }}
        />
        {children}
      </div>
      {aberto && (
        <ul className="demo-lista" role="listbox" id={`${id}-lista`} aria-label={`Sugestões de ${rotulo.toLowerCase()}`}>
          {buscando && <li className="demo-lista-info" role="presentation">Buscando lugares reais...</li>}
          {!buscando && sugestoes.length === 0 && (
            <li className="demo-lista-info" role="presentation">Nenhum lugar encontrado. Confira o nome ou tente a cidade.</li>
          )}
          {sugestoes.map((lugar, i) => (
            <li
              key={rotuloLugar(lugar) + i}
              id={`${id}-op-${i}`}
              role="option"
              aria-selected={i === ativo}
              className={i === ativo ? "ativa" : ""}
              onMouseDown={(e) => { e.preventDefault(); escolher(lugar); }}
              onMouseEnter={() => setAtivo(i)}
            >
              <strong>{lugar.nome}</strong>
              <span>{[lugar.rua, lugar.bairro, lugar.cidade, lugar.estado].filter(Boolean).join(", ")}</span>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

export default function DemoMapa() {
  const [origemTexto, setOrigemTexto] = useState("Terminal Santo Antônio, Sorocaba");
  const [destinoTexto, setDestinoTexto] = useState("");
  const [origem, setOrigem] = useState(LUGARES[0]);
  const [destino, setDestino] = useState(null);
  const [rota, setRota] = useState(null);
  const [passo, setPasso] = useState(-1);
  const [aviso, setAviso] = useState("");
  const [carregando, setCarregando] = useState(false);
  const [localizando, setLocalizando] = useState(false);
  const mapaRef = useRef(null);
  const camadaRef = useRef(null);
  const simulacaoRef = useRef(0);

  useEffect(() => {
    if (!mapaRef.current) {
      mapaRef.current = L.map("mapa-demo", { scrollWheelZoom: false }).setView(SOROCABA, 13);
      L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
        attribution: "© OpenStreetMap contributors",
        maxZoom: 19,
        className: "tiles-demo",
      }).addTo(mapaRef.current);
      camadaRef.current = L.layerGroup().addTo(mapaRef.current);
    }
    return () => { simulacaoRef.current += 1; pararFala(); };
  }, []);

  function desenhar(dados) {
    camadaRef.current.clearLayers();
    const todos = [];
    if (dados.caminhada) {
      L.polyline(dados.caminhada.pontos, { color: "#17171d", weight: 4, dashArray: "2 9", lineCap: "round" }).addTo(camadaRef.current);
      todos.push(...dados.caminhada.pontos);
    }
    L.polyline(dados.principal.pontos, { color: "#ffffff", weight: 10, opacity: 0.9, lineCap: "round" }).addTo(camadaRef.current);
    L.polyline(dados.principal.pontos, { color: "#7c3aed", weight: 5, lineCap: "round" }).addTo(camadaRef.current);
    todos.push(...dados.principal.pontos);
    dados.paradas.forEach((parada, i) => {
      const ultimo = i === dados.paradas.length - 1;
      const icone = L.divIcon({
        className: "marcador-demo-wrap",
        html: `<span class="marcador-demo${ultimo ? " marcador-destino" : ""}">${ultimo ? "●" : i + 1}</span>`,
        iconSize: [30, 30],
        iconAnchor: [15, 15],
      });
      L.marker(parada.coords, { icon: icone, title: parada.nome })
        .bindPopup(`<strong>${parada.nome}</strong><br>${parada.detalhe}`)
        .addTo(camadaRef.current);
    });
    mapaRef.current.fitBounds(todos, { padding: [44, 44] });
  }

  async function montar(origemLugar, destinoLugar) {
    const kmDireto = distanciaKm(origemLugar.coords, destinoLugar.coords);
    let embarque = null;
    if (origemLugar.localizacao || kmDireto > 25) {
      embarque = await rodoviariaPerto(origemLugar);
    }
    let caminhada = null;
    if (embarque) {
      try {
        caminhada = await rotaOSRM("foot", origemLugar.coords, embarque.coords);
      } catch {
        caminhada = { pontos: [origemLugar.coords, embarque.coords], km: embarque.km, minutos: Math.max(1, Math.round(embarque.km * 12)) };
      }
    }
    const inicioPrincipal = embarque || origemLugar;
    let principal;
    let estimado = false;
    try {
      principal = await rotaOSRM("car", inicioPrincipal.coords, destinoLugar.coords);
    } catch {
      const km = distanciaKm(inicioPrincipal.coords, destinoLugar.coords);
      principal = { pontos: [inicioPrincipal.coords, destinoLugar.coords], km, minutos: Math.max(5, Math.round(km * 1.4)) };
      estimado = true;
    }
    const paradas = [
      { nome: origemLugar.nome, coords: origemLugar.coords, detalhe: embarque ? "Você sai daqui a pé, pelo trecho pontilhado." : "Embarque aqui." },
      ...(embarque ? [{ nome: embarque.nome, coords: embarque.coords, detalhe: "Embarque aqui no ônibus da demonstração." }] : []),
      { nome: destinoLugar.nome, coords: destinoLugar.coords, detalhe: "Você desce aqui." },
    ];
    return { origemLugar, destinoLugar, embarque, caminhada, principal, paradas, estimado };
  }

  async function buscar(simularDepois = false) {
    simulacaoRef.current += 1;
    pararFala();
    setCarregando(true);
    setPasso(-1);
    try {
      const origemLugar = origem && (origem.localizacao || normalizar(origemTexto) === normalizar(rotuloLugar(origem)))
        ? origem
        : await resolverTexto(origemTexto, null);
      const destinoLugar = destino && normalizar(destinoTexto) === normalizar(rotuloLugar(destino))
        ? destino
        : await resolverTexto(destinoTexto, origemLugar?.coords || null);
      if (!origemLugar) {
        setAviso(`Não encontrei a origem "${origemTexto}". Toque em uma sugestão da lista ou use sua localização.`);
        return null;
      }
      if (!destinoLugar) {
        setAviso(`Não encontrei "${destinoTexto}". Tente o nome da cidade, por exemplo São Paulo, Campinas ou Joinville, e escolha uma sugestão.`);
        falar(`Não encontrei ${destinoTexto}. Tente o nome da cidade.`);
        return null;
      }
      if (distanciaKm(origemLugar.coords, destinoLugar.coords) < 0.3) {
        setRota(null);
        const texto = `Você já está em ${destinoLugar.nome}. Escolha outro destino para ver uma rota.`;
        setAviso(texto);
        falar(texto);
        return null;
      }
      setOrigem(origemLugar);
      setDestino(destinoLugar);
      setOrigemTexto(rotuloLugar(origemLugar));
      setDestinoTexto(rotuloLugar(destinoLugar));
      const dados = await montar(origemLugar, destinoLugar);
      setRota(dados);
      desenhar(dados);
      const km = dados.principal.km.toFixed(dados.principal.km < 10 ? 1 : 0).replace(".", ",");
      const texto = dados.embarque
        ? `Rota para ${destinoLugar.nome} encontrada. Caminhe até ${dados.embarque.nome}, pelo trecho pontilhado, e embarque lá. São cerca de ${km} quilômetros, estimativa de ${dados.principal.minutos} minutos de viagem nesta demonstração. Você desce em ${destinoLugar.nome}.`
        : `Rota para ${destinoLugar.nome} encontrada. São cerca de ${km} quilômetros, estimativa de ${dados.principal.minutos} minutos nesta demonstração. Você desce em ${destinoLugar.nome}.`;
      setAviso(texto);
      if (simularDepois) {
        await falar(texto);
        simular(dados);
      } else {
        falar(texto);
      }
      return dados;
    } finally {
      setCarregando(false);
    }
  }

  async function simular(dados = rota) {
    if (!dados) { await buscar(true); return; }
    const minha = ++simulacaoRef.current;
    pararFala();
    const falas = [];
    if (dados.caminhada && dados.embarque) {
      falas.push(`Saindo de ${dados.origemLugar.nome}. Caminhe pelo trecho pontilhado até ${dados.embarque.nome}. São cerca de ${Math.max(1, Math.round(dados.caminhada.km * 1000))} metros, uns ${dados.caminhada.minutos} minutos a pé.`);
      falas.push(`Você chegou a ${dados.embarque.nome}. Embarque no ônibus sentido ${dados.destinoLugar.nome}.`);
    } else {
      falas.push(`Embarcando em ${dados.origemLugar.nome}, no ônibus sentido ${dados.destinoLugar.nome}.`);
    }
    falas.push(`Viagem em andamento. Faltam cerca de ${dados.principal.minutos} minutos para ${dados.destinoLugar.nome}. Eu aviso quando estiver chegando.`);
    falas.push(`Próxima parada é a sua: ${dados.destinoLugar.nome}. Prepare-se para descer.`);
    falas.push("Você chegou ao destino. Desça com calma, a porta está à sua direita.");
    for (let i = 0; i < falas.length; i += 1) {
      if (simulacaoRef.current !== minha) return;
      setPasso(Math.min(i, dados.paradas.length - 1));
      setAviso(falas[i]);
      await falar(falas[i]);
      if (simulacaoRef.current !== minha) return;
      await new Promise((r) => setTimeout(r, 900));
    }
  }

  function usarLocalizacao() {
    if (!("geolocation" in navigator)) {
      setAviso("Seu navegador não oferece localização aqui. Digite a origem, com bairro e cidade, e escolha uma sugestão.");
      return;
    }
    simulacaoRef.current += 1;
    pararFala();
    setLocalizando(true);
    setRota(null);
    setPasso(-1);
    camadaRef.current?.clearLayers();
    setAviso("Pedindo sua localização ao navegador. Permita o acesso para eu puxar a cidade onde você está agora.");

    let melhor = null;
    let encerrado = false;
    let watchId = null;
    let limite = null;

    const concluir = async (pos) => {
      if (encerrado) return;
      encerrado = true;
      clearTimeout(limite);
      if (watchId !== null) navigator.geolocation.clearWatch(watchId);
      const coords = [pos.coords.latitude, pos.coords.longitude];
      const precisao = Math.round(pos.coords.accuracy || 0);
      let lugar = { nome: "Sua localização", coords, localizacao: true, precisao };
      try {
        const resp = await fetch(`https://photon.komoot.io/reverse?lat=${coords[0]}&lon=${coords[1]}&limit=5`);
        if (!resp.ok) throw new Error("reverse");
        const dados = await resp.json();
        const props = (dados.features || []).map((f) => f.properties).find((pr) => pr.city) || dados.features?.[0]?.properties;
        if (props) {
          lugar = {
            nome: props.street || props.district || props.locality || props.city || "Sua localização",
            rua: props.street,
            bairro: props.district || props.locality,
            cidade: props.city,
            estado: props.state,
            coords,
            localizacao: true,
            precisao,
          };
        }
      } catch { /* coordenadas reais valem mesmo sem nome da rua */ }
      setOrigem(lugar);
      setOrigemTexto(rotuloLugar(lugar));
      setLocalizando(false);
      if (mapaRef.current && camadaRef.current) {
        camadaRef.current.clearLayers();
        if (precisao > 0) {
          L.circle(coords, { radius: precisao, color: "#7c3aed", weight: 1, fillOpacity: 0.12 }).addTo(camadaRef.current);
        }
        const icone = L.divIcon({
          className: "marcador-demo-wrap",
          html: '<span class="marcador-demo">1</span>',
          iconSize: [30, 30],
          iconAnchor: [15, 15],
        });
        L.marker(coords, { icon: icone, title: rotuloLugar(lugar) })
          .bindPopup(`<strong>${rotuloLugar(lugar)}</strong><br>Você está aqui, segundo o navegador.`)
          .addTo(camadaRef.current)
          .openPopup();
        mapaRef.current.setView(coords, precisao > 3000 ? 11 : precisao > 800 ? 13 : 15);
      }
      const onde = lugar.cidade ? `${lugar.bairro ? `${lugar.bairro}, ` : ""}${lugar.cidade}${lugar.estado ? `, ${lugar.estado}` : ""}` : "sua posição";
      const texto = precisao > 800
        ? `Localização aproximada encontrada: ${onde}, com margem de cerca de ${precisao >= 1000 ? `${(precisao / 1000).toFixed(1).replace(".", ",")} quilômetros` : `${precisao} metros`}. No computador o navegador pode localizar pela rede e errar a cidade. Se não for onde você está, edite a origem com seu bairro e cidade e escolha a sugestão. Se estiver certo, diga o destino e toque em simular.`
        : `Localização encontrada: ${onde}. Agora diga o destino e toque em simular. Mostro o trecho a pé pontilhado até o embarque mais próximo de você e depois a rota.`;
      setAviso(texto);
      falar(texto);
    };

    const falhar = (erro) => {
      if (encerrado) return;
      if (melhor) { concluir(melhor); return; }
      encerrado = true;
      clearTimeout(limite);
      if (watchId !== null) navigator.geolocation.clearWatch(watchId);
      setLocalizando(false);
      const texto = erro?.code === 1
        ? "Você não permitiu a localização, sem problema. Digite de onde você sai, com bairro e cidade, e escolha uma sugestão da lista."
        : erro?.code === 3
          ? "A localização demorou demais e não respondeu. Tente de novo ou digite seu bairro e cidade na origem."
          : "Não consegui obter sua localização agora. Tente de novo ou digite seu bairro e cidade na origem.";
      setAviso(texto);
      falar(texto);
    };

    limite = setTimeout(() => {
      if (melhor) concluir(melhor);
      else falhar({ code: 3 });
    }, 12000);
    watchId = navigator.geolocation.watchPosition(
      (pos) => {
        const primeiro = !melhor;
        if (!melhor || pos.coords.accuracy < melhor.coords.accuracy) melhor = pos;
        if (pos.coords.accuracy <= 500) concluir(pos);
        else if (primeiro) {
          clearTimeout(limite);
          limite = setTimeout(() => concluir(melhor), 4000);
        }
      },
      falhar,
      { enableHighAccuracy: true, timeout: 12000, maximumAge: 0 }
    );
  }

  function ouvir() {
    const Rec = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (!Rec) {
      setAviso("Seu navegador não suporta reconhecimento de voz aqui. No Chrome funciona. Você também pode digitar o destino.");
      return;
    }
    pararFala();
    const rec = new Rec();
    rec.lang = "pt-BR";
    rec.onresult = (e) => {
      const dito = e.results[0][0].transcript;
      setDestino(null);
      setDestinoTexto(dito);
      setAviso(`Ouvi: "${dito}". Toque em Simular viagem que eu levo você ao destino principal, ou escolha uma sugestão da lista.`);
    };
    rec.onerror = () => setAviso("Não consegui ouvir. Tente de novo ou digite o destino.");
    rec.start();
    setAviso("Ouvindo. Diga para onde você quer ir, por exemplo: rodoviária de São Paulo, Campinas ou Joinville.");
  }

  const favoritos = ["Rodoviária de São Paulo", "Campinas", "Joinville", "UNISO Cidade Universitária", "Shopping Iguatemi Esplanada"];

  return (
    <section id="demo" className="demo-secao" aria-label="Demonstração do mapa e das rotas">
      <div className="secao demo-layout">
        <div className="demo-copy">
          <h2>Experimente a ideia</h2>
          <p className="secao-sub">
            Lugares e trajeto reais do OpenStreetMap, sem login. Digite ou fale a origem e o destino, escolha uma
            sugestão ou toque em simular que a demonstração entende a cidade e leva você à rodoviária principal dela.
            Linha e horário do ônibus são estimativa da demonstração, não dado real de transporte.
          </p>
          <ul className="demo-copy-lista">
            <li><strong>Favoritos de um toque.</strong> Lugares frequentes ficam na tela inicial, como no aplicativo.</li>
            <li><strong>Mapa com a viagem em etapas.</strong> Caminhada pontilhada, embarque e descida, um passo de cada vez.</li>
            <li><strong>Voz que espera você ouvir.</strong> Cada aviso termina antes do próximo começar.</li>
          </ul>
        </div>
        <div className="demo-phone">
          <div className="demo-phone-botoes" aria-hidden="true"><span /><span /><span /></div>
          <div className="demo-phone-screen">
            <div className="demo-statusbar" aria-hidden="true">
              <span>9:41</span>
              <span className="demo-dynamic-island" />
              <span className="demo-status-icons"><i /><i /><i /></span>
            </div>
            <div className="demo-appbar">
              <img src="/logo-inclusav.png" alt="" width={34} height={34} />
              <div>
                <strong>Inclusa Vision</strong>
                <span>Para onde você vai hoje?</span>
              </div>
            </div>
            <form className="demo-form" onSubmit={(e) => { e.preventDefault(); buscar(false); }}>
              <div className="demo-campos">
                <CampoLugar
                  rotulo="De onde você sai"
                  valor={origemTexto}
                  bias={null}
                  placeholder="Ex.: seu bairro e sua cidade"
                  aoMudar={(t) => { setOrigemTexto(t); setOrigem(null); }}
                  aoEscolher={(lugar) => { setOrigem(lugar); setOrigemTexto(rotuloLugar(lugar)); }}
                >
                  <button type="button" className="demo-local" onClick={usarLocalizacao} disabled={localizando} aria-busy={localizando} aria-label="Usar minha localização como origem" title={localizando ? "Buscando sua localização" : "Usar minha localização"}>
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true">
                      <circle cx="12" cy="12" r="3" />
                      <path d="M12 2v3M12 19v3M2 12h3M19 12h3" />
                      <circle cx="12" cy="12" r="8" />
                    </svg>
                  </button>
                </CampoLugar>
                <CampoLugar
                  rotulo="Para onde você quer ir"
                  valor={destinoTexto}
                  bias={origem?.coords || null}
                  placeholder="Ex.: rodoviária de São Paulo"
                  aoMudar={(t) => { setDestinoTexto(t); setDestino(null); }}
                  aoEscolher={(lugar) => { setDestino(lugar); setDestinoTexto(rotuloLugar(lugar)); }}
                />
              </div>
              <p className="demo-favoritos-titulo" id="demo-favoritos-titulo">Favoritos</p>
              <div className="demo-sugestoes" role="group" aria-labelledby="demo-favoritos-titulo">
                {favoritos.map((nome) => (
                  <button key={nome} type="button" onClick={() => { setDestino(null); setDestinoTexto(nome); }}>
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 2.5l2.9 6 6.6.9-4.8 4.6 1.2 6.5L12 17.4l-5.9 3.1 1.2-6.5L2.5 9.4l6.6-.9z" /></svg>
                    {nome}
                  </button>
                ))}
              </div>
              <div className="demo-botoes">
                <button type="submit" className="demo-buscar" disabled={carregando || localizando} aria-label="Buscar rota">
                  {carregando ? "Buscando..." : "Buscar rota"}
                </button>
                <button type="button" onClick={ouvir} aria-label="Falar o destino por voz">Falar destino</button>
                <button type="button" onClick={() => (rota && destino ? simular() : buscar(true))} disabled={carregando || localizando} aria-label="Simular a viagem com notificações e voz">
                  Simular viagem
                </button>
              </div>
            </form>
            <div id="mapa-demo" role="img" aria-label="Mapa com o trajeto da rota desenhado" />
            {aviso && <p aria-live="polite" className="demo-aviso">{aviso}</p>}
            {rota && (
              <>
                <p className="demo-linha">
                  {rota.origemLugar.nome} até {rota.destinoLugar.nome} · cerca de {rota.principal.km.toFixed(rota.principal.km < 10 ? 1 : 0).replace(".", ",")} km · estimativa de {rota.principal.minutos} min{rota.estimado ? " · trajeto estimado" : ""}
                </p>
                <ol className="demo-passos" aria-label="Passo a passo da rota">
                  {rota.paradas.map((parada, i) => (
                    <li key={parada.nome + i} className={i === passo ? "atual" : ""}>
                      {i + 1}. {parada.nome}, {parada.detalhe}
                    </li>
                  ))}
                </ol>
              </>
            )}
            <p className="demo-fonte">Lugares e rotas: © OpenStreetMap contributors, busca Photon e rota OSRM. Uso leve da demonstração.</p>
            <div className="demo-home-indicator" aria-hidden="true" />
          </div>
        </div>
      </div>
    </section>
  );
}
