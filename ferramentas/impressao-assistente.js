// Impressão digital dos arquivos que formam o assistente (os <script src> de assistente.html e a própria página).
// Usada pelo script de captura (grava) e por tests/documentacao.test.js (confere). Só Node.
const fs = require("fs"), path = require("path"), crypto = require("crypto");

const ARQUIVO = path.join("doc", "imagens", "assistente.sha256");

function arquivosDoAssistente(raiz) {
  const html = fs.readFileSync(path.join(raiz, "ferramentas", "assistente.html"), "utf8");
  const scripts = [...html.matchAll(/<script\s+src="([^"]+)"/g)].map((m) => m[1]);
  return ["assistente.html", ...scripts].map((f) => path.join("ferramentas", f));
}

// SHA-256 dos textos, sem diferença de fim de linha (CRLF do Windows não conta como mudança).
function calcular(raiz) {
  const h = crypto.createHash("sha256");
  for (const f of arquivosDoAssistente(raiz)) {
    h.update(f.split(path.sep).join("/") + "\n" + fs.readFileSync(path.join(raiz, f), "utf8").replace(/\r\n/g, "\n") + "\n");
  }
  return h.digest("hex");
}

// Imagens citadas no manual por \includegraphics, resolvidas a partir de doc/ ou de doc/imagens/.
function imagensDoManual(raiz) {
  const tex = fs.readFileSync(path.join(raiz, "doc", "sindicanciaEB-manual.tex"), "utf8").replace(/^\s*%.*$/gm, "");
  return [...tex.matchAll(/\\includegraphics(?:\[[^\]]*\])?\{([^}]+)\}/g)].map((m) => m[1]);
}
const existe = (raiz, nome) => ["", "imagens"].some((d) => [nome, nome + ".png"].some((n) => fs.existsSync(path.join(raiz, "doc", d, n))));

// Lista de problemas (vazia se está tudo certo).
function problemas(raiz) {
  const out = [];
  for (const n of imagensDoManual(raiz)) if (!existe(raiz, n)) out.push(`O manual cita a imagem "${n}", que não existe em doc/imagens/. Rode: bash ferramentas/capturar-telas.sh`);
  const f = path.join(raiz, ARQUIVO);
  const gravada = fs.existsSync(f) ? fs.readFileSync(f, "utf8").trim() : null;
  if (gravada !== calcular(raiz)) out.push("O assistente mudou (ou nunca teve imagens) sem as imagens das telas serem refeitas. Rode: bash ferramentas/capturar-telas.sh e inclua doc/imagens/ no commit.");
  return out;
}

module.exports = { ARQUIVO, arquivosDoAssistente, calcular, imagensDoManual, problemas };
