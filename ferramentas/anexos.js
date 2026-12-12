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

  // anexos: {k: {name, bytes}}. Todo PDF anexado é gravado, venha a peça do percurso completo ou do seletor.
  function incluir(arquivos, anexos) {
    const extras = Object.keys(anexos).map(Number).sort((a, b) => a - b).map((k) => ({ nome: nomeNoZip(k), bytes: anexos[k].bytes }));
    return arquivos.concat(extras);
  }

  // Números das juntadas que entram nas peças geradas e ainda não têm PDF anexado.
  function semPdf(arquivos, anexos) {
    return arquivos.map((a) => /^dados\/dados-anexo-e-l-juntada(\d+)\.tex$/.exec(a.nome)).filter(Boolean)
      .map((m) => +m[1]).filter((k) => !anexos[k]).sort((a, b) => a - b);
  }

  const api = { nomeNoZip, problema, incluir, semPdf };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.Anexos = api;
})(this);
