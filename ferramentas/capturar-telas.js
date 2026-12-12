// Grava as imagens das telas do assistente em doc/imagens/ e a impressão digital dos arquivos dele.
// Roda à mão, antes de cada release e sempre que o assistente mudar (não roda no CI). Precisa do Chromium e do Node.
// Caso FICTÍCIO: nada aqui vem de sindicância real. Uso: node ferramentas/capturar-telas.js <chromium>
const { spawn } = require("child_process"), fs = require("fs"), os = require("os"), path = require("path");
const I = require("./impressao-assistente.js");
const raiz = path.join(__dirname, ".."), saida = path.join(raiz, "doc", "imagens");
const LARGURA = 1100, ALTURA = 760;

const casoFicticio = { versao: 1, tela: "seletor", respostas: {}, caso: { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" } };
// Dados do caso fictício, para as telas de perguntas, dados do caso e conferência.
const gerais = { aberturaData: "10/03/2026", cidade: "Cidade Exemplo", om: "1º Batalhão Fictício", nup: "00000.000000/2026-00", portaria: "Portaria nº 1 - Fictícia, de 02/03/2026",
  objeto: "Apurar a ausência de controle de um material de exemplo no almoxarifado.", autoridadeNome: "Fulano de Tal", autoridadePosto: "Coronel", autoridadeFuncao: "Comandante",
  sindicanteNome: "Beltrano Exemplo", sindicantePosto: "Major", sindicadoNome: "Cicrano Modelo", sindicadoPosto: "Sargento" };
const textoDespacho = "**Oficie-se** ao almoxarifado de exemplo para que informe:\n\n- o saldo do material em 31/12/2025;\n- os responsáveis pela guarda no período.\n\nApós a resposta, **junte-se** ao processo.";
const pausa = (ms) => new Promise((r) => setTimeout(r, ms));

async function main() {
  const perfil = fs.mkdtempSync(path.join(os.tmpdir(), "captura-"));
  const nav = spawn(process.argv[2] || "chromium-browser", ["--headless=new", "--no-sandbox", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
    "--remote-debugging-port=0", `--user-data-dir=${perfil}`, "--proxy-server=127.0.0.1:9", "about:blank"], { stdio: "ignore" });
  try {
    let alvo, porta;
    for (let i = 0; i < 50 && !alvo; i++) {
      await pausa(200);
      try {   // porta 0: o Chromium escolhe uma livre e a grava na primeira linha de DevToolsActivePort
        porta = fs.readFileSync(path.join(perfil, "DevToolsActivePort"), "utf8").split("\n")[0];
        alvo = (await (await fetch(`http://127.0.0.1:${porta}/json`)).json()).find((t) => t.type === "page");
      } catch {}
    }
    if (!alvo) throw new Error("O Chromium não abriu o protocolo de depuração.");
    const ws = new WebSocket(alvo.webSocketDebuggerUrl);
    await new Promise((r, e) => { ws.onopen = r; ws.onerror = e; });
    let n = 0; const espera = new Map();
    ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && espera.has(d.id)) { const [ok, ko] = espera.get(d.id); espera.delete(d.id); d.error ? ko(new Error(d.error.message)) : ok(d.result); } };
    const cdp = (method, params = {}) => new Promise((ok, ko) => { espera.set(++n, [ok, ko]); ws.send(JSON.stringify({ id: n, method, params })); });
    const js = async (expressao) => { const r = await cdp("Runtime.evaluate", { expression: expressao, awaitPromise: true }); if (r.exceptionDetails) throw new Error(r.exceptionDetails.text + " " + (r.exceptionDetails.exception?.description || "")); return r.result.value; };
    const abrir = async () => { await cdp("Page.navigate", { url: "file://" + path.join(raiz, "ferramentas", "assistente.html") }); await pausa(800); };
    const foto = async (nome, rolar = "") => {
      await js('scrollTo(0, 0); document.getElementById("situacao").textContent = ""' + (rolar ? "; " + rolar : ""));   // sem a hora do salvamento: imagem igual a cada vez
      await pausa(300);
      const { data } = await cdp("Page.captureScreenshot", { format: "png" });
      fs.writeFileSync(path.join(saida, nome), Buffer.from(data, "base64"));
      console.log("Gravada: doc/imagens/" + nome);
    };

    await cdp("Page.enable");
    await cdp("Emulation.setDeviceMetricsOverride", { width: LARGURA, height: ALTURA, deviceScaleFactor: 1, mobile: false });
    await cdp("Emulation.setEmulatedMedia", { features: [{ name: "prefers-color-scheme", value: "light" }] });
    fs.mkdirSync(saida, { recursive: true });

    await abrir();                                     // guarda o caso fictício no navegador e recarrega
    await js(`localStorage.setItem("sindicanciaEB.assistente.rascunho", ${JSON.stringify(JSON.stringify(casoFicticio))})`);
    await abrir();
    await foto("tela-inicio.png");                     // 1. primeira tela, com o caso salvo para continuar
    await js(`document.querySelector("#tela button.botao").click(), 0`);   // "Continuar o último caso"
    await foto("tela-seletor.png");                    // 2. seletor de peças
    await js(`restaurarCaso({ caso: {}, respostas: {}, tela: null }), 0`);
    await foto("tela-abertura.png");                   // 3. abertura do caso: a primeira pergunta
    // Pastas e respostas do caso fictício, montadas direto na página (sem janela e sem escolher pasta).
    const aberto = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva", escrivao: "nao", denunciante: "nao" };
    const geraisDoCaso = JSON.stringify(Object.fromEntries(Object.entries(gerais).map(([k, v]) => ["gerais|" + k + "|0", v])));
    const geraisComIdentidade = JSON.stringify(Object.fromEntries(Object.entries({ ...gerais, sindicadoIdentidade: "000000000-0", sindicadoCPF: "000.000.000-00" }).map(([k, v]) => ["gerais|" + k + "|0", v])));
    const irPara = (id) => js(`pos = telas.findIndex((t) => t.id === ${JSON.stringify(id)}); desenhar(), pos`);
    await js(`restaurarCaso({ caso: ${JSON.stringify({ ...aberto, escolhida: "despacho", despachos: 1 })}, respostas: Object.assign(${geraisDoCaso}, { "despacho1|despachoTexto|0": ${JSON.stringify(textoDespacho)}, "despacho1|dataDocumento|0": "12/03/2026" }), tela: null }), 0`);
    await irPara("despacho1|despachoTexto|0");
    await foto("tela-pergunta-editor.png");            // 4. pergunta com o editor de texto (negrito e lista)
    await js(`restaurarCaso({ caso: ${JSON.stringify({ ...aberto, escolhida: "gerais" })}, respostas: ${geraisDoCaso}, tela: null }), 0`);
    await irPara("gerais|sindicadoNome|0");
    await foto("tela-dados-do-caso.png");              // 5. dados do caso
    // 5b. posto em lista (a lista nativa não aparece em captura sem janela: mostra-se como caixa de seleção aberta) e nome de guerra.
    const comGuerra = JSON.stringify(Object.fromEntries(Object.entries({ ...gerais, sindicanteNome: "Beltrano Cicrano Exemplo", sindicantePosto: "Cap", sindicanteNomeGuerra: "Cicrano" }).map(([k, v]) => ["gerais|" + k + "|0", v])));
    await js(`restaurarCaso({ caso: ${JSON.stringify({ ...aberto, escolhida: "gerais" })}, respostas: ${comGuerra}, tela: null }), 0`);
    await irPara("gerais|sindicantePosto|0");
    await js(`(() => { const l = document.getElementById("campo"); l.size = 21; l.scrollTop = 0; })(), 0`);
    await foto("tela-seletor-posto.png");              // posto escolhido numa lista
    await irPara("gerais|sindicanteNomeGuerra|0");
    await foto("tela-nome-de-guerra.png");             // campo opcional "Nome de guerra"
    await js(`restaurarCaso({ caso: ${JSON.stringify({ ...aberto, escolhida: "despacho", despachos: 1 })}, respostas: ${geraisDoCaso}, tela: null }), 0`);
    await irPara("fim");
    await foto("tela-conferencia.png");                // 6. conferência, com pontos a corrigir
    await js(`restaurarCaso({ caso: ${JSON.stringify({ ...aberto, escolhida: "despacho", despachos: 1 })}, respostas: Object.assign(${geraisComIdentidade}, { "despacho1|despachoTexto|0": ${JSON.stringify(textoDespacho)}, "despacho1|dataDocumento|0": "12/03/2026" }), tela: null }), 0`);
    await irPara("fim");
    await foto("tela-final.png");                      // 7. tela final, sem pendências
    // Pasta falsa, só com assinadas/02_termo_abertura.pdf: o assistente a lê como a pasta de um caso.
    await js(`(async () => { const nomes = ["02_termo_abertura.pdf"], falta = () => Object.assign(new Error("x"), { name: "NotFoundError" });
      const assinadasDir = { entries: async function* () { for (const n of nomes) yield [n, { kind: "file" }]; } };
      const fake = { getDirectoryHandle: async (n) => { if (n === "assinadas") return assinadasDir; throw falta(); } };
      restaurarCaso({ caso: ${JSON.stringify({ ...aberto, escolhida: "abertura" })}, respostas: ${geraisDoCaso}, tela: null }, fake); await lerAssinadas(); reconstruir(null); desenhar(); })()`);
    await irPara("etapa|abertura");
    await foto("tela-peca-assinada.png");              // 8. aviso de peça assinada
    // 9. Lista de peças com juntadas e despachos já criados: a linha da juntada, com a quantidade e o botão "Adicionar outra".
    await js(`restaurarCaso({ caso: ${JSON.stringify({ ...aberto, juntadas: 2, despachos: 1, forcadas: [] })}, respostas: ${geraisDoCaso}, tela: null }), 0`);
    await irPara("seletor");
    await foto("tela-adicionar-outra.png", `[...document.querySelectorAll("ul.pecas li")].find((l) => l.textContent.includes("Juntada")).scrollIntoView({ block: "center" })`);
    // 10. Conferência com 3 juntadas e 3 despachos, só a primeira de cada preenchida: botões para cancelar as que sobraram no fim.
    const prontas = JSON.stringify({ "capa|dataDocumento|0": "12/03/2026", "abertura|dataDocumento|0": "12/03/2026", "juntada1|dataDocumento|0": "12/03/2026", "despacho1|dataDocumento|0": "12/03/2026" });
    await js(`restaurarCaso({ caso: ${JSON.stringify({ ...aberto, juntadas: 3, despachos: 3, forcadas: [] })}, respostas: Object.assign(${geraisComIdentidade}, ${prontas}), tela: null }), 0`);
    await irPara("fim");
    await foto("tela-cancelar-pecas.png", `document.querySelector(".conferencia").scrollIntoView(); scrollBy(0, -80)`);
    ws.close();
  } finally { await new Promise((r) => { nav.once("exit", r); nav.kill(); setTimeout(r, 3000); }); fs.rmSync(perfil, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 }); }
  fs.writeFileSync(path.join(raiz, I.ARQUIVO), I.calcular(raiz) + "\n");
  console.log("Impressão digital gravada em " + I.ARQUIVO);
}
main().catch((e) => { console.error("Falha na captura: " + e.message); process.exit(1); });
