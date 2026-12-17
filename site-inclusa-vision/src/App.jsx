import { useState } from "react";
import DemoMapa from "./DemoMapa.jsx";

const NAV = [
  ["O problema", "#problema"],
  ["Como funciona", "#como-funciona"],
  ["Demonstração", "#demo"],
  ["O que já existe", "#estado"],
  ["Visão", "#visao"],
];

const ETAPAS = [
  ["01", "Na parada", "A pessoa espera sabendo qual linha vem, em quanto tempo e se é a dela. Sem precisar perguntar para quem está do lado."],
  ["02", "Na chegada", "Quando o ônibus se aproxima, o celular avisa por voz e vibração: linha, sentido e o momento de se preparar para embarcar."],
  ["03", "Durante a viagem", "A cada parada, o aplicativo fala onde o ônibus está, quantas faltam e avisa antes do destino, com tempo para descer com calma."],
];

const ESTADO = [
  ["Demonstração de rota com voz", "Funcionando neste site, com dados simulados de Sorocaba.", "Pronto"],
  ["API de linhas, paradas e favoritos", "Node.js, Express, MySQL e autenticação JWT, com testes automatizados e CI no GitHub.", "Pronto"],
  ["Aplicativo móvel", "Protótipo em Flutter com telas de login e navegação acessível.", "Protótipo"],
  ["Detecção do ônibus por radiofrequência", "A ideia central do projeto, ainda em estudo. Não está instalada em nenhum ônibus.", "Visão"],
];

export default function App() {
  const [menu, setMenu] = useState(false);
  return (
    <div className="site">
      <a className="skip" href="#demo">Ir direto para a demonstração</a>
      <header className="topo">
        <a className="marca" href="#inicio" aria-label="Inclusa Vision, início">
          <span className="marca-sinal" aria-hidden="true">IV</span>
          <span>Inclusa Vision</span>
        </a>
        <button className="menu-botao" onClick={() => setMenu(!menu)} aria-expanded={menu}>Menu</button>
        <nav className={menu ? "nav aberto" : "nav"} aria-label="Navegação principal">
          {NAV.map(([label, href]) => (
            <a key={href} href={href} onClick={() => setMenu(false)}>{label}</a>
          ))}
          <a className="nav-cta" href="https://github.com/pedr0coder/inclusa-vision-api" target="_blank" rel="noreferrer">Ver o código</a>
        </nav>
      </header>

      <main id="inicio">
        <section className="hero">
          <p className="linha-etiqueta"><span aria-hidden="true" /> Transporte público acessível</p>
          <h1>Quem não enxerga o ônibus também tem o direito de saber que ele chegou.</h1>
          <div className="hero-grade">
            <p className="hero-texto">
              O Inclusa Vision é um projeto de acessibilidade para pessoas com deficiência visual no transporte
              público. A proposta é simples de explicar: o celular percebe o ônibus chegando, fala qual linha é,
              acompanha a viagem parada a parada e avisa a hora de descer.
            </p>
            <div className="hero-acoes">
              <a className="botao primario" href="#demo">Testar a demonstração</a>
              <a className="botao" href="#estado">O que já funciona</a>
            </div>
          </div>
          <div className="rota" aria-hidden="true">
            <span className="rota-ponto ativo" /><span className="rota-trilho" />
            <span className="rota-ponto" /><span className="rota-trilho" />
            <span className="rota-ponto" /><span className="rota-trilho" />
            <span className="rota-ponto destino" />
          </div>
          <ol className="rota-legenda" aria-label="Resumo da jornada">
            <li>Parada</li><li>Ônibus chegando</li><li>Viagem guiada</li><li>Destino</li>
          </ol>
        </section>

        <section id="problema" className="secao problema">
          <div className="secao-cabeca">
            <p className="numero">01</p>
            <h2>O problema é concreto, e acontece todo dia.</h2>
          </div>
          <div className="problema-grade">
            <p>
              Para quem enxerga, pegar ônibus é ler o letreiro e levantar a mão. Para quem não enxerga, cada etapa
              depende de outra pessoa: saber se o ônibus que parou é o certo, onde ele está durante o trajeto e
              quando descer. Quando ninguém ajuda, a viagem simplesmente não acontece.
            </p>
            <ul className="lista-direta">
              <li>O letreiro do ônibus não fala.</li>
              <li>A parada não avisa qual linha está chegando.</li>
              <li>Dentro do ônibus, ninguém anuncia todas as paradas.</li>
              <li>Errar o ponto de descida custa tempo, dinheiro e segurança.</li>
            </ul>
          </div>
        </section>

        <section id="como-funciona" className="secao escura">
          <div className="secao-cabeca">
            <p className="numero">02</p>
            <h2>Como a jornada deveria ser.</h2>
          </div>
          <div className="etapas">
            {ETAPAS.map(([n, titulo, texto]) => (
              <article key={n} className="etapa">
                <p className="etapa-numero">{n}</p>
                <h3>{titulo}</h3>
                <p>{texto}</p>
              </article>
            ))}
          </div>
        </section>

        <DemoMapa />

        <section id="estado" className="secao">
          <div className="secao-cabeca">
            <p className="numero">03</p>
            <h2>O que já existe, sem exagero.</h2>
          </div>
          <p className="secao-intro">
            Este é um projeto em construção, feito por um estudante de Análise e Desenvolvimento de Sistemas.
            A tabela abaixo separa o que funciona hoje do que ainda é ideia.
          </p>
          <div className="tabela" role="table" aria-label="Estado atual do projeto">
            {ESTADO.map(([item, detalhe, status]) => (
              <div className="tabela-linha" role="row" key={item}>
                <p className="tabela-item" role="cell">{item}</p>
                <p role="cell">{detalhe}</p>
                <p role="cell"><span className={status === "Pronto" ? "selo pronto" : "selo"}>{status}</span></p>
              </div>
            ))}
          </div>
          <p className="nota">
            Código aberto: <a href="https://github.com/pedr0coder/inclusa-vision-api" target="_blank" rel="noreferrer">API no GitHub</a>
            {" "}e <a href="https://github.com/pedr0coder/Inclusa-Vision-APP" target="_blank" rel="noreferrer">aplicativo e site no GitHub</a>.
          </p>
        </section>

        <section id="visao" className="secao visao">
          <div className="secao-cabeca">
            <p className="numero">04</p>
            <h2>A visão: o ônibus se anuncia sozinho.</h2>
          </div>
          <div className="problema-grade">
            <p>
              A ideia que deu origem ao projeto usa radiofrequência: um transmissor no ônibus conversa com o
              celular de quem espera na parada. Assim, o aparelho sabe que o veículo está chegando, identifica a
              linha e o sentido, e avisa por voz antes mesmo de o ônibus parar.
            </p>
            <p>
              Depois do embarque, o mesmo sinal acompanha a viagem: por onde o ônibus está passando, quantas
              paradas faltam e quando o destino se aproxima. É uma etapa futura, que depende de hardware e de
              parceria com quem opera o transporte. Hoje, o que existe é a demonstração acima e a API.
            </p>
          </div>
        </section>

        <section className="secao contato">
          <h2>Quer conversar sobre o projeto?</h2>
          <p>
            Sou Pedro Cortez Missão, estudante de ADS na UNISO, em Sorocaba, e desenvolvedor full stack em
            formação. O Inclusa Vision é meu projeto principal de portfólio.
          </p>
          <div className="hero-acoes">
            <a className="botao primario" href="https://github.com/pedr0coder" target="_blank" rel="noreferrer">GitHub</a>
            <a className="botao" href="https://linkedin.com/in/pedro-cortez-ba2933270" target="_blank" rel="noreferrer">LinkedIn</a>
          </div>
        </section>
      </main>

      <footer className="rodape">
        <p>Inclusa Vision, projeto acadêmico de acessibilidade no transporte público.</p>
        <p>Demonstração com dados simulados. Não é um serviço oficial de transporte.</p>
      </footer>
    </div>
  );
}
