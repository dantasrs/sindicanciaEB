// main.pdf acumulado: duas peças feitas em momentos diferentes (dados fictícios) saem juntas, na ordem do rito.
// node tests/acumulado.test.js                  confere o main.tex de cada momento
// node tests/acumulado.test.js --escrever <dir> <1|2>   grava main.tex e dados/ do momento 1 (capa) ou 2 (capa + abertura) em <dir> (usado por tests/acumulado.sh)
const fs = require("fs");
const path = require("path");
const assert = require("assert");
global.window = global;
require("../ferramentas/modelos-dados.js");
const modelos = window.MODELOS_DADOS;
const M = require("../ferramentas/assistente-motor.js");
const Conf = require("../ferramentas/conferencia.js");

const caso = { rito: "ordinario", sindicado: "nao", classificacao: "ostensiva" };
const respostas = {};
const TEXTO = { sindicantePosto: "Cap", autoridadePosto: "Ten Cel", cidade: "Cidade Fictícia/UF" };
// Faz a peça como o usuário: escolhe, responde as telas dela, gera e marca como feita.
function fazer(id, dia) {
  M.escolher(caso, id);
  // Dados do caso que a classe exige (\CampoObrigatorio) e a peça cita por \ValorCampo, não por \get.
  const gerais = M.instancias(caso).find((i) => i.etapa.id === "gerais");
  const telas = [...M.campos(gerais, caso, modelos).map((campo) => ({ tipo: "campo", campo })), ...M.telasDaPeca(caso, modelos, respostas)];
  for (const t of telas) {
    if (t.tipo !== "campo") continue;
    const c = t.campo;
    if (respostas[c.id] !== undefined) continue;
    respostas[c.id] = c.nome === "dataDocumento" ? (id === "capa" ? "" : "2026-05-0" + dia) : c.nome in TEXTO ? TEXTO[c.nome] : /ISO$/.test(c.nome) ? "2026-04-20" : c.cfg.tipo === "data" ? "2026-05-02" : c.cfg.tipo === "escolha" ? c.cfg.opcoes[0][0] : c.cfg.tipo === "numero" || /Numero|Folhas|Volume/.test(c.nome) ? "1" : "Texto fictício de " + c.nome;
  }
  const arquivos = M.gerar(caso, respostas, modelos);
  M.marcarFeitas(caso, respostas, modelos);
  return arquivos;
}
const pecasDe = (arquivos) => [...arquivos.find((a) => a.nome === "main.tex").texto.matchAll(/\\GerarDocumento\{([^}]+)\}/g)].map((m) => m[1]);

const um = fazer("capa", 1);
assert.deepStrictEqual(pecasDe(um), ["capa"], "primeiro dia: só a peça escolhida");
const dois = fazer("abertura", 2);
const p2 = pecasDe(dois);
assert.strictEqual(p2.length, 2, "segundo dia: a nova peça e a já feita");
assert.ok(p2[0].includes("capa") && p2[1].includes("abertura") && p2.indexOf(p2[0]) < p2.indexOf(p2[1]), "na ordem do rito");
// A conferência olha só as peças que vão para o main.pdf.
assert.ok(Conf.conferir(caso, respostas, modelos).every((i) => !/Parecer|Relat/.test(i.peca)), "sem cobrar peças fora do main.pdf");
// Sem peça escolhida (percurso completo), entram todas.
M.escolher(caso);
assert.ok(pecasDe(M.gerar(caso, respostas, modelos)).length > 2);
M.escolher(caso, "abertura");

const i = process.argv.indexOf("--escrever");
if (i > 0) {
  for (const a of process.argv[i + 2] === "1" ? um : dois) {
    const f = path.join(process.argv[i + 1], a.nome);
    fs.mkdirSync(path.dirname(f), { recursive: true });
    fs.writeFileSync(f, a.texto);
  }
}
console.log("acumulado.test.js: ok");
