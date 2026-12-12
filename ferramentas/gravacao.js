// Gravação direta na pasta do pacote (File System Access API: Chrome e Edge). Sem DOM, testável em Node.
// raiz: FileSystemDirectoryHandle; arquivos: [{nome: "dados/x.tex", texto} ou {nome, bytes}].
(function (global) {
  "use strict";
  const existe = async (obj, m, n) => { try { await obj[m](n); return true; } catch (e) { if (e.name === "NotFoundError" || e.name === "TypeMismatchError") return false; throw e; } };

  // Percorre as subpastas; com criar=false devolve null se alguma não existir.
  async function pasta(raiz, partes, criar) {
    let d = raiz;
    for (const p of partes) {
      try { d = await d.getDirectoryHandle(p, { create: criar }); }
      catch (e) { if (!criar && (e.name === "NotFoundError" || e.name === "TypeMismatchError")) return null; throw e; }
    }
    return d;
  }

  // A pasta escolhida parece ser a principal do pacote? (tem a classe do projeto)
  const pareceRaiz = (raiz) => existe(raiz, "getFileHandle", "sindicancia.cls");

  // Nomes (dos arquivos a gravar) que já existem na pasta: o usuário confirma antes de substituí-los.
  async function existentes(raiz, arquivos) {
    const achados = [];
    for (const a of arquivos) {
      const partes = a.nome.split("/"), nome = partes.pop(), d = await pasta(raiz, partes, false);
      if (d && await existe(d, "getFileHandle", nome)) achados.push(a.nome);
    }
    return achados;
  }

  // main.tex por último: se a gravação parar no meio, o main antigo não aponta para dados novos pela metade.
  // Em caso de erro, e.gravados lista o que já foi escrito (mensagemErro o menciona).
  async function gravar(raiz, arquivos) {
    const ordem = [...arquivos.filter((a) => a.nome !== "main.tex"), ...arquivos.filter((a) => a.nome === "main.tex")], gravados = [];
    for (const a of ordem) {
      try {
        const partes = a.nome.split("/"), nome = partes.pop(), d = await pasta(raiz, partes, true);
        const w = await (await d.getFileHandle(nome, { create: true })).createWritable();
        await w.write(a.bytes || new TextEncoder().encode(a.texto));
        await w.close();
        gravados.push(a.nome);
      } catch (e) { if (e && typeof e === "object") e.gravados = gravados; throw e; }
    }
  }

  function mensagemErro(e) {
    const m = mensagemBase(e), g = (e && e.gravados) || [];
    return g.length ? m + " Já foram gravados: " + g.join(", ") + ". A pasta pode estar com arquivos de versões diferentes: grave tudo de novo (ou refaça a pasta com o .zip) antes de montar o PDF." : m;
  }
  function mensagemBase(e) {
    const n = e && e.name;
    if (n === "AbortError") return "Você não escolheu nenhuma pasta. Nada foi gravado.";
    if (n === "NotAllowedError" || n === "SecurityError")
      return "O navegador não deu permissão para gravar nesta pasta. Escolha a pasta de novo e, quando o navegador perguntar, permita a gravação. Se preferir, baixe o .zip.";
    return "Não foi possível gravar os arquivos nesta pasta (o disco pode estar cheio, ou algum arquivo estar aberto em outro programa). Feche os outros programas e tente de novo, ou baixe o .zip.";
  }

  const api = { pareceRaiz, existentes, gravar, mensagemErro };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.Gravacao = api;
})(this);
