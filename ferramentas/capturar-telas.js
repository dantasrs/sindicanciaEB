// Grava as imagens das telas do assistente em doc/imagens/ e a impressão digital dos arquivos dele.
// Roda à mão, antes de cada release e sempre que o assistente mudar (não roda no CI). Precisa do Chromium e do Node.
// Caso FICTÍCIO: nada aqui vem de sindicância real. Uso: node ferramentas/capturar-telas.js <chromium>
const { spawn } = require("child_process"), fs = require("fs"), os = require("os"), path = require("path");
const I = require("./impressao-assistente.js");
const raiz = path.join(__dirname, ".."), saida = path.join(raiz, "doc", "imagens");
const LARGURA = 1100, ALTURA = 760, PORTA = 9333;

const casoFicticio = { versao: 1, tela: "seletor", respostas: {}, caso: { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" } };
const pausa = (ms) => new Promise((r) => setTimeout(r, ms));

async function main() {
  const perfil = fs.mkdtempSync(path.join(os.tmpdir(), "captura-"));
  const nav = spawn(process.argv[2] || "chromium-browser", ["--headless=new", "--no-sandbox", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
    `--remote-debugging-port=${PORTA}`, `--user-data-dir=${perfil}`, "--proxy-server=127.0.0.1:9", "about:blank"], { stdio: "ignore" });
  try {
    let alvo;
    for (let i = 0; i < 50 && !alvo; i++) {
      await pausa(200);
      try { alvo = (await (await fetch(`http://127.0.0.1:${PORTA}/json`)).json()).find((t) => t.type === "page"); } catch {}
    }
    if (!alvo) throw new Error("O Chromium não abriu o protocolo de depuração.");
    const ws = new WebSocket(alvo.webSocketDebuggerUrl);
    await new Promise((r, e) => { ws.onopen = r; ws.onerror = e; });
    let n = 0; const espera = new Map();
    ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && espera.has(d.id)) { const [ok, ko] = espera.get(d.id); espera.delete(d.id); d.error ? ko(new Error(d.error.message)) : ok(d.result); } };
    const cdp = (method, params = {}) => new Promise((ok, ko) => { espera.set(++n, [ok, ko]); ws.send(JSON.stringify({ id: n, method, params })); });
    const js = async (expressao) => { const r = await cdp("Runtime.evaluate", { expression: expressao, awaitPromise: true }); if (r.exceptionDetails) throw new Error(r.exceptionDetails.text + " " + (r.exceptionDetails.exception?.description || "")); return r.result.value; };
    const abrir = async () => { await cdp("Page.navigate", { url: "file://" + path.join(raiz, "ferramentas", "assistente.html") }); await pausa(800); };
    const foto = async (nome) => {
      await js('scrollTo(0, 0); document.getElementById("situacao").textContent = ""');   // sem a hora do salvamento: imagem igual a cada vez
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
    await foto("tela-seletor.png");                    // 3. seletor de peças
    await js(`restaurarCaso({ caso: {}, respostas: {}, tela: null }), 0`);
    await foto("tela-abertura.png");                   // 2. abertura do caso: a primeira pergunta
    ws.close();
  } finally { await new Promise((r) => { nav.once("exit", r); nav.kill(); setTimeout(r, 3000); }); fs.rmSync(perfil, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 }); }
  fs.writeFileSync(path.join(raiz, I.ARQUIVO), I.calcular(raiz) + "\n");
  console.log("Impressão digital gravada em " + I.ARQUIVO);
}
main().catch((e) => { console.error("Falha na captura: " + e.message); process.exit(1); });
