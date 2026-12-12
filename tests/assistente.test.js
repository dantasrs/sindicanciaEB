// Autoteste do assistente: node tests/assistente.test.js [--compilar]
// Responde todas as telas de um caso completo com valores fictícios e confere os arquivos gerados.
// Com --compilar, monta um projeto em build/assistente-e2e e compila o main.tex gerado (exige LuaLaTeX).
const fs = require("fs");
const path = require("path");
const assert = require("assert");
const { execFileSync } = require("child_process");

global.window = global;
const { conteudo } = require("../ferramentas/gerar-modelos.js");
assert.strictEqual(fs.readFileSync("ferramentas/modelos-dados.js", "utf8"), conteudo(),
  "ferramentas/modelos-dados.js está desatualizado: rode node ferramentas/gerar-modelos.js");
require("../ferramentas/modelos-dados.js");
const modelos = window.MODELOS_DADOS;
const M = require("../ferramentas/assistente-motor.js");
const { ler } = require("../ferramentas/formulario-dados.js");

const caso = { perfil: "saj", origem: "comum", rito: "ordinario", sindicado: "sim", classificacao: "ostensiva",
  escrivao: "sim", denunciante: "sim", testemunhas: 2, juntadas: 2, despachos: 2, dano: "sim", tipoDano: "material",
  extras: ["precatoria", "acareacao", "certidao", "prorrogacao", "diex", "oficio", "complementares"] };

const ESCOLHA = { notificacaoCanal: "direta", expedientePrioridade: "urgente", juntadaForma: "termo", modalidadeInquiricao: "presencial",
  solucaoTipo: "acolher", sindicadoMenor: "nao", tipoDano: "material", debitoTipoResponsabilidade: "individual",
  relatorioComplementarResultado: "ratifico", parcelamentoDecisao: "deferido" };
const NUMERO = { portariaPrazoDias: "30", notificacaoAntecedenciaDiasUteis: "3", parcelamentoParcelas: "10", notificacaoSolucaoPrazoRecursoDias: "5",
  prorrogacaoAntecedenciaHoras: "72", diexRemessaFolhas: "40", inquiricaoPausaMinutos: "0" };
const TEXTO = { sindicantePosto: "Cap", sindicadoPosto: "3º Sgt", autoridadePosto: "Ten Cel", escrivaoPosto: "2º Sgt",
  prorrogacaoPrazo: "20 (vinte) dias corridos", sindicanteAntiguidade: "", sindicanteAperfeicoamento: "", omComplemento: "",
  parcelamentoEmpresa: "", parcelamentoMotivoIndeferimento: "", sindicadoOM: "", sindicanteOM: "", diexNumero: "", oficioNumero: "",
  cidade: "Cidade Fictícia/UF", cartaPrecatoriaQuesitosDefesa: "", debitoValorOriginal: "1.000,00", debitoValorAtualizado: "1.050,00",
  parcelamentoValorParcela: "105,00", testemunhaParentesco: "não possui parentesco com as partes" };

const respostas = { "caso": caso };
let dia = 0;
const iso = (n) => { const d = new Date(Date.UTC(2026, 4, 2 + n)); return d.toISOString().slice(0, 10); };
for (const t of M.telas(caso, modelos)) {
  if (t.tipo !== "campo") continue;
  const c = t.campo, nome = c.nome, tipo = c.cfg.tipo || "texto";
  let v;
  if (nome === "dataDocumento" || nome === "aberturaData") v = iso(dia++);
  else if (tipo === "cabecalho") v = { acima: ["Comando Militar de Teste", "  ", "2ª Região & Cia_50%"], abaixo: ["Batalhão \\ {Histórico}"] };
  else if (c.args.length > 1) v = { 0: "Fulano de Teste", 1: "testemunha", 2: "manteve a declaração" };
  else if (nome in ESCOLHA) v = ESCOLHA[nome];
  else if (nome in NUMERO) v = NUMERO[nome];
  else if (nome in TEXTO) v = TEXTO[nome];
  else if (tipo === "data") v = iso(40);
  else if (tipo === "iso") v = nome === "dataPublicacaoPortariaISO" ? "2026-05-01" : "2026-05-02";
  else if (tipo === "hora") v = nome === "horaFimInquiricao" ? "09:30" : "09:00";
  else if (tipo === "escolha") v = c.cfg.opcoes[0][0];
  else if (tipo === "numero") v = "1";
  else if (tipo === "lista") v = "primeiro item de " + nome + "\nsegundo item, com 50% & R$ 10";
  else if (tipo === "perguntas") v = "como soube dos fatos => pelo relato de um colega\nestava presente => não";
  else v = "Texto de teste de " + nome;
  respostas[c.id] = v;
}

const arquivos = M.gerar(caso, respostas, modelos);
const main = arquivos.find((a) => a.nome === "main.tex").texto;
for (const inst of M.instancias(caso)) if (inst.etapa.modelo) assert.ok(main.includes("\\GerarDocumento{" + inst.etapa.modelo + "}"), inst.etapa.modelo);
assert.ok(main.indexOf("{termo-inquiricao-denunciante}") < main.indexOf("{termo-inquiricao-testemunha}"), "denunciante antes das testemunhas");
assert.ok(main.indexOf("{relatorio}") < main.indexOf("{solucao-dano-erario}"), "relatório antes da solução");
const gerais = arquivos.find((a) => a.nome === "dados/dados-sindicancia.tex").texto;
assert.ok(gerais.includes("\\sindicadoPosto{3º Sgt}") && gerais.includes("\\dia{02}") && gerais.includes("\\naturezaSindicancia{processual}"));
const iAc = gerais.indexOf("\\linhaCabecalhoAcima{Comando Militar de Teste}");
assert.ok(iAc > 0 && gerais.indexOf("\\linhaCabecalhoAcima{2ª Região \\& Cia\\_50\\%}") > iAc, "linhas acima, na ordem");
assert.ok(gerais.includes("\\linhaCabecalhoAbaixo{Batalhão \\textbackslash{} \\{Histórico\\}}"), "linha abaixo escapada");
assert.ok(gerais.includes("\\omSuperior{}") && gerais.includes("\\omNomeHistorico{}"), "campos antigos saem vazios com a resposta nova");
assert.deepStrictEqual(M.previaCabecalho("OM X", { acima: ["A", " "], abaixo: ["B"] }), ["MINISTÉRIO DA DEFESA", "EXÉRCITO BRASILEIRO", "A", "OM X", "B"]);
// Rascunho antigo, sem a resposta nova: os campos antigos continuam valendo e preenchem as listas.
const antigas = { "gerais|omSuperior|0": "Comando X", "gerais|omComplemento|0": "Seção Y", "gerais|omNomeHistorico|0": "Hist" };
assert.deepStrictEqual(M.linhasCabecalho(antigas), { acima: ["Comando X"], abaixo: ["Seção Y", "\u201cHist\u201d"] });
const velho = M.gerar(caso, antigas, modelos).find((a) => a.nome === "dados/dados-sindicancia.tex").texto;
assert.ok(velho.includes("\\omSuperior{Comando X}") && velho.includes("\\omComplemento{Seção Y}") && !/^\\linhaCabecalho/m.test(velho));
const juntada = arquivos.find((a) => a.nome === "dados/dados-anexo-e-l-juntada2.tex").texto;
assert.ok(juntada.includes("\\juntadaNumero{2}") && juntada.includes("\\item segundo item, com 50\\% \\& R\\$ 10"));
for (const a of arquivos) assert.ok(ler(a.texto), a.nome);
assert.strictEqual(M.formatar({ cfg: { tipo: "data" }, args: [""] }, "2026-06-05"), "05 de junho de 2026");
assert.strictEqual(M.formatar({ cfg: { tipo: "hora" }, args: [""] }, "08:30"), "08h30");
assert.ok(M.ehMarcador("POSTO/GRADUAÇÃO") && M.ehMarcador("00 de mês de 2026") && !M.ehMarcador("nada requereu"));
// Editor rico: Markdown mínimo -> LaTeX, com escape total e sem DOM.
const md = (t, modo) => M.markdownParaLatex(t, modo || "bloco");
assert.strictEqual(md("um **negrito**, um *itálico* e __sublinhado__"),
  "um \\textbf{negrito}, um \\textit{itálico} e \\uline{sublinhado}");
assert.strictEqual(md("***ambos***"), "\\textbf{\\textit{ambos}}");
assert.strictEqual(md("a\n\n\nb"), "%\na\n\nb\n");
assert.strictEqual(md("- um\n- dois\n\n1. x\n2. y"),
  "%\n\\begin{itemize}\n\\item{} um\n\\item{} dois\n\\end{itemize}\n\n\\begin{enumerate}\n\\item{} x\n\\item{} y\n\\end{enumerate}\n");
assert.strictEqual(md("\\ { } ~ ^ % & # $ _ \" < > |"),
  "\\textbackslash{} \\{ \\} \\textasciitilde{} \\textasciicircum{} \\% \\& \\# \\$ \\_ \\textquotedbl{} \\textless{} \\textgreater{} \\textbar{}");
assert.strictEqual(md("a \\* b \\_\\_ c \\\\ d"), "a * b \\_\\_ c \\textbackslash{} d");
assert.strictEqual(md("**sem fechar e 2 * 3"), "**sem fechar e 2 * 3");
assert.strictEqual(md("\\- não lista\n1\\. nem esta"), "%\n- não lista\n1. nem esta\n");
assert.strictEqual(md("[a]\n- [b]"), "%\n[a]\n\n\\begin{itemize}\n\\item{} [b]\n\\end{itemize}\n");
assert.strictEqual(md("- não é lista\n\nok", "linha"), "- não é lista ok");
// ida e volta da árvore (o que o editor guarda é o que sai no documento)
for (const t of ["**a** b *c* __d__", "- x\n- y\n\n1. z", "2 \\* 3 \\_ \\\\", "\\- x", "1\\. x"]) {
  assert.strictEqual(M.arvoreParaMarkdown(M.markdownParaArvore(t, "bloco")), t, t);
}
{
  const b = [{ t: "p", runs: [{ s: "- x", b: true }] }];
  assert.strictEqual(M.arvoreParaMarkdown(b), "**- x**");
  assert.strictEqual(M.arvoreParaMarkdown([{ t: "p", runs: [{ s: "- x" }] }, { t: "p", runs: [] }]), "\\- x");
}
// campo com editor: despachoTexto formata; campo sem editor continua como antes
{
  const c = { cfg: { tipo: "longo", editor: "bloco" }, args: [""] };
  assert.strictEqual(M.formatar(c, "Oficie-se; **urgente** 50%"), "Oficie-se; \\textbf{urgente} 50\\%");
  assert.strictEqual(M.formatar({ cfg: { tipo: "longo" }, args: [""] }, "50% **x**"), "50\\% **x**");
  assert.strictEqual(M.formatar({ cfg: { tipo: "longo" }, args: [""] }, "a\n\nb"), "%\na\n\nb\n");
}
const despachoCfg = require("../ferramentas/roteiro.js").PERGUNTAS.despachoTexto;
assert.strictEqual(despachoCfg.editor, "bloco");
// Todos os campos longos têm editor (#77): bloco (parágrafos e listas) ou linha (meio de frase, com o trecho em volta).
{
  const P = require("../ferramentas/roteiro.js").PERGUNTAS;
  const longos = Object.entries(P).filter(([, c]) => c.tipo === "longo");
  assert.strictEqual(longos.length, 60);
  for (const [k, c] of longos) {
    assert.ok(c.editor === "bloco" || c.editor === "linha", "campo longo sem editor: " + k);
    if (c.editor === "linha") assert.ok(Array.isArray(c.contexto) && c.contexto.length === 2 && c.contexto.every((t) => typeof t === "string") && (c.contexto[0] || c.contexto[1]), "campo linha sem trecho em volta: " + k);
  }
  for (const k of ["despachoTexto", "diexTexto", "oficioTexto", "relatorioIntroducao", "relatorioParteConclusiva", "manifestacaoDano"]) assert.strictEqual(P[k].editor, "bloco", k);
  for (const k of ["objeto", "portariaSinteseFatos", "prorrogacaoJustificativa", "inquiricaoTestemunhaRelato", "matrizNexo"]) assert.strictEqual(P[k].editor, "linha", k);
  // Rascunho antigo (texto sem formatação) gera os mesmos arquivos de antes.
  const antes = Object.fromEntries(longos.map(([k, c]) => [k, c.editor]));
  for (const [k] of longos) delete P[k].editor;
  const semEditor = M.gerar(caso, respostas, modelos);
  for (const [k, e] of Object.entries(antes)) P[k].editor = e;
  const comEditor = M.gerar(caso, respostas, modelos);
  assert.deepStrictEqual(comEditor, semEditor, "rascunho antigo mudou de saída com o editor");
  assert.strictEqual(M.formatar({ cfg: P.inquiricaoTestemunhaRelato, args: [""] }, "disse que **viu**"), "disse que \\textbf{viu.} ");
}
const manual = fs.readFileSync("doc/sindicanciaEB-manual.tex", "utf8").replace(/\s+/g, " ");
for (const e of require("../ferramentas/roteiro.js").ETAPAS) assert.ok(manual.includes(e.titulo), "o manual não cita a peça do assistente: " + e.titulo);
const telaFim = fs.readFileSync("ferramentas/assistente.html", "utf8").match(/function telaFim\(\)[\s\S]*?\n\}/)[0];
assert.ok(telaFim.includes("geradas/") && !telaFim.includes("pecas/"), "a tela final deve citar a pasta geradas/ do caso, não pecas/");
assert.ok(!/latexmk/.test(telaFim) && ["compilar.bat", "compilar.command", "compilar.sh", "main.pdf"].every((t) => telaFim.includes(t)), "a tela final deve citar os atalhos por sistema e o main.pdf, sem latexmk");
assert.ok(fs.readFileSync("pacote/ABRIR-ASSISTENTE.html", "utf8").includes("ferramentas/assistente.html"), "o atalho do pacote não aponta para o assistente");
assert.ok(fs.readFileSync("ferramentas/empacotar.sh", "utf8").includes("ABRIR-ASSISTENTE.html"), "o empacotar.sh não leva o atalho");
// Reaproveitamento entre peças (#74)
{
  const cs = {}; for (const t of M.telas(caso, modelos)) if (t.tipo === "campo") cs[t.campo.id] = t.campo;
  const r = { "diex|expedienteFinalidade|0": "Apurar fato", "diex|expedientePrioridade|0": "urgente",
    "testemunha1|horaInicioInquiricao|0": "08:00", "denunciante|horaInicioInquiricao|0": "09:00",
    "notificacaoPrevia|localInquiricao|0": "Sala 1", "testemunha1|testemunhaNome|0": "Fulano",
    "juntada1|juntadaForma|0": "termo", "diex|dataDocumento|0": "2026-05-02", "despacho1|despachoTexto|0": "texto longo" };
  const antes = JSON.stringify(r);
  const s = (id) => M.reaproveitar(cs[id], r, caso);
  assert.deepStrictEqual(s("oficio|expedienteFinalidade|0"), { valor: "Apurar fato", origem: cs["diex|expedienteFinalidade|0"].inst.titulo });
  assert.strictEqual(s("oficio|expedientePrioridade|0").valor, "urgente");
  assert.strictEqual(s("testemunha2|localInquiricao|0").valor, "Sala 1", "peça repetida recebe de peça única");
  assert.strictEqual(s("testemunha2|horaInicioInquiricao|0").valor, "09:00", "testemunha 2 não herda da 1");
  assert.strictEqual(s("juntada2|juntadaForma|0"), null, "juntada 2 não herda da 1");
  assert.strictEqual(s("testemunha2|testemunhaNome|0"), null);
  assert.strictEqual(s("oficio|dataDocumento|0"), null, "data nunca");
  assert.strictEqual(s("despacho2|despachoTexto|0"), null, "texto longo nunca");
  assert.strictEqual(s("comparecimentoTestemunha1|comparecimentoTestemunhaNumero|0"), null, "número nunca");
  r["oficio|expedienteFinalidade|0"] = "Outra";
  assert.strictEqual(s("oficio|expedienteFinalidade|0"), null, "já respondido não é sugerido");
  delete r["oficio|expedienteFinalidade|0"]; s("oficio|expedienteFinalidade|0");
  assert.strictEqual(JSON.stringify(r), antes, "reaproveitar não grava nada");
}

// "Mais recente" = peça mais adiante no rito, não a ordem em que as chaves foram escritas (code-review do #81)
{
  const cs = {}; for (const t of M.telas(caso, modelos)) if (t.tipo === "campo") cs[t.campo.id] = t.campo;
  const r = {};
  r["inquiricaoSindicado|localInquiricao|0"] = "Sala 1";
  r["denunciante|localInquiricao|0"] = "Sala 2";
  r["inquiricaoSindicado|localInquiricao|0"] = "Sala 3";   // corrige: a chave não muda de posição
  assert.strictEqual(M.reaproveitar(cs["notificacaoPrevia|localInquiricao|0"], r, caso).valor, "Sala 3");
}
// Texto que termina em negrito, itálico ou sublinhado ganha um só ponto, dentro da marca (code-review do #81)
{
  const c = { cfg: { tipo: "longo", editor: "linha", fraseSeguida: true }, args: [""] };
  const f = (t) => M.formatar(c, t);
  assert.strictEqual(f("os **fatos**"), "os \\textbf{fatos.} ");
  assert.strictEqual(f("os *fatos*"), "os \\textit{fatos.} ");
  assert.strictEqual(f("os __fatos__"), "os \\uline{fatos.} ");
  assert.strictEqual(f("os **fatos.**"), "os \\textbf{fatos.} ");
  assert.strictEqual(f("os *fatos!*"), "os \\textit{fatos!} ");
  assert.strictEqual(f("os __fatos;__"), "os \\uline{fatos;} ");
  assert.strictEqual(f("os fatos"), "os fatos. ");
  assert.strictEqual(f("os fatos."), "os fatos. ");
}

// Nenhum texto de tela pode vazar LaTeX, nome de arquivo .tex ou pasta dados/ (ajuda, exemplo, rótulo, explicação).
{
  const todos = { ...caso, extras: ["precatoria", "acareacao", "certidao", "prorrogacao", "substituicao", "novoSindicado", "diex", "oficio", "prontuario", "complementares", "mudancaRito"], origem: "anonima" };
  const vaza = /\\[A-Za-z]|\.tex\b|\bdados\/|latex|markdown|latexmk/i;
  for (const t of M.telas(todos, modelos)) {
    const textos = t.tipo === "campo"
      ? [t.campo.cfg.ajuda || t.campo.ajudaArquivo, M.exemplo(t.campo), t.campo.cfg.rotulo, ...(t.campo.cfg.argumentos || []), ...(t.campo.cfg.contexto || []), M.valorInicial(t.campo, {})]
      : t.tipo === "etapa" ? [t.inst.etapa.explicacao, t.inst.titulo] : t.tipo === "decisao" ? [t.decisao.pergunta, t.decisao.ajuda] : [];
    for (const x of textos) assert.ok(!x || !vaza.test(x), "texto de tela com jargão em " + t.id + ": " + String(x).slice(0, 80));
  }
}

// Os trechos "contexto" dos campos de linha são texto fixo do roteiro. Acusa divergência óbvia com o modelo:
// pelo menos um pedaço (entre vírgulas e reticências) de cada contexto precisa existir, ao pé da letra, nos modelos ou na classe.
// Contextos só descritivos (não reproduzem o texto do documento) ficam de fora.
{
  const norm = (s) => s.replace(/%.*$/gm, "").replace(/\\[a-zA-Z]+\*?/g, " ").replace(/[{}\\~]/g, " ").replace(/\s+/g, " ").toLowerCase().trim();
  const corpus = norm([...fs.readdirSync("modelos").filter((f) => f.endsWith(".tex")).map((f) => fs.readFileSync("modelos/" + f, "utf8")),
    ...["sindicancia.cls", "sindicancia-procedimento.tex", "sindicancia-dano-erario.tex"].map((f) => fs.readFileSync(f, "utf8"))].join("\n"));
  const descritivo = /^(objeto|debitoSintese|matriz)/;
  const visto = new Set();
  for (const origem of ["comum", "anonima"]) for (const t of M.telas({ ...caso, origem, extras: ["precatoria", "acareacao", "certidao", "prorrogacao", "substituicao", "novoSindicado", "diex", "oficio", "prontuario", "complementares", "mudancaRito"] }, modelos)) {
    const c = t.campo;
    if (!c || c.cfg.editor !== "linha" || visto.has(c.nome) || descritivo.test(c.nome)) continue;
    visto.add(c.nome);
    const pedacos = c.cfg.contexto.flatMap((x) => x.split(/\.\.\.|\([^)]*\)|[,;:]/).map(norm)).filter((x) => x.length >= 10);
    if (pedacos.length) assert.ok(pedacos.some((x) => corpus.includes(x)), "contexto do campo " + c.nome + " não aparece em nenhum modelo: " + JSON.stringify(c.cfg.contexto));
  }
  assert.ok(visto.size >= 20, "poucos campos de linha conferidos: " + visto.size);
}

// Todo .js que o assistente carrega precisa ir no pacote do usuário (ferramentas/empacotar.sh).
{
  const empacotar = fs.readFileSync("ferramentas/empacotar.sh", "utf8");
  for (const [, src] of fs.readFileSync("ferramentas/assistente.html", "utf8").matchAll(/<script src="([^"]+)"/g))
    assert.ok(empacotar.includes("ferramentas/" + src), "empacotar.sh não copia " + src);
}
// Para abrir o caso de teste no assistente, no navegador: EXPORTAR_RASCUNHO=arquivo.json node tests/assistente.test.js
if (process.env.EXPORTAR_RASCUNHO) {
  const { caso: _, ...resto } = respostas;
  fs.writeFileSync(process.env.EXPORTAR_RASCUNHO, require("../ferramentas/assistente-armazenamento.js").serializar({ caso, respostas: resto }, 1));
}
console.log("assistente: ok (" + Object.keys(respostas).length + " respostas, " + arquivos.length + " arquivos)");

if (process.argv.includes("--compilar")) {
  const destino = path.join("build", "assistente-e2e");
  fs.rmSync(destino, { recursive: true, force: true });
  fs.mkdirSync(path.join(destino, "dados"), { recursive: true });
  for (const a of arquivos) fs.writeFileSync(path.join(destino, a.nome), a.texto);
  for (const f of ["sindicancia.cls", "sindicancia-procedimento.tex", "sindicancia-dano-erario.tex", "sindicancia-postos.lua"]) fs.copyFileSync(f, path.join(destino, f));
  for (const d of ["modelos", "figs", "documentos"]) fs.cpSync(d, path.join(destino, d), { recursive: true });
  fs.copyFileSync("documentos/docjuntada1.pdf", path.join(destino, "documentos", "docjuntada2.pdf"));
  execFileSync("latexmk", ["-lualatex", "-interaction=nonstopmode", "-halt-on-error", "main.tex"], { cwd: destino, stdio: ["ignore", "ignore", "inherit"] });
  console.log("assistente: main.tex gerado compilou em " + destino);
}

// Peça escolhida sozinha, num caso processual e sigiloso com tudo em branco: responde só o que ela pergunta e tem de compilar.
if (process.argv.includes("--compilar")) {
  for (const id of ["capa", "abertura", "notificacaoPrevia"]) {
    const c = { rito: "ordinario", sindicado: "sim", classificacao: "sigilosa" }; M.escolher(c, id);
    const resp = {};
    for (const t of M.telasDaPeca(c, modelos, {})) if (t.tipo === "campo") {
      const n = t.campo.nome, tp = t.campo.cfg.tipo;
      resp[t.id] = ["data", "data-documento", "iso"].includes(tp) ? "2026-05-04" : tp === "hora" ? "09:00" : tp === "numero" ? "3" : tp === "escolha" ? t.campo.cfg.opcoes[0][0] : n === "nup" ? "64000.000123/2026-01" : "Dado Fictício " + n;
    }
    const destino = path.join("build", "assistente-peca-" + id);
    fs.rmSync(destino, { recursive: true, force: true });
    fs.mkdirSync(path.join(destino, "dados"), { recursive: true });
    for (const a of M.gerar(c, { ...resp, "gerais|cidade|0": "Cidade Fictícia/UF" }, modelos)) fs.writeFileSync(path.join(destino, a.nome), a.texto);
    for (const f of ["sindicancia.cls", "sindicancia-procedimento.tex", "sindicancia-dano-erario.tex", "sindicancia-postos.lua"]) fs.copyFileSync(f, path.join(destino, f));
    for (const d of ["modelos", "figs", "documentos"]) fs.cpSync(d, path.join(destino, d), { recursive: true });
    execFileSync("latexmk", ["-lualatex", "-interaction=nonstopmode", "-halt-on-error", "main.tex"], { cwd: destino, stdio: ["ignore", "ignore", "inherit"] });
    console.log("assistente: só a peça " + id + " compilou");
  }
}
