// Gera ferramentas/modelos-dados.js com os arquivos de dados/ embutidos, para o
// assistente funcionar offline sem pedir a pasta. Rode a partir da raiz depois de
// mudar qualquer arquivo de dados/:  node ferramentas/gerar-modelos.js
const fs = require("fs");
const path = require("path");

function conteudo() {
  const modelos = {};
  for (const f of fs.readdirSync("dados").filter((f) => f.endsWith(".tex")).sort()) {
    modelos[f] = fs.readFileSync(path.join("dados", f), "utf8");
  }
  return "// Gerado por ferramentas/gerar-modelos.js a partir de dados/. Não edite à mão.\n" +
    "window.MODELOS_DADOS = " + JSON.stringify(modelos, null, 1) + ";\n";
}

if (require.main === module) {
  fs.writeFileSync("ferramentas/modelos-dados.js", conteudo());
  console.log("ferramentas/modelos-dados.js atualizado");
}
module.exports = { conteudo };
