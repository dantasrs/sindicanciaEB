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

// Atalhos de pacote/caso/, embutidos para o .zip do caso nos navegadores que não gravam em pasta.
function conteudoAtalhos() {
  const a = {};
  for (const f of ["compilar.sh", "compilar.command", "compilar.bat"]) a[f] = fs.readFileSync(path.join("pacote/caso", f), "utf8");
  return "// Gerado por ferramentas/gerar-modelos.js a partir de pacote/caso/. Não edite à mão.\n" +
    "window.ATALHOS_CASO = " + JSON.stringify(a, null, 1) + ";\n";
}

if (require.main === module) {
  fs.writeFileSync("ferramentas/modelos-dados.js", conteudo());
  fs.writeFileSync("ferramentas/atalhos-caso.js", conteudoAtalhos());
  console.log("ferramentas/modelos-dados.js e atalhos-caso.js atualizados");
}
module.exports = { conteudo, conteudoAtalhos };
