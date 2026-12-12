// Autoteste da conferência: node tests/conferencia.test.js
const fs = require("fs");
const assert = require("assert");
global.window = global;
require("../ferramentas/modelos-dados.js");
const modelos = window.MODELOS_DADOS;
const M = require("../ferramentas/assistente-motor.js");
const C = require("../ferramentas/conferencia.js");

const caso = { perfil: "sindicante", rito: "ordinario", sindicado: "nao", classificacao: "ostensiva", escrivao: "nao", denunciante: "nao",
  testemunhas: 0, juntadas: 2, despachos: 0, dano: "nao", extras: [] };
const campos = M.telas(caso, modelos).filter((t) => t.tipo === "campo").map((t) => t.campo);
const id = (nome, n) => campos.filter((c) => c.nome === nome)[n || 0].id;

// Nada respondido: os obrigatórios aparecem, agrupáveis por peça.
const vazios = C.conferir(caso, {}, modelos).filter((i) => i.tipo === "vazio");
assert.ok(vazios.some((i) => i.campoId === id("sindicanteNome") && i.peca && i.rotulo), "sindicanteNome deveria faltar");
assert.ok(vazios.some((i) => i.campoId === id("dataDocumento")), "a data da peça é obrigatória");
// Preenchido: sai da lista.
const r1 = { [id("sindicanteNome")]: "Fulano" };
assert.ok(!C.conferir(caso, r1, modelos).some((i) => i.campoId === id("sindicanteNome")));

// Datas: a segunda peça com data anterior à primeira é apontada na segunda.
const datas = campos.filter((c) => c.nome === "dataDocumento");
assert.ok(datas.length >= 3);
const r2 = { [datas[0].id]: "2026-05-10", [datas[1].id]: "2026-05-05", [datas[2].id]: "2026-05-11" };
const d = C.conferir(caso, r2, modelos).filter((i) => i.tipo === "data");
assert.deepStrictEqual(d.map((i) => i.campoId), [datas[1].id]);
assert.ok(d[0].texto.includes("05/05/2026") && d[0].texto.includes("10/05/2026"));

const todos = { perfil: "saj", origem: "comum", rito: "ordinario", sindicado: "sim", classificacao: "sigilosa", escrivao: "sim",
  denunciante: "sim", testemunhas: 2, juntadas: 2, despachos: 2, dano: "sim", extras: ["precatoria", "acareacao", "certidao", "prorrogacao", "diex", "oficio", "complementares", "substituicao", "novoSindicado", "prontuario", "mudancaRito"] };
// Números: mesmo rótulo e mesmo valor em campos diferentes.
const camposTodos = M.telas(todos, modelos).filter((t) => t.tipo === "campo").map((t) => t.campo);
const num = camposTodos.filter((c) => C.serieDoCampo(c));
const [a, b] = Object.values(num.reduce((m, c) => ((m[c.cfg.rotulo] = m[c.cfg.rotulo] || []).push(c), m), {})).find((l) => l.length > 1);
const r3 = { [a.id]: "12/2026", [b.id]: " 12/2026" };
assert.deepStrictEqual(C.conferir(todos, r3, modelos).filter((i) => i.tipo === "numero").map((i) => i.campoId).sort(), [a.id, b.id].sort());
assert.strictEqual(C.conferir(todos, { [a.id]: "12/2026", [b.id]: "13/2026" }, modelos).filter((i) => i.tipo === "numero").length, 0);
// Ponto de extensão: série definida por quem chama.
assert.strictEqual(C.conferir(todos, r3, modelos, { serieDoCampo: () => null }).filter((i) => i.tipo === "numero").length, 0);
// Série do #76: DIEx de campos com rótulos diferentes se repetem juntos; DIEx e Ofício com o mesmo número não.
const serieM = { serieDoCampo: (c) => M.SERIES[M.serieDoCampo(c.nome)] || null };
const numerados = camposTodos.filter((c) => serieM.serieDoCampo(c));
const diex = numerados.filter((c) => M.serieDoCampo(c.nome) === "diex" && c.cfg.rotulo !== numerados.find((x) => M.serieDoCampo(x.nome) === "diex").cfg.rotulo);
const d1 = numerados.find((c) => M.serieDoCampo(c.nome) === "diex"), d2 = diex[0], of = numerados.find((c) => M.serieDoCampo(c.nome) === "oficio");
assert.ok(d1 && d2 && of, "faltam campos de série nos modelos");
const rs = { [d1.id]: "7/2026", [d2.id]: "7/2026", [of.id]: "7/2026" };
assert.deepStrictEqual(C.conferir(todos, rs, modelos, serieM).filter((i) => i.tipo === "numero").map((i) => i.campoId).sort(), [d1.id, d2.id].sort());

// #79: a série da notificação depende da resposta; o mesmo número em DIEx e em Ofício deixa de ser repetição.
const serieR = { serieDoCampo: (c, r) => M.SERIES[M.serieDoCampo(c.nome, r, c.inst.chave)] || null };
const nPrev = M.telas(todos, modelos).filter((t) => t.tipo === "campo");
const idDe = (chave, nome) => nPrev.find((t) => t.inst.chave === chave && t.campo.nome === nome).id;
const [nP, nS, tP, tS] = [idDe("notificacaoPrevia", "notificacaoNumero"), idDe("notificacaoSolucao", "notificacaoSolucaoNumero"), idDe("notificacaoPrevia", "notificacaoTipo"), idDe("notificacaoSolucao", "notificacaoTipo")];
const repetidos = (r) => C.conferir(todos, r, modelos, serieR).filter((i) => i.tipo === "numero").map((i) => i.campoId).sort();
assert.deepStrictEqual(repetidos({ [nP]: "9/2026", [nS]: "9/2026" }), [nP, nS].sort());
assert.deepStrictEqual(repetidos({ [nP]: "9/2026", [nS]: "9/2026", [tS]: "oficio" }), []);
assert.deepStrictEqual(repetidos({ [nP]: "9/2026", [nS]: "9/2026", [tP]: "oficio", [tS]: "oficio" }), [nP, nS].sort());

// A lista de obrigatórios cobre tudo que os modelos exigem e o assistente pergunta.
const nomes = new Set();
for (const t of M.telas(todos, modelos)) if (t.tipo === "campo") nomes.add(t.campo.nome);
for (const f of fs.readdirSync("modelos")) {
  for (const m of fs.readFileSync("modelos/" + f, "utf8").matchAll(/\\CampoObrigatorio\{([A-Za-z]+)\}/g))
    assert.ok(!nomes.has(m[1]) || C.OBRIGATORIOS.has(m[1]), "conferencia.js não lista o campo obrigatório " + m[1] + " (" + f + ")");
}
console.log("conferencia: ok");
