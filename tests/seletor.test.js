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

// #88: perguntar só o que a peça escolhida pede.
{
  const md = window.MODELOS_DADOS;
  const ids = (c, r) => M.telasDaPeca(c, md, r);
  const base = () => ({ rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" });
  // Sem peça escolhida, o percurso completo segue como antes.
  assert.strictEqual(M.telas(base(), md).filter((t) => t.tipo === "decisao").length > 3, true);
  // Escolher a notificação prévia: só os campos dela e os dados gerais que ela cita; nada de outras peças.
  const c = base(); M.escolher(c, "notificacaoPrevia");
  const t = ids(c, {});
  const etapas = t.filter((x) => x.tipo === "etapa").map((x) => x.inst.etapa.id);
  assert.deepStrictEqual(etapas, ["notificacaoPrevia"]);
  assert.ok(t.filter((x) => x.tipo === "campo").every((x) => ["gerais", "notificacaoPrevia"].includes(x.inst.etapa.id)));
  assert.ok(t.some((x) => x.id === "gerais|sindicadoNome|0"), "dado do caso que falta é perguntado");
  // Com o dado geral já respondido, não é perguntado de novo.
  assert.ok(!ids(c, { "gerais|sindicadoNome|0": "Fulano Fictício" }).some((x) => x.id === "gerais|sindicadoNome|0"));
  // Peça anterior não feita: aviso, sem bloquear; feita: sem aviso.
  assert.deepStrictEqual(t.find((x) => x.tipo === "aviso").anteriores.includes("Capa dos autos"), true);
  const feito = base(); feito.feitas = R.ETAPAS.map((e) => e.id); M.escolher(feito, "notificacaoPrevia");
  assert.ok(!ids(feito, {}).some((x) => x.tipo === "aviso"));
  // Decisão do caso que muda as perguntas da peça é perguntada; as que não mudam, não.
  const d = ids(c, {}).filter((x) => x.tipo === "decisao").map((x) => x.decisao.id);
  assert.ok(!d.includes("dano") && !d.includes("denunciante"));
  const e = base(); M.escolher(e, "designacaoEscrivao");
  assert.ok(!ids(e, {}).some((x) => x.tipo === "decisao" && x.decisao.id === "dano"));
  // Voltar ao percurso completo.
  M.escolher(c); assert.strictEqual(c.escolhida, undefined);
}
console.log("seletor #88: ok");

// #89: ficha "Dados do caso" preenchida uma vez.
{
  const md = window.MODELOS_DADOS;
  const base = () => ({ rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" });
  const ficha = ["autoridadeNome", "sindicanteNome", "sindicadoNome", "om", "nup", "portaria", "objeto"];
  const resp = { "gerais|sindicadoNome|0": "Fulano Fictício", "gerais|om|0": "1º Batalhão Fictício" };
  // A ficha abre a qualquer momento, com tudo o que o caso guarda, mesmo já respondido (para corrigir).
  const f = base(); M.escolher(f, "gerais");
  const ids = M.telasDaPeca(f, md, resp).filter((t) => t.tipo === "campo").map((t) => t.campo.nome);
  for (const n of ficha) assert.ok(ids.includes(n), "ficha sem " + n);
  const campo = M.telasDaPeca(f, md, resp).find((t) => t.id === "gerais|om|0").campo;
  assert.strictEqual(M.valorInicial(campo, resp), "1º Batalhão Fictício");
  // Uma peça pergunta só o dado do caso em branco; o respondido não volta.
  const p = base(); M.escolher(p, "notificacaoPrevia");
  const gerais = (r) => M.telasDaPeca(p, md, r).filter((t) => t.id.startsWith("gerais|")).map((t) => t.id);
  assert.ok(gerais({}).includes("gerais|sindicadoNome|0"));
  assert.ok(!gerais(resp).includes("gerais|sindicadoNome|0"));
  // O dado do caso nunca vira "sugestão" de outra peça: a ficha manda.
  const nome = M.campos(M.instancias(f).find((i) => i.etapa.id === "gerais"), f, md).find((c) => c.nome === "sindicadoNome");
  assert.strictEqual(M.reaproveitar(nome, { "notificacaoPrevia|sindicadoNome|0": "Outro Fictício" }, f), null);
  // Dados da pessoa ouvida nunca são reaproveitados, nem entre testemunhas nem a partir da ficha.
  const t = base(); t.testemunhas = 2; M.escolher(t, "testemunha");
  const tc = M.telasDaPeca(t, md, {}).filter((x) => x.tipo === "campo" && /^testemunha/.test(x.campo.nome));
  assert.ok(tc.length);
  const r1 = {}; for (const x of tc) r1[x.id.replace("testemunha2", "testemunha1")] = "Dado Fictício";
  for (const x of tc) assert.strictEqual(M.reaproveitar(x.campo, r1, t), null);
}
console.log("seletor #89: ok");

// #91: peça feita só ao gerar; conserva respostas; aviso de valor antigo.
{
  const md = window.MODELOS_DADOS;
  const c = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva", testemunhas: 0, juntadas: 0, despachos: 0, dano: "nao" };
  const r = { "gerais|sindicadoNome|0": "Fulano Fictício", "gerais|om|0": "1º Batalhão Fictício" };
  const feita = (id) => M.seletor(c).flatMap((g) => g.pecas).find((p) => p.id === id).feita;
  M.escolher(c, "notificacaoPrevia");
  assert.strictEqual(feita("notificacaoPrevia"), false, "responder não marca");
  assert.ok(M.telasDaPeca(c, md, r).some((t) => t.tipo === "aviso"), "peça anterior ainda não feita");
  M.marcarFeitas(c, r, md);
  assert.strictEqual(feita("notificacaoPrevia"), true, "gerar marca");
  assert.strictEqual(feita("abertura"), false, "peça escolhida e gerada não marca as outras");
  assert.deepStrictEqual(c.feitas, ["notificacaoPrevia"]);
  const todas = JSON.parse(JSON.stringify(c)); delete todas.escolhida; M.marcarFeitas(todas, r, md);
  assert.ok(todas.feitas.length > 1, "percurso completo marca todas");
  assert.ok(!M.telasDaPeca({ ...todas, escolhida: "notificacaoPrevia" }, md, r).some((t) => t.tipo === "aviso"), "anteriores feitas: sem aviso");
  assert.deepStrictEqual(M.desatualizadas(c, r, md), []);
  // Reabrir: continua feita, conserva as respostas e as telas pedem o que já foi respondido.
  M.escolher(c, "notificacaoPrevia");
  assert.strictEqual(feita("notificacaoPrevia"), true);
  // Corrigir um dado do caso avisa as feitas que usaram o valor antigo; regerar zera o aviso.
  const r2 = { ...r, "gerais|om|0": "2º Batalhão Fictício" };
  const av = M.desatualizadas(c, r2, md);
  assert.ok(av.length && av.every((x) => x.dados.length));
  assert.ok(av.some((x) => x.id === "notificacaoPrevia"));
  M.marcarFeitas(c, r2, md);   // regera só a peça escolhida
  assert.ok(!M.desatualizadas(c, r2, md).some((x) => x.id === "notificacaoPrevia"));
  assert.strictEqual(JSON.parse(JSON.stringify(c)).feitas.includes("notificacaoPrevia"), true);
}
console.log("seletor #91: ok");

// Peças assinadas: reconhecidas pelo nome NN_tipo[_numero].pdf; o que não casa é ignorado.
assert.deepStrictEqual(M.pecasAssinadas(["01_capa.pdf", "07_termo_encerramento_instrucao.pdf", "08_termo_encerramento.pdf", "09_juntada_12-2026.pdf", "10_oficio_3-2026.pdf", "x.txt", "02_inexistente.pdf", "03_capa.docx"]).sort(),
  ["capa", "juntada", "oficio", "encerramento", "encerramentoInstrucao"].sort());

// #92: nova peça deste tipo; peças repetidas independentes; sem "quantas testemunhas".
{
  const md = window.MODELOS_DADOS;
  const c = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" };
  assert.ok(!R.DECISOES.some((d) => d.id === "testemunhas"), "decisão removida");
  assert.ok(!M.telas(c, md).some((t) => t.id === "caso|testemunhas"));
  M.escolher(c, "testemunha");
  const campos = (r) => M.telasDaPeca(c, md, r).filter((t) => t.tipo === "campo" && t.inst.etapa.id === "testemunha");
  assert.ok(campos({}).length && campos({}).every((t) => t.inst.k === 1), "só a peça aberta");
  assert.ok(!M.telasDaPeca(c, md, {}).some((t) => t.tipo === "decisao" && /^caso\|(testemunhas|juntadas|despachos)$/.test(t.id)));
  const resp = {}; for (const t of campos({})) resp[t.id] = "Dado Um";
  M.marcarFeitas(c, resp, md);
  const antes = JSON.stringify(resp);
  assert.strictEqual(M.podeRepetir(c), true);
  M.novaPeca(c);
  const novos = campos(resp);
  assert.ok(novos.length && novos.every((t) => t.inst.k === 2 && t.id.startsWith("testemunha2|")), "outra peça, outras chaves");
  assert.ok(novos.every((t) => resp[t.id] === undefined && M.reaproveitar(t.campo, resp, c) === null), "não herda");
  assert.strictEqual(JSON.stringify(resp), antes, "anterior intacta");
  assert.strictEqual(M.instancias(c).filter((i) => i.etapa.id === "testemunha").length, 2);
  M.novaPeca(c); assert.strictEqual(c.escolhidaK, 3);
  M.escolher(c, "abertura"); assert.strictEqual(M.podeRepetir(c), false);
  assert.throws(() => M.novaPeca(c));
}
console.log("seletor #92: ok");

// Revisão v3.1.0: NUP perguntado por peça, percurso completo com testemunha, desfazer a marcação.
{
  const md = window.MODELOS_DADOS;
  const pergunta = (id, resp = {}) => { const c = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" }; M.escolher(c, id); return M.telasDaPeca(c, md, resp).some((t) => t.id === "gerais|nup|0"); };
  for (const e of R.ETAPAS.filter((x) => x.modelo)) assert.strictEqual(pergunta(e.id), true, "NUP em " + e.id);
  assert.strictEqual(pergunta("capa", { "gerais|nup|0": "64000.000123/2026-01" }), false, "respondido não volta");
  // Percurso completo parte de ao menos uma testemunha.
  const c = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" };
  M.escolher(c, "testemunha"); M.escolher(c);
  assert.ok(M.instancias(c).some((i) => i.etapa.id === "testemunha") && M.instancias(c).some((i) => i.etapa.id === "comparecimentoTestemunha"));
  c.testemunhas = 3; M.escolher(c); assert.strictEqual(c.testemunhas, 3, "não reduz");
  // marcarFeitas devolve o desfazer.
  const d = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva", feitas: ["capa"] }; M.escolher(d, "abertura");
  const antes = JSON.stringify(d), desfazer = M.marcarFeitas(d, {}, md);
  assert.ok(d.feitas.includes("abertura")); desfazer(); assert.strictEqual(JSON.stringify(d), antes);
}
// Caso processual: toda peça pergunta nome e posto do sindicado em branco (a classe os exige); sigiloso, também os dados do sigilo.
{
  const md = window.MODELOS_DADOS;
  for (const id of ["capa", "abertura", "notificacaoPrevia"]) {
    const c = { rito: "ordinario", sindicado: "sim", classificacao: "sigilosa" }; M.escolher(c, id);
    const nomes = (r) => M.telasDaPeca(c, md, r).filter((t) => t.id.startsWith("gerais|")).map((t) => t.campo.nome);
    for (const n of ["sindicadoNome", "sindicadoPosto", "sigiloAutoridade", "sigiloFundamento", "sigiloData"]) assert.ok(nomes({}).includes(n), id + " sem " + n);
    assert.ok(!nomes({ "gerais|sindicadoNome|0": "Fulano Fictício" }).includes("sindicadoNome"));
    c.sindicado = "nao"; assert.ok(!nomes({}).includes("sindicadoNome"), "investigatório não pergunta");
  }
}
console.log("seletor revisão: ok");

// v3.2.1 (#125): a lista informa quantas existem e que a peça se repete; só nas quatro repetíveis.
{
  const pecas = (c) => Object.fromEntries(M.seletor(c).flatMap((g) => g.pecas).map((p) => [p.id, p]));
  const c = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva", juntadas: 2, despachos: 3, testemunhas: 1 };
  const p = pecas(c);
  assert.deepStrictEqual([p.juntada.repete, p.juntada.quantas], [true, 2]);
  assert.deepStrictEqual([p.despacho.repete, p.despacho.quantas], [true, 3]);
  for (const id of ["testemunha", "comparecimentoTestemunha"]) assert.deepStrictEqual([p[id].repete, p[id].quantas], [true, 1], id);
  for (const id of Object.keys(p).filter((i) => !R.ETAPAS.find((e) => e.id === i).repetir)) assert.ok(!("repete" in p[id]) && !("quantas" in p[id]), "sem repetição: " + id);
  // Caso antigo sem os números: zero; forçada sem número conta 1 (a mesma conta de instancias).
  const velho = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" };
  assert.strictEqual(pecas(velho).juntada.quantas, 0);
  M.escolher(velho, "juntada"); delete velho.juntadas;
  assert.strictEqual(pecas(velho).juntada.quantas, M.instancias(velho).filter((i) => i.etapa.id === "juntada").length);
  // Adicionar outra: escolher + novaPeca sobe 1, aponta para a nova e não toca nas respostas anteriores.
  const resp = { "juntada1|x|0": "Dado Um" }, antes = JSON.stringify(resp);
  M.escolher(c, "juntada"); M.novaPeca(c);
  assert.strictEqual(pecas(c).juntada.quantas, 3);
  assert.strictEqual(c.escolhidaK, 3);
  assert.strictEqual(JSON.stringify(resp), antes);
  assert.strictEqual(pecas(c).despacho.quantas, 3, "outras peças intactas");
}
console.log("seletor #125: ok");

// v3.2.1 (#128): cancelar repetições vazias do fim, da conferência.
{
  const novo = (extra) => ({ rito: "ordinario", sindicado: "sim", classificacao: "ostensiva", juntadas: 3, despachos: 2, ...extra });
  const chaves = (c, r) => M.vaziasDoFim(c, r).map((v) => v.chave);
  // Cancelar a última vazia; sem resposta nenhuma, só do fim.
  const c = novo(), r = { "juntada1|x|0": "Dado Um", "juntada2|x|0": "Dado Dois" };
  assert.ok(chaves(c, r).includes("juntada3") && !chaves(c, r).includes("juntada2"));
  M.cancelarPeca(c, r, "juntada3");
  assert.strictEqual(c.juntadas, 2);
  assert.strictEqual(r["juntada2|x|0"], "Dado Dois", "anterior intacta");
  // Recusar: preenchida, no meio, peça que não se repete.
  assert.throws(() => M.cancelarPeca(c, r, "juntada2"), "preenchida");
  const meio = novo(), rm = { "juntada3|x|0": "Dado" };
  assert.ok(!chaves(meio, rm).includes("juntada1") && !chaves(meio, rm).includes("juntada2"));
  assert.throws(() => M.cancelarPeca(meio, rm, "juntada2"), "no meio");
  assert.throws(() => M.cancelarPeca(meio, rm, "capa"), "não repetível");
  assert.ok(!chaves(meio, rm).includes("capa"));
  // Sequência: cancela despacho2 e depois despacho1; quantidade chega a zero e tira o tipo de forcadas e da escolha.
  const s = novo({ despachos: 2, forcadas: ["despacho"], escolhida: "despacho", escolhidaK: 2 });
  assert.throws(() => M.cancelarPeca(s, {}, "despacho1"), "ainda não é a última");
  M.cancelarPeca(s, {}, "despacho2");
  assert.strictEqual(s.despachos, 1); assert.strictEqual(s.escolhidaK, 1); assert.strictEqual(s.escolhida, "despacho");
  M.cancelarPeca(s, {}, "despacho1");
  assert.strictEqual(s.despachos, 0);
  assert.deepStrictEqual(s.forcadas, []); assert.ok(!("escolhida" in s) && !("escolhidaK" in s));
  assert.ok(!M.instancias(s).some((i) => i.etapa.id === "despacho"));
  // Escolha de outra peça não é tocada.
  const o = novo({ despachos: 1, forcadas: ["despacho", "capa"], escolhida: "capa" });
  M.cancelarPeca(o, {}, "despacho1"); assert.strictEqual(o.escolhida, "capa"); assert.deepStrictEqual(o.forcadas, ["capa"]);
  // Tipo marcado como feito (é por tipo): repetição 1 preenchida e 2 a 5 sem resposta são vazias do fim e cancelam em sequência; resposta recusa.
  const f = novo({ juntadas: 5, feitas: ["juntada", "capa"], valoresFeitos: { juntada: { "gerais|om|0": "" }, capa: {} } }), rf = { "juntada1|x|0": "a" };
  assert.deepStrictEqual(M.vaziasDoFim(f, rf).filter((v) => v.id === "juntada").map((v) => v.k), [2, 3, 4, 5]);
  for (const k of [5, 4, 3, 2]) M.cancelarPeca(f, rf, "juntada" + k);
  assert.strictEqual(f.juntadas, 1); assert.deepStrictEqual(f.feitas, ["juntada", "capa"]);
  assert.throws(() => M.cancelarPeca(f, rf, "juntada1"), "com resposta");
  const z = novo({ despachos: 1, feitas: ["despacho", "capa"], valoresFeitos: { despacho: {}, capa: {} } });
  M.cancelarPeca(z, {}, "despacho1");
  assert.deepStrictEqual(z.feitas, ["capa"]); assert.deepStrictEqual(Object.keys(z.valoresFeitos), ["capa"]);
  const d = novo({ juntadas: 10 }); assert.ok(chaves(d, { "juntada1|x|0": "a" }).includes("juntada10"));
  assert.ok(!chaves(novo({ juntadas: 2 }), { "juntada2|x|0": "a" }).some((k) => k.startsWith("juntada")));
  // Caso antigo sem respostas e sem contagens.
  assert.deepStrictEqual(M.vaziasDoFim({ rito: "ordinario", sindicado: "sim" }), []);
  // Cancelar tudo do fim, em sequência, e nenhum resíduo de valores antigos.
  const t = novo(), rt = {};
  while (M.vaziasDoFim(t, rt).length) { const u = M.vaziasDoFim(t, rt); M.cancelarPeca(t, rt, u[u.length - 1].chave); }
  assert.strictEqual(t.juntadas, 0); assert.strictEqual(t.despachos, 0);
}
// #128: comparecimento e inquirição de testemunha dividem caso.testemunhas; cancelar vale para o par.
{
  const base = () => ({ rito: "ordinario", sindicado: "sim", classificacao: "ostensiva", testemunhas: 2, forcadas: ["testemunha", "comparecimentoTestemunha"], feitas: ["testemunha", "comparecimentoTestemunha"], valoresFeitos: { testemunha: {}, comparecimentoTestemunha: {} } });
  const ch = (c, r) => M.vaziasDoFim(c, r).map((v) => v.chave).sort();
  // Um dos dois tipos com resposta: a repetição 2 não é vazia, e nada é cancelado nem perdido.
  const c = base(), r = { "comparecimentoTestemunha2|dataDocumento|0": "10/12/2026" };
  assert.ok(!ch(c, r).some((k) => /2$/.test(k)));
  assert.throws(() => M.cancelarPeca(c, r, "testemunha2"));
  assert.strictEqual(c.testemunhas, 2); assert.deepStrictEqual(Object.keys(r), ["comparecimentoTestemunha2|dataDocumento|0"]);
  // As duas vazias: cancelam juntas, e a 1 também, até zerar (feitas, forcadas e valoresFeitos saem dos dois tipos).
  const d = base(), rd = {};
  assert.deepStrictEqual(ch(d, rd), ["comparecimentoTestemunha1", "comparecimentoTestemunha2", "testemunha1", "testemunha2"]);
  M.cancelarPeca(d, rd, "testemunha2");
  assert.strictEqual(d.testemunhas, 1); assert.deepStrictEqual(ch(d, rd), ["comparecimentoTestemunha1", "testemunha1"]);
  M.cancelarPeca(d, rd, "comparecimentoTestemunha1");
  assert.strictEqual(d.testemunhas, 0); assert.deepStrictEqual([d.forcadas, d.feitas, d.valoresFeitos], [[], [], {}]);
  // Resposta na 1 impede cancelar a 1, mas a 2 vazia cancela e a 1 fica intacta.
  const e = base(), re = { "testemunha1|x|0": "Dado" };
  M.cancelarPeca(e, re, "comparecimentoTestemunha2"); assert.strictEqual(e.testemunhas, 1); assert.strictEqual(re["testemunha1|x|0"], "Dado");
  assert.deepStrictEqual(ch(e, re), []);
  // Juntada e despacho, com contadores próprios, não se afetam.
  const j = { rito: "ordinario", sindicado: "sim", juntadas: 2, despachos: 2 }, rj = { "despacho2|x|0": "a" };
  M.cancelarPeca(j, rj, "juntada2"); assert.deepStrictEqual([j.juntadas, j.despachos], [1, 2]);
}
console.log("seletor #128: ok");
