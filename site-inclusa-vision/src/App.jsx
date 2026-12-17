import { useEffect, useRef, useState } from "react";
import { motion, useReducedMotion, useScroll, useSpring } from "framer-motion";
import { ArrowDown, ArrowUpRight, Bus, Ear, MapPin, Menu, Radio, Vibrate, Volume2, X } from "lucide-react";
import DemoMapa from "./DemoMapa.jsx";

const NAV = [
  ["O problema", "#problema"],
  ["Como funciona", "#como-funciona"],
  ["Demonstração", "#demo"],
  ["Estado do projeto", "#estado"],
  ["Contato", "#contato"],
];

const AVISOS = [
  { etapa: "Na parada", texto: "Linha 52, sentido Centro. Chega em 3 minutos.", detalhe: "Você sabe qual ônibus vem antes de ele aparecer." },
  { etapa: "Chegando", texto: "Seu ônibus está chegando. Prepare-se para embarcar.", detalhe: "Voz e vibração no momento certo, sem depender de ninguém." },
  { etapa: "Na viagem", texto: "Passando pelo Parque das Águas. Faltam 2 paradas.", detalhe: "Cada parada é anunciada durante o trajeto." },
  { etapa: "Destino", texto: "Próxima parada é a sua. Desça com calma.", detalhe: "Aviso com antecedência para descer sem pressa." },
];

const ETAPAS = [
  { titulo: "O ônibus se anuncia", texto: "A visão do projeto: um sinal de radiofrequência no veículo avisa os celulares próximos. O aparelho reconhece a linha que está chegando, mesmo sem a pessoa enxergar o letreiro." },
  { titulo: "O celular fala", texto: "Voz em português e vibração contam o que importa: qual linha é, para onde vai, quando chegou e quando é hora de embarcar." },
  { titulo: "A viagem é acompanhada", texto: "Parada a parada, o aplicativo anuncia onde o ônibus está e quantas faltam. No destino, avisa antes, com tempo para se levantar e descer." },
];

const ESTADO = [
  ["Demonstração de rota com voz", "Funciona neste site: mapa, busca de rota, voz e simulação da viagem, com dados simulados de Sorocaba.", "Pronto"],
  ["API do Inclusa Vision", "Node.js, Express, MySQL e JWT para linhas, paradas, favoritos e login. Testes automatizados e CI no GitHub.", "Pronto"],
  ["Aplicativo móvel", "Protótipo em Flutter com telas de login, rotas e favoritos, ainda em desenvolvimento.", "Protótipo"],
  ["Detecção por radiofrequência", "O ônibus se anunciando para o celular é a visão do projeto. Ainda não foi construído nem testado em campo.", "Visão"],
  ["Validação com usuários", "Testes com pessoas com deficiência visual são o próximo passo planejado, ainda não realizados.", "Próximo passo"],
];

function Radar() {
  const ref = useRef(null);
  const reduced = useReducedMotion();
  useEffect(() => {
    const canvas = ref.current;
    const ctx = canvas.getContext("2d");
    let raf;
    let t = 0;
    const draw = () => {
      const { width: w, height: h } = canvas;
      const cx = w / 2;
      const cy = h / 2;
      ctx.clearRect(0, 0, w, h);
      for (let i = 0; i < 5; i += 1) {
        const r = ((t * 0.35 + i * 0.2) % 1) * (w / 2);
        ctx.beginPath();
        ctx.arc(cx, cy, r, 0, Math.PI * 2);
        ctx.strokeStyle = `rgba(167,139,250,${0.35 * (1 - r / (w / 2))})`;
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }
      [0.25, 0.5, 0.75, 1].forEach((f) => {
        ctx.beginPath();
        ctx.arc(cx, cy, (w / 2) * f, 0, Math.PI * 2);
        ctx.strokeStyle = "rgba(255,255,255,0.07)";
        ctx.lineWidth = 1;
        ctx.stroke();
      });
      const ang = t * 0.9;
      const grad = ctx.createConicGradient ? null : null;
      void grad;
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.arc(cx, cy, w / 2, ang, ang + 0.5);
      ctx.closePath();
      ctx.fillStyle = "rgba(139,92,246,0.08)";
      ctx.fill();
      const dist = (0.85 - ((t * 0.08) % 0.7)) * (w / 2);
      const bx = cx + Math.cos(-0.6) * dist;
      const by = cy + Math.sin(-0.6) * dist;
      ctx.beginPath();
      ctx.arc(bx, by, 7, 0, Math.PI * 2);
      ctx.fillStyle = "#a78bfa";
      ctx.fill();
      ctx.beginPath();
      ctx.arc(cx, cy, 5, 0, Math.PI * 2);
      ctx.fillStyle = "#ffffff";
      ctx.fill();
      t += 0.016;
      if (!reduced) raf = requestAnimationFrame(draw);
    };
    draw();
    return () => cancelAnimationFrame(raf);
  }, [reduced]);
  return <canvas ref={ref} width={720} height={720} className="radar" aria-hidden="true" />;
}

function Telefone() {
  const [i, setI] = useState(0);
  const [tilt, setTilt] = useState({ x: 0, y: 0 });
  const reduced = useReducedMotion();
  useEffect(() => {
    if (reduced) return undefined;
    const id = setInterval(() => setI((v) => (v + 1) % AVISOS.length), 3400);
    return () => clearInterval(id);
  }, [reduced]);
  const aviso = AVISOS[i];
  return (
    <div
      className="phone-wrap"
      onMouseMove={(e) => {
        if (reduced) return;
        const r = e.currentTarget.getBoundingClientRect();
        setTilt({ x: ((e.clientY - r.top) / r.height - 0.5) * -10, y: ((e.clientX - r.left) / r.width - 0.5) * 14 });
      }}
      onMouseLeave={() => setTilt({ x: 0, y: 0 })}
    >
      <div className="phone" style={{ transform: `rotateX(${tilt.x}deg) rotateY(${tilt.y}deg)` }}>
        <div className="phone-notch" aria-hidden="true" />
        <p className="phone-etapa">{aviso.etapa}</p>
        <div className="phone-icone" aria-hidden="true"><Volume2 size={26} /></div>
        <p key={i} className="phone-texto">{aviso.texto}</p>
        <div className="onda" aria-hidden="true">
          {[0.5, 0.9, 0.35, 1, 0.6, 0.85, 0.4, 0.95, 0.55, 0.75, 0.3, 0.8].map((h, idx) => (
            <span key={idx} style={{ "--h": h, animationDelay: `${idx * 0.09}s` }} />
          ))}
        </div>
        <p className="phone-detalhe">{aviso.detalhe}</p>
        <div className="phone-progresso" aria-hidden="true">
          {AVISOS.map((a, idx) => (
            <span key={a.etapa} className={idx <= i ? "ativo" : ""} />
          ))}
        </div>
        <p className="phone-rodape"><Bus size={15} aria-hidden="true" /> Linha 52 · Circular Centro</p>
      </div>
    </div>
  );
}

function Navbar() {
  const [open, setOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 24);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);
  return (
    <header className={`nav ${scrolled ? "nav-fundo" : ""}`}>
      <a className="marca" href="#inicio" aria-label="Inclusa Vision, voltar ao início">
        <img src="/logo-inclusav.png" alt="" width={34} height={34} />
        <span>Inclusa<em>Vision</em></span>
      </a>
      <nav className="nav-links" aria-label="Navegação principal">
        {NAV.map(([label, href]) => (
          <a key={href} href={href}>{label}</a>
        ))}
      </nav>
      <a className="nav-cta" href="#demo">Testar a demonstração</a>
      <button
        className="hamburger"
        type="button"
        aria-label={open ? "Fechar menu" : "Abrir menu"}
        aria-expanded={open}
        aria-controls="menu-mobile"
        onClick={() => setOpen((v) => !v)}
      >
        {open ? <X size={24} aria-hidden="true" /> : <Menu size={24} aria-hidden="true" />}
      </button>
      {open && (
        <nav id="menu-mobile" className="menu-mobile" aria-label="Menu">
          {NAV.map(([label, href]) => (
            <a key={href} href={href} onClick={() => setOpen(false)}>{label}</a>
          ))}
          <a href="#demo" onClick={() => setOpen(false)}>Testar a demonstração</a>
        </nav>
      )}
    </header>
  );
}

const revelar = {
  initial: { opacity: 0, y: 36 },
  whileInView: { opacity: 1, y: 0 },
  viewport: { once: true, margin: "-60px" },
  transition: { duration: 0.7, ease: [0.22, 1, 0.36, 1] },
};

export default function App() {
  const rotaRef = useRef(null);
  const { scrollYProgress } = useScroll({ target: rotaRef, offset: ["start 75%", "end 45%"] });
  const progresso = useSpring(scrollYProgress, { stiffness: 90, damping: 24 });
  return (
    <div id="inicio" className="pagina">
      <a className="pular" href="#demo">Pular para a demonstração</a>
      <Navbar />
      <main>
        <section className="hero" aria-label="Apresentação do Inclusa Vision">
          <div className="hero-texto">
            <motion.p {...revelar} className="hero-tag"><Radio size={15} aria-hidden="true" /> Acessibilidade no transporte público</motion.p>
            <motion.h1 {...revelar} transition={{ ...revelar.transition, delay: 0.08 }}>
              Quem não enxerga o ônibus também tem o direito de saber que ele chegou.
            </motion.h1>
            <motion.p {...revelar} transition={{ ...revelar.transition, delay: 0.16 }} className="hero-sub">
              O Inclusa Vision é um projeto para pessoas com deficiência visual: o celular percebe o ônibus
              chegando, fala qual linha é, acompanha a viagem parada a parada e avisa a hora de descer.
            </motion.p>
            <motion.div {...revelar} transition={{ ...revelar.transition, delay: 0.24 }} className="hero-acoes">
              <a className="botao botao-principal" href="#demo">Experimentar a demonstração <ArrowDown size={17} aria-hidden="true" /></a>
              <a className="botao botao-fantasma" href="#como-funciona">Como funciona</a>
            </motion.div>
            <motion.ul {...revelar} transition={{ ...revelar.transition, delay: 0.32 }} className="hero-provas">
              <li><Ear size={16} aria-hidden="true" /> Voz em português</li>
              <li><Vibrate size={16} aria-hidden="true" /> Alertas por vibração</li>
              <li><MapPin size={16} aria-hidden="true" /> Rota parada a parada</li>
            </motion.ul>
          </div>
          <div className="hero-visual">
            <Radar />
            <Telefone />
          </div>
        </section>

        <section id="problema" className="secao problema" aria-label="O problema">
          <motion.h2 {...revelar}>Na parada, quem não enxerga depende de perguntar.</motion.h2>
          <div className="problema-grade">
            <motion.p {...revelar} className="problema-lead">
              O letreiro do ônibus é visual. O ponto não fala. Para milhões de brasileiros com deficiência
              visual, pegar o ônibus certo significa esperar alguém por perto, perguntar, confiar e torcer
              para não perder a parada de descer.
            </motion.p>
            <div className="problema-lista">
              {[
                ["Qual ônibus é esse?", "Sem enxergar o letreiro, não dá para saber a linha nem o sentido do veículo que parou."],
                ["Ele já passou?", "Sem aviso sonoro, a pessoa não sabe se o ônibus dela está chegando, chegou ou já foi embora."],
                ["Onde eu desço?", "Durante a viagem, nenhuma parada é anunciada de forma acessível na maioria dos sistemas."],
              ].map(([titulo, texto], idx) => (
                <motion.article key={titulo} {...revelar} transition={{ ...revelar.transition, delay: idx * 0.08 }}>
                  <h3>{titulo}</h3>
                  <p>{texto}</p>
                </motion.article>
              ))}
            </div>
          </div>
        </section>

        <section id="como-funciona" className="secao" aria-label="Como funciona">
          <motion.h2 {...revelar}>Como funciona</motion.h2>
          <motion.p {...revelar} className="secao-sub">
            A ideia é simples de explicar e difícil de ignorar: o ônibus se anuncia, o celular traduz em voz.
          </motion.p>
          <div className="rota" ref={rotaRef}>
            <div className="rota-trilho" aria-hidden="true">
              <motion.div className="rota-progresso" style={{ scaleY: progresso }} />
            </div>
            {ETAPAS.map((etapa, idx) => (
              <motion.article key={etapa.titulo} {...revelar} className="rota-etapa">
                <span className="rota-ponto" aria-hidden="true">{idx + 1}</span>
                <div>
                  <h3>{etapa.titulo}</h3>
                  <p>{etapa.texto}</p>
                </div>
              </motion.article>
            ))}
          </div>
        </section>

        <DemoMapa />

        <section id="estado" className="secao" aria-label="Estado do projeto">
          <motion.h2 {...revelar}>O que já existe, sem exagero</motion.h2>
          <motion.p {...revelar} className="secao-sub">
            Projeto em construção, com as cartas na mesa: o que funciona hoje, o que é protótipo e o que ainda é visão.
          </motion.p>
          <div className="estado-tabela" role="table" aria-label="Estado de cada parte do projeto">
            {ESTADO.map(([nome, descricao, status], idx) => (
              <motion.div key={nome} {...revelar} transition={{ ...revelar.transition, delay: idx * 0.05 }} className="estado-linha" role="row">
                <h3 role="cell">{nome}</h3>
                <p role="cell">{descricao}</p>
                <span role="cell" className={`status status-${status === "Pronto" ? "pronto" : status === "Visão" ? "visao" : "meio"}`}>{status}</span>
              </motion.div>
            ))}
          </div>
          <motion.div {...revelar} className="codigo-links">
            <a href="https://github.com/pedr0coder/inclusa-vision-api" target="_blank" rel="noreferrer">
              API no GitHub <ArrowUpRight size={16} aria-hidden="true" />
            </a>
            <a href="https://github.com/pedr0coder/Inclusa-Vision-APP" target="_blank" rel="noreferrer">
              Aplicativo e site no GitHub <ArrowUpRight size={16} aria-hidden="true" />
            </a>
          </motion.div>
        </section>

        <section id="contato" className="secao contato" aria-label="Contato">
          <motion.h2 {...revelar}>Transporte público só é público quando todo mundo consegue usar.</motion.h2>
          <motion.p {...revelar}>
            O Inclusa Vision é um projeto de Pedro Cortez Missão, estudante de Análise e Desenvolvimento de
            Sistemas na UNISO, em Sorocaba. Ideias, parcerias e oportunidades são bem-vindas.
          </motion.p>
          <motion.div {...revelar} className="hero-acoes">
            <a className="botao botao-principal" href="mailto:pedrocortezmissao@gmail.com">Falar com o Pedro</a>
            <a className="botao botao-fantasma" href="https://github.com/pedr0coder" target="_blank" rel="noreferrer">
              GitHub <ArrowUpRight size={16} aria-hidden="true" />
            </a>
          </motion.div>
        </section>
      </main>
      <footer className="rodape">
        <span className="marca"><img src="/logo-inclusav.png" alt="" width={26} height={26} /> Inclusa<em>Vision</em></span>
        <p>Projeto de acessibilidade em transporte público · 2026</p>
      </footer>
    </div>
  );
}
