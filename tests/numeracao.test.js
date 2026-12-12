// Numeração por série (ticket #76): node tests/numeracao.test.js
const assert = require("assert");
global.window = global;
require("../ferramentas/modelos-dados.js");
const M = require("../ferramentas/assistente-motor.js");
const modelos = window.MODELOS_DADOS;

// Formato do anterior: zeros à esquerda e sufixo; sem reinício na virada do ano.
for (const [de, para] of [["001", "002"], ["012/2026", "013/2026"], ["099", "100"], ["9", "10"], ["Nº 007-A/2026", "Nº 008-A/2026"], ["", ""], ["sem número", ""]])
  assert.strictEqual(M.proximoNumero(de), para, de);

const caso = { perfil: "saj", origem: "comum", rito: "ordinario", sindicado: "sim", classificacao: "ostensiva",
  escrivao: "nao", denunciante: "nao", testemunhas: 2, juntadas: 1, despachos: 0, dano: "nao",
  extras: ["precatoria", "certidao", "prorrogacao", "diex", "oficio"] };
const campos = M.telas(caso, modelos).filter((t) => t.tipo === "campo");
const da = (nome, k) => campos.filter((t) => t.campo.nome === nome)[k || 0];

// Mapa campo -> série: substituição, comparecimento, remessa e prorrogação saem como DIEx; certidão fica fora.
for (const n of ["diexNumero", "prorrogacaoNumero", "substituicaoSindicanteNumero", "diexRemessaNumero", "comparecimentoTestemunhaNumero"]) assert.strictEqual(M.serieDoCampo(n), "diex", n);
assert.strictEqual(M.serieDoCampo("oficioNumero"), "oficio");
assert.strictEqual(M.serieDoCampo("cartaPrecatoriaNumero"), "precatoria");
assert.strictEqual(M.serieDoCampo("portariaNumero"), "portaria");
assert.strictEqual(M.serieDoCampo("certidaoNumeroDocumento"), null);
assert.deepStrictEqual(Object.keys(M.SERIES), ["diex", "oficio", "precatoria", "portaria", "documento"]);

// Duas testemunhas: o segundo DIEx de comparecimento sugere o seguinte ao anterior (o modelo traz 002 no primeiro).
const t1 = da("comparecimentoTestemunhaNumero", 0), t2 = da("comparecimentoTestemunhaNumero", 1);
let n = M.numeracao(caso, {}, modelos);
assert.strictEqual(n.sugestao[t2.id], M.proximoNumero(M.valorInicial(t1.campo, {}, n.sugestao)));
assert.strictEqual(M.valorInicial(da("cartaPrecatoriaNumero").campo, {}, n.sugestao), "001", "série própria: não herda do DIEx");

// O usuário digita outro número: a série segue o digitado.
let r = { [t1.id]: "012/2026" };
n = M.numeracao(caso, r, modelos);
assert.strictEqual(n.sugestao[t2.id], "013/2026");
assert.strictEqual(M.valorInicial(t2.campo, r, n.sugestao), "013/2026");
assert.strictEqual(n.sugestao[da("prorrogacaoNumero").id].slice(0, 3), "014");
// Resposta existente nunca é trocada pela sugestão.
r[t2.id] = "050/2026";
n = M.numeracao(caso, r, modelos);
assert.strictEqual(M.valorInicial(t2.campo, r, n.sugestao), "050/2026");
assert.ok(n.registro.diex && n.sugestao[da("prorrogacaoNumero").id].startsWith("051"));
// Em branco (a classe usa o próximo número do controle) não entra no registro; texto sem dígitos não gera sugestão.
r = { [t1.id]: "012/2026", [t2.id]: "" };
assert.strictEqual(M.numeracao(caso, r, modelos).sugestao[da("prorrogacaoNumero").id].startsWith("013"), true);
r = { [t1.id]: "s/n", [t2.id]: "s/n" };
assert.strictEqual(M.numeracao(caso, r, modelos).sugestao[da("prorrogacaoNumero").id], undefined);
console.log("numeracao.test.js: ok");
