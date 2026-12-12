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
grava("ferramentas/a.js", "x");   // volta ao que foi impresso
assert.strictEqual(msgs(), "");
// O hash normaliza CRLF para LF, por isso é o mesmo no Windows, no macOS e no Linux (basta rodar este teste no job ubuntu).
fs.writeFileSync(path.join(tmp, "ferramentas/a.js"), "x\r\n"); fs.writeFileSync(path.join(tmp, I.ARQUIVO), I.calcular(tmp));
fs.writeFileSync(path.join(tmp, "ferramentas/a.js"), "x\n");
assert.strictEqual(msgs(), "", "CRLF não pode contar como mudança");

// README: imagem local citada precisa existir; endereço da internet não conta.
grava("README.md", "![ok](https://img.shields.io/x.svg)\n![tela](doc/imagens/tela.png)\n![falta](doc/imagens/falta.png)");
assert.match(msgs(), /README cita a imagem "doc\/imagens\/falta.png"/);
assert.doesNotMatch(msgs(), /tela\.png|shields/);
grava("README.md", "![tela](doc/imagens/tela.png)");
assert.strictEqual(msgs(), "");

fs.rmSync(tmp, { recursive: true, force: true });

// O repositório de verdade.
const imgs = I.imagensDoReadme(raiz);
assert.ok(imgs.length >= 1, "o README precisa trazer ao menos uma imagem das telas");
const reais = I.problemas(raiz);
assert.deepStrictEqual(reais, [], "\n" + reais.join("\n"));
// Critério da parte do usuário: sem jargão. Os nomes dos atalhos (compilar.*) são nomes de arquivo e ficam de fora.
const proibido = /latex|\.tex\b|json|markdown|compilar|terminal|\bbash\b|lualatex/i;
const leigo = (txt) => txt.replace(/compilar\.(bat|command|sh)/g, "ATALHO");
const readme = fs.readFileSync(path.join(raiz, "README.md"), "utf8");
const usuario = readme.slice(readme.indexOf("## Para quem vai usar"), readme.indexOf("## Parte técnica"));
assert.ok(usuario.length > 200 && readme.indexOf("## Parte técnica") > 0, "README sem as duas camadas");
assert.ok(readme.indexOf("![") < readme.indexOf("## Parte técnica"), "a imagem das telas deve vir na parte do usuário");
const topo = readme.slice(0, readme.indexOf("## Parte técnica"));
for (const [nome, txt] of [["README (parte do usuário)", topo], ["pacote/LEIA-ME.txt", fs.readFileSync(path.join(raiz, "pacote/LEIA-ME.txt"), "utf8")]]) {
  const m = leigo(txt).match(proibido);
  assert.ok(!m, nome + " cita termo técnico: " + (m && m[0]));
}
assert.match(fs.readFileSync(path.join(raiz, "pacote/LEIA-ME.txt"), "utf8"), /Parte II/);
// Parte I do manual (do início de "Para quem usa" até "Para quem entende"): mesmo critério de jargão.
// "compilar" só vale em nomes de arquivo; "terminal" só na frase "Executar no terminal", opção dos gerenciadores de arquivos.
const manual = fs.readFileSync(path.join(raiz, "doc/sindicanciaEB-manual.tex"), "utf8");
const ini = manual.indexOf("\\part{Para quem usa}"), fim = manual.indexOf("\\part{Para quem entende");
assert.ok(ini >= 0 && fim > ini, "manual sem as duas partes");
const parteI = manual.slice(ini, fim).replace(/compilar\.(bat|command|sh)/g, "ATALHO").replace(/Executar no terminal/g, "OPCAO");
const jargaoManual = parteI.match(/latex|\.tex\b|json|markdown|compilar|terminal/i);
assert.ok(!jargaoManual, "Parte I do manual cita termo técnico: " + (jargaoManual && jargaoManual[0]));
console.log("documentacao.test.js ok");
