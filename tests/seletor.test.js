// Seletor de peças: dado o estado do caso, quais peças são oferecidas e em que grupo.
const assert = require("assert");
global.window = global;
require("../ferramentas/modelos-dados.js");
const M = require("../ferramentas/assistente-motor.js");
const R = require("../ferramentas/roteiro.js");

const grupos = (caso) => Object.fromEntries(M.seletor(caso).map((g) => [g.titulo, g.pecas.map((p) => p.id)]));

// Abertura: só rito, natureza e sigilo antes do seletor.
const antes = M.telas({}, window.MODELOS_DADOS);
const iSel = antes.findIndex((t) => t.tipo === "seletor");
assert.deepStrictEqual(antes.slice(0, iSel).map((t) => t.decisao.id), ["rito", "sindicado", "classificacao"]);

// Fases do rito, na ordem; "Outras peças" por último.
const proc = grupos({ rito: "ordinario", sindicado: "sim" });
assert.deepStrictEqual(Object.keys(proc), ["Instauração", "Instrução", "Notificações", "Relatório e solução", "Outras peças"]);
assert.deepStrictEqual(proc["Outras peças"], ["mudancaRito"]);
assert.ok(proc["Notificações"].includes("notificacaoPrevia"));
assert.ok(proc["Instrução"].includes("testemunha"));

// Cada peça do roteiro aparece uma vez só.
const todas = M.seletor({ rito: "ordinario", sindicado: "sim" }).flatMap((g) => g.pecas.map((p) => p.id));
assert.deepStrictEqual([...todas].sort(), R.ETAPAS.map((e) => e.id).sort());

// Investigatória e sumário: as peças incompatíveis vão para "Outras peças" e seguem escolhíveis.
const inv = grupos({ rito: "ordinario", sindicado: "nao" });
assert.ok(!inv["Notificações"].includes("notificacaoPrevia"));
assert.ok(inv["Outras peças"].includes("notificacaoPrevia") && inv["Outras peças"].includes("mudancaRito"));
assert.ok(grupos({ rito: "sumario", sindicado: "sim" })["Relatório e solução"].includes("mudancaRito"));
assert.ok(!("Outras peças" in grupos({ rito: "sumario", sindicado: "sim" })));

// Feita ou não feita.
const sel = M.seletor({ rito: "ordinario", sindicado: "sim", feitas: ["capa"] }).flatMap((g) => g.pecas);
assert.strictEqual(sel.find((p) => p.id === "capa").feita, true);
assert.strictEqual(sel.find((p) => p.id === "abertura").feita, false);

// Escolher uma peça fora do caso a traz para as telas, com os campos dela.
const caso = { rito: "ordinario", sindicado: "nao", classificacao: "ostensiva" };
const tem = (c) => M.telas(c, window.MODELOS_DADOS).some((t) => t.tipo === "etapa" && t.inst.etapa.id === "notificacaoPrevia");
assert.ok(!tem(caso));
M.forcar(caso, "notificacaoPrevia"); M.forcar(caso, "notificacaoPrevia");
assert.ok(tem(caso));
assert.deepStrictEqual(caso.forcadas, ["notificacaoPrevia"]);
console.log("seletor: ok");
