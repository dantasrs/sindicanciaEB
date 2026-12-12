// Seletor de posto (v3.2.0): opções, texto impresso e abertura de caso antigo. Só dados fictícios.
const assert = require("assert");
global.window = global;
require("../ferramentas/modelos-dados.js");
const M = require("../ferramentas/assistente-motor.js");
const R = require("../ferramentas/roteiro.js");

// Opções, na ordem da spec; "Soldado" imprime Sd EP e "Recruta" imprime Sd EV.
const esperadas = ["Gen Ex", "Gen Div", "Gen Bda", "Cel", "TC", "Maj", "Cap", "1º Ten", "2º Ten", "Asp Of", "ST", "1º Sgt", "2º Sgt", "3º Sgt", "Cb EP", "Cb EV", "Sd EP", "Sd EV"];
assert.deepStrictEqual(R.OPCOES_POSTO.map((o) => o[0]), [...esperadas, "civil", "outro"]);
const rotulo = (v) => R.OPCOES_POSTO.find((o) => o[0] === v)[1];
assert.strictEqual(rotulo("Sd EP"), "Soldado");
assert.strictEqual(rotulo("Sd EV"), "Recruta");
assert.strictEqual(rotulo("civil"), "Civil (sem posto)");
assert.strictEqual(rotulo("outro"), "Outro (digitar)");

// Texto gravado = texto impresso.
assert.strictEqual(M.postoDaTela("Sd EP", ""), "Sd EP");
assert.strictEqual(M.postoDaTela("Sd EV", "ignorado"), "Sd EV");
assert.strictEqual(M.postoDaTela("civil", ""), "");
assert.strictEqual(M.postoDaTela("outro", "  Perito Civil "), "Perito Civil");

// Abertura: o que já foi gravado volta para a opção certa; o que não coincide vira "Outro" com o texto preservado.
assert.deepStrictEqual(M.postoParaTela("Cb EV"), { opcao: "Cb EV", texto: "" });
assert.deepStrictEqual(M.postoParaTela(""), { opcao: "civil", texto: "" });
assert.deepStrictEqual(M.postoParaTela("Capitão"), { opcao: "outro", texto: "Capitão" });
assert.deepStrictEqual(M.postoParaTela("2º Sgt."), { opcao: "outro", texto: "2º Sgt." });
assert.deepStrictEqual(M.postoParaTela(undefined), { opcao: undefined, texto: "" });
for (const o of esperadas) assert.deepStrictEqual(M.postoParaTela(M.postoDaTela(o, "")), { opcao: o, texto: "" });

// Sindicado e titular do termo exigem posto (\CampoObrigatorio): sem "Civil"; os demais mantêm.
const SEM_CIVIL = new Set(["sindicadoPosto", "tcpPostoGraduacao"]);
assert.ok(!R.OPCOES_POSTO_MILITAR.some((o) => o[0] === "civil") && R.OPCOES_POSTO_MILITAR.some((o) => o[0] === "outro"));

// Todo campo de posto ou graduação de todos os papéis usa a lista.
const nomes = new Set(Object.keys(R.PERGUNTAS).filter((n) => /Posto/.test(n)));
for (const txt of Object.values(window.MODELOS_DADOS)) for (const m of txt.matchAll(/\\([A-Za-z]*Posto[A-Za-z]*)\{/g)) nomes.add(m[1]);
assert.ok(nomes.size >= 8, "esperava ao menos 8 campos de posto: " + [...nomes]);
for (const n of nomes) {
  const c = R.PERGUNTAS[n] || {};
  assert.ok(c.tipo === "escolha" && c.posto && c.opcoes === (SEM_CIVIL.has(n) ? R.OPCOES_POSTO_MILITAR : R.OPCOES_POSTO), n + " deveria usar a lista de postos certa");
}
for (const n of ["autoridadePosto", "sindicantePosto", "sindicadoPosto", "escrivaoPosto", "testemunhaPosto", "testemunhaInquiricaoPosto", "tcpPostoGraduacao", "responsavelPosto"])
  assert.ok(nomes.has(n), n);

// A resposta "Outro" digitada não é descartada pelo reaproveitamento entre peças.
const campo = { id: "x|sindicantePosto|0", nome: "sindicantePosto", args: [""], cfg: R.PERGUNTAS.sindicantePosto, inst: { etapa: { id: "capa" }, chave: "x" } };
assert.strictEqual(M.reaproveitar(campo, {}, { rito: "ordinario", sindicado: "sim" }), null);

// Civil (resposta vazia) imprime nada no dado; Sd EP vai como está.
const f = (v) => M.formatar({ cfg: R.PERGUNTAS.testemunhaPosto, args: [""] }, v);
assert.strictEqual(f("Sd EP"), "Sd EP");
console.log("posto.test.js ok");
