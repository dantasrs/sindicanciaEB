// Vigia das imagens do manual: a impressão digital do assistente bate com a das imagens e toda imagem citada existe.
const assert = require("assert"), fs = require("fs"), os = require("os"), path = require("path");
const I = require("../ferramentas/impressao-assistente.js");
const raiz = path.join(__dirname, "..");

// A lista cobre os arquivos que o assistente carrega.
const lista = I.arquivosDoAssistente(raiz).map((f) => path.basename(f));
for (const f of ["assistente.html", "roteiro.js", "assistente-motor.js", "conferencia.js", "assistente-armazenamento.js", "gravacao.js", "anexos.js", "zip.js"]) assert.ok(lista.includes(f), f + " fora da impressão digital");

// Os dois checks, num repositório de mentira: falham com mensagem clara e passam quando tudo está em dia.
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "doc-"));
const grava = (rel, txt) => { fs.mkdirSync(path.dirname(path.join(tmp, rel)), { recursive: true }); fs.writeFileSync(path.join(tmp, rel), txt); };
grava("ferramentas/assistente.html", '<script src="a.js"></script>');
grava("ferramentas/a.js", "x");
grava("doc/sindicanciaEB-manual.tex", "% \\includegraphics{comentada}\n\\includegraphics[width=\\linewidth]{imagens/tela.png}");
const msgs = () => I.problemas(tmp).join("\n");
assert.match(msgs(), /cita a imagem "imagens\/tela.png"/);
assert.match(msgs(), /assistente mudou/);
grava("doc/imagens/tela.png", "png");
grava(I.ARQUIVO, I.calcular(tmp));
assert.strictEqual(msgs(), "");
grava("ferramentas/a.js", "y");   // mexeu no assistente, sem regerar
assert.match(msgs(), /assistente mudou/);
grava("ferramentas/a.js", "x"); grava("ferramentas/a.js", "x");
assert.strictEqual(msgs(), "");
fs.writeFileSync(path.join(tmp, "ferramentas/a.js"), "x\r\n"); fs.writeFileSync(path.join(tmp, I.ARQUIVO), (I.calcular(tmp)));
fs.writeFileSync(path.join(tmp, "ferramentas/a.js"), "x\n");
assert.strictEqual(msgs(), "", "CRLF não pode contar como mudança");

// O repositório de verdade.
const reais = I.problemas(raiz);
assert.deepStrictEqual(reais, [], "\n" + reais.join("\n"));
console.log("documentacao.test.js ok");
