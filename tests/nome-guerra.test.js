// Nome de guerra (v3.2.0): campo opcional ao lado do nome de cada papel, guardado no caso e emitido nos dados. Só dados fictícios.
const assert = require("assert");
global.window = global;
require("../ferramentas/modelos-dados.js");
const M = require("../ferramentas/assistente-motor.js");
const R = require("../ferramentas/roteiro.js");

const papeis = ["autoridade", "sindicante", "sindicado", "escrivao", "testemunha", "testemunhaInquiricao", "tcp", "responsavel"];
// Todo campo de nome do roteiro tem o seu nome de guerra, logo depois dele, opcional e com ajuda simples.
for (const p of papeis) {
  const c = R.PERGUNTAS[p + "NomeGuerra"];
  assert.ok(c && c.rotulo === "Nome de guerra", p);
  assert.ok(!c.oculto && /Deixe em branco/.test(c.ajuda) && !/LaTeX|\.tex|JSON/.test(c.ajuda), p + ": ajuda");
  assert.strictEqual(c.quando, R.PERGUNTAS[p + "Nome"].quando, p + ": aparece quando o nome aparece");
}
// Nos arquivos de dados: "\<papel>NomeGuerra" vem logo depois do nome do papel, onde ele existe.
for (const p of papeis) {
  const arquivos = Object.entries(window.MODELOS_DADOS).filter(([, t]) => new RegExp("\\\\(newcommand\\{\\\\)?" + p + "Nome\\}?\\{").test(t));
  assert.ok(arquivos.length, p + " sem arquivo de dados");
  for (const [f, t] of arquivos) {
    const l = t.split("\n").map((x) => x.replace(/^\\newcommand\{(\\\w+)\}/, "$1")).filter((x) => new RegExp("^\\\\" + p + "Nome(Guerra)?[{]").test(x));
    assert.ok(/NomeGuerra/.test(l[1] || ""), f + ": " + p + "NomeGuerra deve vir logo depois do nome");
  }
}
// Caso completo (fictício): cada resposta de guerra é guardada e emitida; sem a resposta (caso antigo) sai vazio e o caso abre.
const caso = { perfil: "saj", origem: "comum", rito: "ordinario", sindicado: "sim", classificacao: "ostensiva", escrivao: "sim", testemunhas: 1, dano: "sim", tipoDano: "material", extras: ["prontuario"] };
const campos = M.telas(caso, window.MODELOS_DADOS).filter((t) => t.tipo === "campo").map((t) => t.campo);
const guerras = campos.filter((c) => /NomeGuerra$/.test(c.nome));
const nomes = new Set(guerras.map((c) => c.nome));
for (const p of papeis) assert.ok(nomes.has(p + "NomeGuerra"), p + " sem tela de nome de guerra: " + [...nomes]);
for (const g of guerras) { // vem logo depois do nome do mesmo papel, na mesma peça
  const i = campos.indexOf(g);
  assert.strictEqual(campos[i - 1].nome, g.nome.replace("Guerra", ""), g.id + ": deve vir logo depois do nome");
  assert.strictEqual(campos[i - 1].inst.chave, g.inst.chave);
}
const respostas = {}; for (const g of guerras) respostas[g.id] = "Silva";
const emitido = M.gerar(caso, respostas, window.MODELOS_DADOS).map((a) => a.texto).join("\n");
for (const p of papeis) assert.ok(new RegExp("\\\\(newcommand\\{\\\\)?" + p + "NomeGuerra\\}?\\{Silva\\}").test(emitido), p + " não emitido");
const antigo = M.gerar(caso, {}, window.MODELOS_DADOS).map((a) => a.texto).join("\n");   // resposta ausente = campo vazio, sem negrito
for (const p of papeis.filter((x) => x !== "tcp")) assert.ok(!antigo.includes("NomeGuerra{Silva}") && new RegExp("\\\\(newcommand\\{\\\\)?" + p + "NomeGuerra\\}?\\{\\}").test(antigo), p + " antigo deve sair vazio");
assert.ok(antigo.includes("\\newcommand{\\tcpNomeGuerra}{\\getSindicadoNomeGuerraBruto}"), "tcp sem resposta segue o nome de guerra do sindicado");
console.log("nome-guerra.test.js ok");
