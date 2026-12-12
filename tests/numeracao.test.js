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

// Notificação como DIEx ou Ofício (ticket #79): a série do número segue a resposta; a sugestão da resposta vem do canal.
const todos = { ...caso, escrivao: "sim", denunciante: "sim", despachos: 1, dano: "sim", extras: [...caso.extras, "complementares", "novoSindicado"] };
const nt = M.telas(todos, modelos).filter((t) => t.tipo === "campo");
const NUMS = { notificacaoPrevia: ["notificacaoTipo", "notificacaoNumero"], novoSindicado: ["notificacaoTipo", "notificacaoNovoSindicadoNumero"],
  complementares: ["notificacaoTipo", "notificacaoDiligenciasNumero"], vista: ["notificacaoTipo", "vistaAlegacoesNumero"],
  notificacaoSolucao: ["notificacaoTipo", "notificacaoSolucaoNumero"], notificacaoDebito: ["notificacaoDebitoTipo", "notificacaoDebitoNumero"] };
const campoDe = (chave, nome) => nt.find((t) => t.inst.chave === chave && t.campo.nome === nome);
for (const [chave, [tipo, numero]] of Object.entries(NUMS)) {
  const tp = campoDe(chave, tipo), nu = campoDe(chave, numero);
  assert.ok(tp && nu, chave + ": faltam a pergunta ou o número");
  assert.ok(nt.indexOf(tp) < nt.indexOf(nu), chave + ": a pergunta vem antes do número");
  assert.strictEqual(tp.campo.cfg.tipo, "escolha");
  assert.ok(/Para quem/.test(tp.campo.cfg.rotulo) && !/canal/i.test(JSON.stringify(tp.campo.cfg)), chave + ": rótulo em português simples");
  assert.deepStrictEqual(tp.campo.cfg.opcoes.map((o) => o[0]), ["diex", "oficio"]);
  // Sem resposta, vale o padrão antigo (DIEx; Notificação do Débito, série Documento).
  assert.strictEqual(M.serieDoCampo(numero, {}, chave), chave === "notificacaoDebito" ? "documento" : "diex", chave);
  assert.strictEqual(M.serieDoCampo(numero, { [tp.id]: "oficio" }, chave), "oficio", chave);
  assert.strictEqual(M.serieDoCampo(numero, { [tp.id]: "diex" }, chave), "diex", chave);
  // Sugestão da resposta, pelo canal de entrega.
  const canal = (k) => ({ [chave + "|notificacaoCanal|0"]: k, "notificacaoPrevia|notificacaoCanal|0": k });
  for (const [k, esperado] of [["direta", "diex"], ["comandante", "diex"], ["ar", "oficio"], ["email", "oficio"], ["edital-dou", "oficio"]])
    assert.strictEqual(M.numeracao(todos, canal(k), modelos).sugestao[tp.id], esperado, chave + " " + k);
  assert.strictEqual(M.valorInicial(tp.campo, {}, M.numeracao(todos, {}, modelos).sugestao), "diex");
  // Resposta do usuário nunca é trocada pela sugestão.
  assert.strictEqual(M.numeracao(todos, { ...canal("ar"), [tp.id]: "diex" }, modelos).sugestao[tp.id], undefined);
}
// A série do número sugerido segue a resposta: Ofício herda o último ofício, DIEx o último DIEx.
const pv = campoDe("notificacaoPrevia", "notificacaoNumero"), pvT = campoDe("notificacaoPrevia", "notificacaoTipo");
const sl = campoDe("notificacaoSolucao", "notificacaoSolucaoNumero"), slT = campoDe("notificacaoSolucao", "notificacaoTipo");
assert.ok(nt.indexOf(pv) < nt.indexOf(sl));
const of1 = campoDe("oficio", "oficioNumero");
assert.ok(nt.indexOf(pv) < nt.indexOf(of1) && nt.indexOf(of1) < nt.indexOf(sl));
let rr = { [pv.id]: "20/2026", [pvT.id]: "oficio", [of1.id]: "30/2026", [slT.id]: "oficio" };
assert.strictEqual(M.numeracao(todos, rr, modelos).sugestao[sl.id], "31/2026");
rr = { ...rr, [slT.id]: "diex" };
assert.notStrictEqual(M.numeracao(todos, rr, modelos).sugestao[sl.id], "31/2026");
// Tipo ainda só sugerido pelo canal (AR -> Ofício): o número já conta na série Ofício, no registro e na série do campo.
{
  const r0 = { "notificacaoPrevia|notificacaoCanal|0": "ar", [pv.id]: "20/2026" };
  const n0 = M.numeracao(todos, r0, modelos);
  assert.notStrictEqual(n0.registro.diex, "20/2026");
  assert.deepStrictEqual(n0.registro, M.numeracao(todos, { ...r0, [pvT.id]: "oficio" }, modelos).registro, "igual a responder Ofício");
  assert.strictEqual(M.serieDoCampo("notificacaoNumero", r0, "notificacaoPrevia"), "oficio");
  assert.strictEqual(M.serieDoCampo("notificacaoNumero", { ...r0, [pvT.id]: "diex" }, "notificacaoPrevia"), "diex", "resposta vence a sugestão");
}
// O mesmo número em DIEx e em Ofício não é repetição; o campo da pergunta não é número.
assert.strictEqual(M.serieDoCampo("notificacaoTipo", {}, "notificacaoPrevia"), null);
// Rascunho antigo, sem a resposta nova, gera o que gerava: DIEx (e título antigo na Notificação do Débito), mesmo com canal por Ofício.
const gerado = (r) => Object.fromEntries(M.gerar(todos, r, modelos).map((a) => [a.nome, a.texto]));
const antigo = gerado({ "notificacaoPrevia|notificacaoCanal|0": "comandante" });
assert.ok(/\\notificacaoTipo\{diex\}/.test(antigo["dados/dados-anexo-i-notificacao-previa1.tex"]));
assert.ok(/\\notificacaoDebitoTipo\{\}/.test(antigo["dados/dados-dano-erario.tex"]));
const novo = gerado({ [pvT.id]: "oficio", [campoDe("notificacaoDebito", "notificacaoDebitoTipo").id]: "oficio" });
assert.ok(/\\notificacaoTipo\{oficio\}/.test(novo["dados/dados-anexo-i-notificacao-previa1.tex"]));
assert.ok(/\\notificacaoDebitoTipo\{oficio\}/.test(novo["dados/dados-dano-erario.tex"]));
console.log("numeracao.test.js: ok");
