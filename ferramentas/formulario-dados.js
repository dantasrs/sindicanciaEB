// Leitor e gravador dos arquivos dados/*.tex do sindicanciaEB.
// Um "campo" é um comando no início da linha seguido de um ou mais argumentos {...}:
//   \sindicanteNome{FULANO}            -> 1 campo
//   \dataDocumento{2}{maio}{2026}{UF}  -> 4 campos
// Todo o resto do arquivo (comentários, linhas em branco, \novaJuntada etc.) é preservado.
(function (global) {
  "use strict";

  // Fecha o grupo que abre em texto[inicio] === "{"; devolve o índice do "}" correspondente.
  function fecharGrupo(texto, inicio) {
    let nivel = 0;
    for (let i = inicio; i < texto.length; i++) {
      const c = texto[i];
      if (c === "\\") { i++; continue; }            // \{ \} \% não contam
      if (c === "%") {                               // comentário até o fim da linha
        const fim = texto.indexOf("\n", i);
        if (fim < 0) return -1;
        i = fim; continue;
      }
      if (c === "{") nivel++;
      else if (c === "}" && --nivel === 0) return i;
    }
    return -1;
  }

  // Divide o arquivo em partes: {tipo:"texto", valor} ou {tipo:"comando", nome, args:[...], dica, ajuda}.
  function ler(texto) {
    const partes = [];
    const re = /^\\([A-Za-z]+)(?=\{)/gm;
    let pos = 0, m;
    let comentarios = [];
    while ((m = re.exec(texto)) !== null) {
      const args = [];
      let i = m.index + m[0].length;
      while (texto[i] === "{") {
        const fim = fecharGrupo(texto, i);
        if (fim < 0) break;
        args.push(texto.slice(i + 1, fim));
        i = fim + 1;
      }
      if (args.length === 0) continue;
      const antes = texto.slice(pos, m.index);
      partes.push({ tipo: "texto", valor: antes });
      // Comentários logo acima explicam o campo.
      comentarios = antes.split("\n").map((l) => l.trim());
      while (comentarios.length && comentarios[comentarios.length - 1] === "") comentarios.pop();
      const ajuda = [];
      for (let k = comentarios.length - 1; k >= 0 && comentarios[k].startsWith("%"); k--) {
        const linha = comentarios[k].replace(/^%+\s?/, "");
        if (/^[-=]{5,}$/.test(linha)) continue;     // linhas de moldura
        ajuda.unshift(linha);
      }
      const resto = texto.slice(i, texto.indexOf("\n", i) < 0 ? texto.length : texto.indexOf("\n", i));
      const dica = (resto.match(/%\s*(.*)$/) || [, ""])[1];
      partes.push({ tipo: "comando", nome: m[1], args, dica, ajuda: ajuda.join(" ") });
      pos = i;
      re.lastIndex = i;
    }
    partes.push({ tipo: "texto", valor: texto.slice(pos) });
    return partes;
  }

  function gravar(partes) {
    return partes.map((p) => p.tipo === "texto" ? p.valor
      : "\\" + p.nome + p.args.map((a) => "{" + a + "}").join("")).join("");
  }

  // Escapa caracteres especiais do LaTeX em texto simples (campos de uma linha).
  function escapar(valor) {
    return valor.replace(/(^|[^\\])([%&#$_])/g, "$1\\$2").replace(/(^|[^\\])([%&#$_])/g, "$1\\$2");
  }

  const api = { ler, gravar, escapar, fecharGrupo };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.FormularioDados = api;
})(this);
