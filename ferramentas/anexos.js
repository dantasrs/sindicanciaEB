// PDFs das juntadas: nome que a classe espera, validação e inclusão no .zip (sem DOM, testável em Node).
(function (global) {
  "use strict";
  const nomeNoZip = (k) => "documentos/docjuntada" + k + ".pdf";

  // arquivo: {name, bytes: Uint8Array}. Devolve "" se for PDF, senão a mensagem para o usuário.
  // Confere o conteúdo (%PDF-), não só a extensão: um .pdf renomeado de outro formato quebraria a compilação.
  function problema(arquivo) {
    if (!/\.pdf$/i.test(arquivo.name)) return "\"" + arquivo.name + "\" não é um PDF. Escolha um arquivo com final .pdf.";
    const b = arquivo.bytes;
    if (!(b && b.length >= 5 && String.fromCharCode(b[0], b[1], b[2], b[3], b[4]) === "%PDF-"))
      return "\"" + arquivo.name + "\" não parece ser um PDF válido. Escolha outro arquivo.";
    return "";
  }

  // anexos: {k: {name, bytes}}; só entram as juntadas que existem (1..n).
  function incluir(arquivos, anexos, n) {
    const extras = [];
    for (let k = 1; k <= n; k++) if (anexos[k]) extras.push({ nome: nomeNoZip(k), bytes: anexos[k].bytes });
    return arquivos.concat(extras);
  }

  const api = { nomeNoZip, problema, incluir };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.Anexos = api;
})(this);
