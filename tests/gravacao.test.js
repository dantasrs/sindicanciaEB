// Autoteste da gravação direta na pasta do pacote, com um diretório falso: node tests/gravacao.test.js
const assert = require("assert");
const G = require("../ferramentas/gravacao.js");

function dirFalso(arvore = {}) {
  const erro = (nome) => Object.assign(new Error(nome), { name: nome });
  return {
    arvore,
    async getDirectoryHandle(n, o = {}) {
      if (!arvore[n]) { if (!o.create) throw erro("NotFoundError"); arvore[n] = {}; }
      if (!(arvore[n] instanceof Object) || arvore[n] instanceof Uint8Array) throw erro("TypeMismatchError");
      return dirFalso(arvore[n]);
    },
    async getFileHandle(n, o = {}) {
      if (!(n in arvore)) { if (!o.create) throw erro("NotFoundError"); arvore[n] = new Uint8Array(); }
      if (!(arvore[n] instanceof Uint8Array)) throw erro("TypeMismatchError");
      return { async createWritable() { return { async write(d) { arvore[n] = d; }, async close() {} }; } };
    },
  };
}
const arquivos = [{ nome: "main.tex", texto: "ola é" }, { nome: "documentos/docjuntada1.pdf", bytes: new Uint8Array([37, 80]) }];

(async () => {
  const raiz = dirFalso({ "sindicancia.cls": new Uint8Array(), documentos: { "docjuntada1.pdf": new Uint8Array([1]) } });
  assert.strictEqual(await G.pareceRaiz(raiz), true);
  assert.strictEqual(await G.pareceRaiz(dirFalso()), false);
  assert.deepStrictEqual(await G.existentes(raiz, arquivos), ["documentos/docjuntada1.pdf"]);

  await G.gravar(raiz, arquivos);
  assert.strictEqual(new TextDecoder().decode(raiz.arvore["main.tex"]), "ola é", "texto em UTF-8");
  assert.deepStrictEqual([...raiz.arvore.documentos["docjuntada1.pdf"]], [37, 80], "bytes do PDF intactos");

  // erros viram mensagens em português
  const msg = (n) => G.mensagemErro(Object.assign(new Error("x"), { name: n }));
  assert.ok(/permiss/i.test(msg("NotAllowedError")) && /permiss/i.test(msg("SecurityError")));
  assert.ok(/cancel|escolh/i.test(msg("AbortError")));
  assert.ok(/gravar/i.test(msg("QuotaExceededError")) && /gravar/i.test(msg("Qualquer")));
  const falha = dirFalso(); falha.getFileHandle = async () => { throw Object.assign(new Error("x"), { name: "NotAllowedError" }); };
  await assert.rejects(G.gravar(falha, arquivos), (e) => /permiss/i.test(G.mensagemErro(e)));
  // Falha no meio: main.tex fica por último e a mensagem diz o que já foi gravado.
  {
    const raiz2 = dirFalso();
    const arqs = [{ nome: "main.tex", texto: "m" }, { nome: "dados/a.tex", texto: "a" }, { nome: "dados/b.tex", texto: "b" }];
    const orig = raiz2.getDirectoryHandle.bind(raiz2);
    raiz2.getDirectoryHandle = async (n, o) => { const d = await orig(n, o); const g = d.getFileHandle.bind(d); d.getFileHandle = async (f, oo) => { if (f === "b.tex") throw Object.assign(new Error("x"), { name: "QuotaExceededError" }); return g(f, oo); }; return d; };
    let erro;
    try { await G.gravar(raiz2, arqs); } catch (e) { erro = e; }
    assert.ok(erro, "deveria falhar");
    assert.strictEqual(raiz2.arvore["main.tex"], undefined, "main.tex não é gravado antes dos demais");
    const m = G.mensagemErro(erro);
    assert.ok(/dados\/a\.tex/.test(m) && /refeita|refaça|de novo/i.test(m) && /versões diferentes/.test(m), m);
    assert.ok(G.mensagemErro(Object.assign(new Error("x"), { name: "AbortError" })).includes("Nada foi gravado"));
    const ok = dirFalso(); await G.gravar(ok, arqs);
    assert.deepStrictEqual(Object.keys(ok.arvore), ["dados", "main.tex"], "main.tex por último");
  }
  console.log("gravacao: ok");
})();
