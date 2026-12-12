// Autoteste da gravação direta na pasta do pacote, com um diretório falso: node tests/gravacao.test.js
const assert = require("assert");
const G = require("../ferramentas/gravacao.js");

function dirFalso(arvore = {}) {
  const erro = (nome) => Object.assign(new Error(nome), { name: nome });
  return {
    arvore,
    async *entries() { for (const [n, v] of Object.entries(arvore)) yield [n, { kind: v instanceof Uint8Array ? "file" : "directory" }]; },
    async getDirectoryHandle(n, o = {}) {
      if (!arvore[n]) { if (!o.create) throw erro("NotFoundError"); arvore[n] = {}; }
      if (!(arvore[n] instanceof Object) || arvore[n] instanceof Uint8Array) throw erro("TypeMismatchError");
      return dirFalso(arvore[n]);
    },
    async getFileHandle(n, o = {}) {
      if (!(n in arvore)) { if (!o.create) throw erro("NotFoundError"); arvore[n] = new Uint8Array(); }
      if (!(arvore[n] instanceof Uint8Array)) throw erro("TypeMismatchError");
      return { async getFile() { const v = arvore[n]; return { async arrayBuffer() { return v.buffer.slice(v.byteOffset, v.byteOffset + v.byteLength); } }; }, async createWritable() { return { async write(d) { arvore[n] = d; }, async close() {} }; } };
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
  // ---- caso em pasta: pasta mãe com o motor ao lado ----
  {
    const enc = (t) => new TextEncoder().encode(t);
    const motor = () => ({ "sindicancia.cls": enc("c"), "VERSAO.txt": enc("3.1.0\n"), caso: { "compilar.sh": enc("sh"), "compilar.command": enc("cmd"), "compilar.bat": enc("bat") } });
    const entrada = [{ nome: "main.tex", texto: "m" }, { nome: "dados/a.tex", texto: "a" }, { nome: "documentos/docjuntada1.pdf", bytes: new Uint8Array([37, 80]) }];
    const json = '{"versaoMotor":"3.1.0"}';

    // motor ausente ou incompleto: avisa e não cria nada
    for (const mae of [dirFalso(), dirFalso({ sindicanciaEB: { "sindicancia.cls": enc("c") } })]) {
      await assert.rejects(G.criarCaso(mae, "sd-x", entrada, json), (e) => e.name === "MotorAusente" && /sindicanciaEB/.test(G.mensagemErro(e)));
      assert.strictEqual(mae.arvore["sd-x"], undefined, "sem motor, nenhum caso é criado");
    }
    // nome inválido
    for (const n of ["", "  ", "..", "a/b", "a\\b"]) await assert.rejects(G.criarCaso(dirFalso({ sindicanciaEB: motor() }), n, entrada, json), (e) => e.name === "NomeInvalido");

    const mae = dirFalso({ sindicanciaEB: motor() });
    const pasta = await G.criarCaso(mae, "sd-um", entrada, json);
    const c = mae.arvore["sd-um"];
    assert.deepStrictEqual(Object.keys(c).sort(), ["assinadas", "caso.json", "compilar.bat", "compilar.command", "compilar.sh", "entrada", "geradas"]);
    assert.deepStrictEqual(c.assinadas, { antigos: {} }, "assinadas/ nasce vazia, com antigos/");
    assert.deepStrictEqual(c.geradas, {});
    assert.strictEqual(new TextDecoder().decode(c["compilar.sh"]), "sh");
    assert.strictEqual(new TextDecoder().decode(c.entrada["main.tex"]), "m");
    assert.deepStrictEqual([...c.entrada.documentos["docjuntada1.pdf"]], [37, 80]);
    assert.strictEqual(await G.lerCaso(pasta), json, "abrir a pasta devolve o caso gravado");
    assert.strictEqual(await G.lerCaso(dirFalso()), null, "pasta sem caso");

    // dois casos não se misturam: nome já usado é recusado e o caso existente fica intacto
    await assert.rejects(G.criarCaso(mae, "sd-um", entrada, '{"outro":1}'), (e) => e.name === "CasoExistente");
    assert.strictEqual(await G.lerCaso(pasta), json);

    // nada é gravado nem apagado em assinadas/
    c.assinadas["01_peca.pdf"] = new Uint8Array([9]); c.assinadas.antigos["old.pdf"] = new Uint8Array([8]);
    await G.gravarCaso(pasta, [{ nome: "main.tex", texto: "novo" }], '{"versaoMotor":"3.1.0","x":1}');
    assert.strictEqual(new TextDecoder().decode(c.entrada["main.tex"]), "novo");
    assert.deepStrictEqual([...c.assinadas["01_peca.pdf"]], [9]);
    assert.deepStrictEqual(Object.keys(c.assinadas), ["antigos", "01_peca.pdf"]);
    assert.ok(c.entrada.dados["a.tex"], "regravar não apaga o que já estava na entrada");
    await assert.rejects(G.gravarCaso(pasta, [{ nome: "../assinadas/x.pdf", texto: "x" }], json));
    await assert.rejects(G.gravarCaso(pasta, [{ nome: "x.tex", texto: "x" }], json, [{ nome: "assinadas/x.pdf", texto: "x" }]));
    assert.deepStrictEqual(Object.keys(c.assinadas), ["antigos", "01_peca.pdf"], "recusou gravar em assinadas/");

    // listar assinadas/ só lê: ignora antigos/ e não altera nada
    const antes = JSON.stringify(c.assinadas);
    assert.deepStrictEqual(await G.listarAssinadas(pasta), ["01_peca.pdf"]);
    assert.strictEqual(JSON.stringify(c.assinadas), antes);
    assert.deepStrictEqual(await G.listarAssinadas(dirFalso()), [], "sem assinadas/ a lista é vazia");
  }
  // ---- .zip do caso: mesma estrutura da gravação direta, com permissões Unix nos atalhos ----
  {
    const Z = require("../ferramentas/zip.js");
    const atalhos = { "compilar.sh": "sh", "compilar.command": "cmd", "compilar.bat": "bat" };
    const entrada = [{ nome: "main.tex", texto: "m" }, { nome: "documentos/docjuntada1.pdf", bytes: new Uint8Array([37, 80]) }];
    const lista = G.arquivosDoCaso(" sd-z ", entrada, '{"versaoMotor":"3.1.0"}', atalhos);
    const z = Z.criarZip(lista), dv = new DataView(z.buffer, z.byteOffset), dec = new TextDecoder();
    // lê o diretório central: nome -> { modo, texto }
    const fim = z.length - 22, n = dv.getUint16(fim + 10, true), saida = {};
    for (let p = dv.getUint32(fim + 16, true), i = 0; i < n; i++) {
      const tn = dv.getUint16(p + 28, true), nome = dec.decode(z.subarray(p + 46, p + 46 + tn)), lo = dv.getUint32(p + 42, true);
      const tam = dv.getUint32(p + 24, true), ini = lo + 30 + dv.getUint16(lo + 26, true);
      saida[nome] = { modo: dv.getUint32(p + 38, true) >>> 16, texto: dec.decode(z.subarray(ini, ini + tam)) };
      p += 46 + tn;
    }
    assert.deepStrictEqual(Object.keys(saida).sort(), ["sd-z/assinadas/", "sd-z/assinadas/antigos/", "sd-z/caso.json", "sd-z/compilar.bat", "sd-z/compilar.command", "sd-z/compilar.sh", "sd-z/entrada/documentos/docjuntada1.pdf", "sd-z/entrada/main.tex", "sd-z/geradas/"]);
    assert.strictEqual(saida["sd-z/entrada/main.tex"].texto, "m");
    assert.strictEqual(saida["sd-z/caso.json"].texto, '{"versaoMotor":"3.1.0"}');
    assert.strictEqual(saida["sd-z/compilar.sh"].modo, 0o100755);
    assert.strictEqual(saida["sd-z/compilar.command"].modo, 0o100755);
    assert.strictEqual(saida["sd-z/compilar.bat"].modo, 0o100644);
    assert.strictEqual(saida["sd-z/geradas/"].modo, 0o40755);
    assert.throws(() => G.arquivosDoCaso("a/b", entrada, "{}", atalhos), (e) => e.name === "NomeInvalido");
    // os atalhos embutidos na página são os do pacote
    const { conteudoAtalhos } = require("../ferramentas/gerar-modelos.js");
    assert.strictEqual(require("fs").readFileSync("ferramentas/atalhos-caso.js", "utf8"), conteudoAtalhos(), "atalhos-caso.js desatualizado: rode node ferramentas/gerar-modelos.js");
  }
  // ---- migração (ticket #97): caso salvo só no navegador na v3.0.0 (dados fictícios), gravado numa pasta ----
  {
    const A = require("../ferramentas/assistente-armazenamento.js");
    const enc = (t) => new TextEncoder().encode(t);
    const v300 = { versao: 1, caso: { perfil: "saj", rito: "ordinario", testemunhas: 2, juntadas: 1 }, respostas: { "portaria#1": "Fulano de Tal", "texto#2": "Linha 1\n\nLinha 2 ç" }, tela: "campo:4" };
    const d = {}; const armazem = { setItem: (k, v) => { d[k] = v; }, getItem: (k) => (k in d ? d[k] : null), removeItem() {} };
    armazem.setItem(A.CHAVE, JSON.stringify(v300));   // exatamente o que a v3.0.0 deixava no navegador
    const salvo = A.carregar(armazem);
    assert.ok(salvo, "o caso salvo da v3.0.0 é detectado");
    const mae = dirFalso({ sindicanciaEB: { "sindicancia.cls": enc("c"), "VERSAO.txt": enc("3.1.0\n"), caso: { "compilar.sh": enc("sh"), "compilar.command": enc("cmd"), "compilar.bat": enc("bat") } } });
    const pasta = await G.criarCaso(mae, "sd-migrado", [{ nome: "main.tex", texto: "m" }], A.textoCaso(salvo, "3.1.0", "3.1.0"));
    const volta = A.restaurar(await G.lerCaso(pasta));
    assert.deepStrictEqual({ caso: volta.caso, respostas: volta.respostas, tela: volta.tela }, { caso: v300.caso, respostas: v300.respostas, tela: v300.tela }, "igual ao original, sem perda");
    assert.strictEqual(JSON.parse(await G.lerCaso(pasta)).versaoMotor, "3.1.0");
  }
  // Revisão v3.1.0: o arquivo do caso gravado traz a peça da geração atual como feita (marca antes de montar o texto; desfaz se falhar).
  {
    global.window = global; require("../ferramentas/modelos-dados.js");
    const M = require("../ferramentas/assistente-motor.js"), A = require("../ferramentas/assistente-armazenamento.js");
    const enc = (t) => new TextEncoder().encode(t);
    const mae = dirFalso({ sindicanciaEB: { "sindicancia.cls": enc("c"), "VERSAO.txt": enc("3.1.0\n"), caso: { "compilar.sh": enc("sh"), "compilar.command": enc("cmd"), "compilar.bat": enc("bat") } } });
    const caso = { rito: "ordinario", sindicado: "sim", classificacao: "ostensiva" }, respostas = { "gerais|om|0": "1º Batalhão Fictício" };
    M.escolher(caso, "abertura");
    const desfazer = M.marcarFeitas(caso, respostas, window.MODELOS_DADOS);
    const pasta = await G.criarCaso(mae, "sd-feita", [{ nome: "main.tex", texto: "m" }], A.textoCaso({ caso, respostas, tela: "fim" }, "3.1.0", "3.1.0"));
    const gravado = A.restaurar(await G.lerCaso(pasta)).caso;
    assert.deepStrictEqual(gravado.feitas, ["abertura"]);
    assert.ok(gravado.valoresFeitos.abertura, "valores da geração atual no arquivo do caso");
    desfazer(); assert.strictEqual(caso.feitas, undefined); assert.strictEqual(caso.valoresFeitos, undefined);
  }
  console.log("gravacao: ok");
})();
