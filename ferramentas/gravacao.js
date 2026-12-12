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
    const ehMain = (a) => /(^|\/)main\.tex$/.test(a.nome), ordem = [...arquivos.filter((a) => !ehMain(a)), ...arquivos.filter(ehMain)], gravados = [];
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

  // ---- Caso em pasta: <mãe>/sindicanciaEB (motor) e <mãe>/<caso>/{entrada,geradas,assinadas/antigos,caso.json,compilar.*} ----
  const falha = (name, message) => Object.assign(new Error(message), { name });
  async function lerArquivo(dir, partes) {
    const d = await pasta(dir, partes.slice(0, -1), false);
    if (!d || !(await existe(d, "getFileHandle", partes[partes.length - 1]))) return null;
    return new Uint8Array(await (await (await d.getFileHandle(partes[partes.length - 1])).getFile()).arrayBuffer());
  }
  const ATALHOS = ["compilar.sh", "compilar.command", "compilar.bat"];

  // Confere o motor ao lado do caso. Devolve { versao, atalhos } ou lança MotorAusente.
  async function motorAoLado(mae) {
    const f = (...p) => lerArquivo(mae, ["sindicanciaEB", ...p]);
    const [cls, versao, ...bytes] = await Promise.all([f("sindicancia.cls"), f("VERSAO.txt"), ...ATALHOS.map((n) => f("caso", n))]);
    if (!cls || !versao || bytes.some((b) => !b)) throw falha("MotorAusente", "Não encontrei a pasta sindicanciaEB (o programa) dentro da pasta que você escolheu. Extraia o pacote do programa nessa mesma pasta, ou escolha a pasta onde ele está, e tente de novo. Nada foi gravado.");
    return { versao: new TextDecoder().decode(versao).split(/\r?\n/)[0].trim(), atalhos: ATALHOS.map((nome, i) => ({ nome, bytes: bytes[i] })) };
  }

  // O caso aberto numa pasta: texto do caso.json, ou null se a pasta não for de um caso.
  async function lerCaso(pastaCaso) {
    const b = await lerArquivo(pastaCaso, ["caso.json"]);
    return b && new TextDecoder().decode(b);
  }

  // Nomes dos arquivos em assinadas/ (só leitura; sem a pasta, lista vazia).
  async function listarAssinadas(pastaCaso) {
    const d = await pasta(pastaCaso, ["assinadas"], false), nomes = [];
    if (d) for await (const [n, h] of d.entries()) if (h.kind !== "directory") nomes.push(n);
    return nomes;
  }

  // Grava a entrada, os atalhos (extras) e, por último, o caso.json. Só cria e substitui; nunca apaga,
  // e recusa qualquer nome que caia em assinadas/ (o motor nunca grava ali).
  async function gravarCaso(pastaCaso, entrada, textoCaso, extras = []) {
    const todos = [...entrada.map((a) => ({ ...a, nome: "entrada/" + a.nome })), ...extras];
    for (const a of todos) if (/(^|\/)\.\.?(\/|$)/.test(a.nome) || /^(assinadas)(\/|$)/i.test(a.nome)) throw falha("NomeInvalido", "Nome de arquivo não permitido: " + a.nome);
    for (const d of [["geradas"], ["assinadas", "antigos"]]) await pasta(pastaCaso, d, true);
    await gravar(pastaCaso, [...todos, { nome: "caso.json", texto: textoCaso }]);
  }

  function nomeDoCaso(nome) {
    nome = String(nome || "").trim();
    if (!nome || nome === "." || nome === ".." || /[\\/:*?"<>|]/.test(nome)) throw falha("NomeInvalido", "Escolha outro nome para a pasta do caso: não use barras nem os sinais : * ? \" < > |.");
    return nome;
  }

  // Mesma estrutura de criarCaso, como lista de arquivos para o .zip (navegadores sem acesso a pasta).
  // atalhos: {"compilar.sh": texto, ...}. Pastas vazias entram como "x/"; .sh e .command levam o bit de execução.
  function arquivosDoCaso(nome, entrada, textoCaso, atalhos) {
    nome = nomeDoCaso(nome);
    const dir = (n) => ({ nome: nome + "/" + n + "/", texto: "", modo: 0o40755 });
    return [dir("geradas"), dir("assinadas"), dir("assinadas/antigos"),
      ...entrada.map((a) => ({ ...a, nome: nome + "/entrada/" + a.nome })),
      ...Object.entries(atalhos).map(([n, texto]) => ({ nome: nome + "/" + n, texto, modo: /\.(sh|command)$/.test(n) ? 0o100755 : 0o100644 })),
      { nome: nome + "/caso.json", texto: textoCaso }];
  }

  // Cria a pasta do caso dentro da pasta mãe (que precisa ter o motor). Nunca reaproveita uma pasta que já tem caso.
  async function criarCaso(mae, nome, entrada, textoCaso) {
    nome = nomeDoCaso(nome);
    const { atalhos } = await motorAoLado(mae);
    if (await existe(mae, "getDirectoryHandle", nome)) throw falha("CasoExistente", "Já existe uma pasta chamada \"" + nome + "\" aí. Escolha outro nome para este caso, ou abra a pasta existente. Nada foi gravado.");
    const pastaCaso = await mae.getDirectoryHandle(nome, { create: true });
    await gravarCaso(pastaCaso, entrada, textoCaso, atalhos);
    return pastaCaso;
  }

  function mensagemErro(e) {
    if (e && (e.name === "MotorAusente" || e.name === "NomeInvalido" || e.name === "CasoExistente")) return e.message;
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

  const api = { pareceRaiz, existentes, gravar, motorAoLado, lerCaso, listarAssinadas, gravarCaso, criarCaso, arquivosDoCaso, mensagemErro };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.Gravacao = api;
})(this);
