// Marcos do caso (ticket #90): node tests/marcos.test.js
const assert = require("assert");
global.window = global;
require("../ferramentas/modelos-dados.js");
const M = require("../ferramentas/assistente-motor.js");
const modelos = window.MODELOS_DADOS;

const caso = { perfil: "saj", origem: "comum", rito: "ordinario", sindicado: "sim", classificacao: "ostensiva",
  escrivao: "nao", denunciante: "nao", testemunhas: 1, juntadas: 0, despachos: 0, dano: "nao", extras: ["prorrogacao"] };
const cs = {}; for (const t of M.telas(caso, modelos)) if (t.tipo === "campo") cs[t.campo.id] = t.campo;
const nomes = (n) => Object.values(cs).filter((c) => c.nome === n);

// Os cinco marcos têm de onde sair: as respostas guardadas.
assert.deepStrictEqual(M.MARCOS.map((m) => m.id), ["portaria", "publicacaoBI", "cienciaSindicado", "inquiricao", "encerramentoInstrucao"]);
assert.deepStrictEqual(M.marcos(caso, {}), {});
const r = {
  "portariaA|dataDocumento|0": "2026-05-01",
  "gerais|dataPublicacaoPortariaISO|0": "2026-05-04",
  "gerais|dataRecebimentoPortariaISO|0": "2026-05-02",   // sábado: o prazo conta da segunda, 04/05
  "notificacaoPrevia|marcoCienciaSindicado|0": "2026-05-06",
  "notificacaoPrevia|dataInquiricao|0": "2026-05-12",
  "encerramentoInstrucao|dataDocumento|0": "2026-05-20",
};
assert.deepStrictEqual(M.marcos(caso, r), { portaria: "2026-05-01", publicacaoBI: "2026-05-04", cienciaSindicado: "2026-05-06",
  inquiricao: "2026-05-12", encerramentoInstrucao: "2026-05-20" });

// Ciência do sindicado é perguntada na notificação prévia.
assert.ok(cs["notificacaoPrevia|marcoCienciaSindicado|0"], "campo do marco de ciência");

// Marcos reaproveitados e prazos calculados: sugestão (nunca gravada) em campos de outras peças.
const antes = JSON.stringify(r);
const sug = (id) => M.reaproveitar(cs[id], r, caso);
assert.strictEqual(sug("comparecimentoSindicado|comparecimentoSindicadoData|0").valor, "2026-05-12", "comparecimento na data da inquirição");
assert.strictEqual(sug("prorrogacao|prorrogacaoTerminoPrazoAtual|0").valor, "2026-06-03", "04/05 + 30 dias");
r["gerais|portariaPrazoDias|0"] = "20";
assert.strictEqual(sug("prorrogacao|prorrogacaoTerminoPrazoAtual|0").valor, "2026-05-24", "usa o prazo da ficha");
delete r["gerais|portariaPrazoDias|0"];
assert.strictEqual(JSON.stringify(r), antes, "reaproveitar não grava nada");
assert.strictEqual(M.reaproveitar(cs["prorrogacao|prorrogacaoTerminoPrazoAtual|0"], {}, caso), null, "sem marco, sem sugestão");

// Já respondido não é sugerido; a data da própria peça nunca é.
assert.strictEqual(M.reaproveitar(cs["prorrogacao|prorrogacaoTerminoPrazoAtual|0"], { ...r, "prorrogacao|prorrogacaoTerminoPrazoAtual|0": "2026-06-10" }, caso), null);
for (const c of nomes("dataDocumento")) assert.strictEqual(M.reaproveitar(c, r, caso), null, "data da peça é sempre perguntada");
console.log("marcos #90: ok");
