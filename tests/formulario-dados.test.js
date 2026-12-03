// Autoteste do leitor do formulário: node tests/formulario-dados.test.js (a partir da raiz).
const fs = require("fs");
const assert = require("assert");
const { ler, gravar, escapar } = require("../ferramentas/formulario-dados.js");

let campos = 0;
for (const f of fs.readdirSync("dados").filter((f) => f.endsWith(".tex"))) {
  const texto = fs.readFileSync("dados/" + f, "utf8");
  const partes = ler(texto);
  assert.strictEqual(gravar(partes), texto, "ida e volta alterou " + f);
  campos += partes.filter((p) => p.tipo === "comando").length;
}

const p = ler("% Nome completo\n\\sindicanteNome{FULANO}% em maiúsculas\n\\dataDocumento{2}{maio}{2026}{UF}\n\\novaJuntada\n\\itens{%\n  \\item a {b}\n}\n");
const cmds = p.filter((x) => x.tipo === "comando");
assert.deepStrictEqual(cmds.map((c) => c.nome), ["sindicanteNome", "dataDocumento", "itens"]);
assert.strictEqual(cmds[0].ajuda, "Nome completo");
assert.strictEqual(cmds[0].dica, "em maiúsculas");
assert.deepStrictEqual(cmds[1].args, ["2", "maio", "2026", "UF"]);
assert.strictEqual(cmds[2].args[0], "%\n  \\item a {b}\n");
cmds[0].args[0] = "BELTRANO";
assert.ok(gravar(p).includes("\\sindicanteNome{BELTRANO}% em maiúsculas\n"));
assert.strictEqual(escapar("50% & R$ 10_#"), "50\\% \\& R\\$ 10\\_\\#");
assert.strictEqual(escapar("já \\% escapado"), "já \\% escapado");
console.log("formulario-dados: ok (" + campos + " campos em dados/)");
