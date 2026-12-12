// Motor do assistente: monta as telas a partir do roteiro e gera os arquivos .tex e o main.tex.
// Sem DOM: roda no navegador e no Node (tests/assistente.test.js).
(function (global) {
  "use strict";
  const req = typeof require === "function";
  const FD = req ? require("./formulario-dados.js") : global.FormularioDados;
  const R = req ? require("./roteiro.js") : global.Roteiro;
  const { ler, gravar, escapar } = FD;

  const MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];
  const pad = (n) => String(n).padStart(2, "0");
  // "2026-06-05" (input type=date) -> partes
  function partesData(iso) {
    const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso || "");
    return m ? { ano: m[1], mes: +m[2], dia: +m[3] } : null;
  }
  const dataExtenso = (d) => pad(d.dia) + " de " + MESES[d.mes - 1] + " de " + d.ano;
  const horaTexto = (h) => (/^(\d{2}):(\d{2})$/.test(h || "") ? h.replace(":", "h") : h);
  const minutos = (h) => { const m = /^(\d{2}):(\d{2})$/.exec(h || ""); return m ? String(+m[1] * 60 + +m[2]) : null; };

  // Valor de exemplo do modelo que não deve virar resposta (SINDICANTE, 00 de mês, XX...).
  function ehMarcador(v) {
    const s = v.replace(/^%.*$/gm, "").trim();
    return !s || /\b(XX|000+|0000)\b|00 de mês|00h00|mês de|DIA DO|[A-ZÁÉÍÓÚÂÊÔÃÕÇ]{3,}[ /][A-ZÁÉÍÓÚÂÊÔÃÕÇ]{3,}|^[A-ZÁÉÍÓÚÂÊÔÃÕÇ/ ]{6,}$/.test(s);
  }
  const temAutomatico = (v) => /\\get[A-Z]/.test(v);

  // Linhas extras do cabeçalho (acima e abaixo do nome da OM), guardadas numa só resposta.
  const ID_CABECALHO = "gerais|cabecalhoLinhas|0";
  const ESC_LINHA = { "\\": "\\textbackslash{}", "{": "\\{", "}": "\\}", "~": "\\textasciitilde{}", "^": "\\textasciicircum{}",
    "%": "\\%", "&": "\\&", "#": "\\#", "$": "\\$", "_": "\\_" };
  const escaparLinha = (s) => s.replace(/[\\{}~^%&#$_]/g, (ch) => ESC_LINHA[ch]);
  const limpar = (l) => (Array.isArray(l) ? l : []).map((x) => String(x).replace(/\s+/g, " ").trim()).filter(Boolean);
  // Sem resposta nova, aproveita as respostas dos três campos antigos (rascunhos anteriores).
  function linhasCabecalho(respostas) {
    const v = respostas[ID_CABECALHO];
    if (v && typeof v === "object") return { acima: limpar(v.acima), abaixo: limpar(v.abaixo) };
    const a = (n) => respostas["gerais|" + n + "|0"] || "";
    const hist = a("omNomeHistorico").trim();
    return { acima: limpar([a("omSuperior")]), abaixo: limpar([a("omComplemento"), hist && "\u201c" + hist + "\u201d"]) };
  }
  // Linhas da prévia, na ordem em que saem no PDF.
  function previaCabecalho(om, linhas) {
    return ["MINISTÉRIO DA DEFESA", "EXÉRCITO BRASILEIRO", ...limpar(linhas.acima), (om || "").trim() || "NOME DA ORGANIZAÇÃO MILITAR", ...limpar(linhas.abaixo)];
  }

  function pergunta(nome) { return R.PERGUNTAS[nome] || {}; }

  // Peças do caso, na ordem do rito, com o arquivo de dados de cada uma.
  function instancias(caso) {
    const lista = [];
    for (const e of R.ETAPAS) {
      const forcada = (caso.forcadas || []).includes(e.id);   // peça escolhida no seletor, mesmo fora do caminho
      if (e.quando && !e.quando(caso) && !forcada) continue;
      const n = e.repetir ? Math.max(forcada ? 1 : 0, +caso[e.repetir] || 0) : 1;
      for (let k = 1; k <= n; k++) {
        const arquivo = e.repetir ? e.nomeRepeticao(k) : (e.nomeArquivo || e.arquivo);
        lista.push({ etapa: e, k, n, arquivo, chave: e.id + (e.repetir ? k : ""),
          titulo: e.titulo + (e.repetir && n > 1 ? " " + k : "") });
      }
    }
    return lista;
  }

  // Campos perguntáveis de uma peça.
  function campos(inst, caso, modelos) {
    const e = inst.etapa;
    const out = [];
    if (e.id === "gerais") out.push({ id: "gerais|aberturaData|0", nome: "aberturaData", args: [""], inst,
      cfg: { tipo: "data", rotulo: "Data de abertura dos trabalhos", ajuda: "O dia em que o sindicante começa a apuração. Serve de data padrão das peças." } });
    if (e.id === "notificacaoPrevia") out.push({ id: "notificacaoPrevia|marcoCienciaSindicado|0", nome: "marcoCienciaSindicado", args: [""], inst,
      cfg: { tipo: "data", rotulo: "Data em que o sindicado deu ciência", ajuda: "Marco do caso: alimenta os prazos das peças seguintes." } });
    if (e.dataNoMain) out.push({ id: inst.chave + "|dataDocumento|0", nome: "dataDocumento", args: ["", "", "", ""], cfg: pergunta("dataDocumento"), inst });
    const partes = ler(modelos[e.arquivo]);
    const ocorr = {};
    for (const p of partes) {
      if (p.tipo !== "comando") continue;
      const nome = p.nome === "newcommand" ? p.args[0].replace(/^\\/, "") : p.nome;
      const occ = (ocorr[nome] = (ocorr[nome] || 0) + 1) - 1;
      if (e.id === "gerais" && nome === "omNomeHistorico") out.push({ id: ID_CABECALHO, nome: "cabecalhoLinhas", args: [""], inst,
        cfg: { tipo: "cabecalho", rotulo: "Linhas do cabeçalho", ajuda: "O cabeçalho já traz MINISTÉRIO DA DEFESA, EXÉRCITO BRASILEIRO e o nome da organização militar. Aqui você acrescenta as linhas que a sua OM usa: escalões superiores acima do nome da OM e complementos ou denominações abaixo dele. Cada linha sai centralizada e em negrito." } });
      if (e.campos && !e.campos.test(nome)) continue;
      if (e.dataNoMain && nome === "dataDocumento") continue;
      const cfg = pergunta(nome);
      if (cfg.oculto || (cfg.quando && !cfg.quando(caso))) continue;
      const args = p.nome === "newcommand" ? [p.args[1]] : p.args;
      out.push({ id: inst.chave + "|" + nome + "|" + occ, nome, args, cfg, inst, ajudaArquivo: semJargao([p.ajuda, p.dica].filter(Boolean).join(" ")) });
    }
    return out;
  }

  // Sequência de telas: decisões, depois, por peça, uma introdução e um campo por tela.
  function telas(caso, modelos) {
    const t = [];
    // Abertura: só rito, natureza e sigilo; depois o seletor de peças; as demais decisões vêm no percurso completo.
    const ABERTURA = ["rito", "sindicado", "classificacao"];
    const decisao = (d) => { if (!d.quando || d.quando(caso)) t.push({ tipo: "decisao", id: "caso|" + d.id, decisao: d }); };
    ABERTURA.forEach((id) => decisao(R.DECISOES.find((d) => d.id === id)));
    t.push({ tipo: "seletor", id: "seletor" });
    for (const d of R.DECISOES) if (!ABERTURA.includes(d.id)) decisao(d);
    for (const inst of instancias(caso)) {
      const cs = campos(inst, caso, modelos);
      t.push({ tipo: "etapa", id: "etapa|" + inst.chave, inst, quantos: cs.length });
      for (const c of cs) t.push({ tipo: "campo", id: c.id, campo: c, inst });
    }
    t.push({ tipo: "fim", id: "fim" });
    return t;
  }

  // Dado geral citado por \getX -> nome do campo da etapa "gerais".
  const CAMPO_DO_DADO = { Om: "om", SindicanteOM: "om", SindicadoOM: "om" };
  const campoDoDado = (n) => CAMPO_DO_DADO[n] || n.charAt(0).toLowerCase() + n.slice(1);

  // Campos dos dados do caso (etapa "gerais") que a peça id cita.
  function dadosDaPeca(c, id, modelos) {
    const g = instancias(c).find((i) => i.etapa.id === "gerais");
    const usados = new Set();
    for (const i of instancias(c).filter((x) => x.etapa.id === id && x.etapa.arquivo)) {
      (modelos[i.etapa.arquivo] || "").replace(/\\get([A-Za-z]+)/g, (_, n) => usados.add(campoDoDado(n)));
      // O modelo (.tex) não está no navegador: peça com modelo usa os dados gerais do caso; os do sindicado só nas processuais.
      // A classe exige, em qualquer peça de caso processual, o nome e o posto do sindicado e, em caso sigiloso, os dados do sigilo.
      if (i.etapa.modelo) ["nup", "aberturaData", "cidade"].forEach((n) => usados.add(n));   // NUP, dia/mês/ano e cidade gerais: as validações da classe os exigem em toda peça (o .tex do modelo nem sempre os cita)
      if (i.etapa.modelo && c.sindicado === "sim") ["sindicadoNome", "sindicadoPosto"].forEach((n) => usados.add(n));
      if (i.etapa.modelo && c.classificacao === "sigilosa") ["sigiloAutoridade", "sigiloFundamento", "sigiloData"].forEach((n) => usados.add(n));
      if (i.etapa.modelo) for (const n of DADOS_GERAIS) if (!/^Sindicado/.test(n) || i.etapa.natureza === "processual") usados.add(campoDoDado(n));
    }
    return g && id !== "gerais" ? campos(g, c, modelos).filter((f) => usados.has(f.nome)) : [];
  }

  // Ao gerar os arquivos, passa a feita a peça escolhida (ou, sem escolha, todas as do percurso completo, M.telas); guarda os dados do caso que cada uma usou.
  function marcarFeitas(caso, respostas, modelos) {
    const antes = JSON.stringify([caso.feitas, caso.valoresFeitos]);
    caso.feitas = caso.feitas || []; caso.valoresFeitos = caso.valoresFeitos || {};
    for (const i of instancias(caso)) {
      const id = i.etapa.id;
      if (caso.escolhida && id !== caso.escolhida) continue;   // com o seletor, só a peça escolhida
      if (!caso.feitas.includes(id)) caso.feitas.push(id);
      caso.valoresFeitos[id] = Object.fromEntries(dadosDaPeca(caso, id, modelos).map((f) => [f.id, respostas[f.id] === undefined ? "" : respostas[f.id]]));
    }
    return () => { const [f, v] = JSON.parse(antes); if (f) caso.feitas = f; else delete caso.feitas; if (v) caso.valoresFeitos = v; else delete caso.valoresFeitos; };   // desfaz se a gravação falhar
  }

  // Peças feitas que usaram um dado do caso com valor diferente do atual: [{ id, titulo, dados: [rótulos] }].
  function desatualizadas(caso, respostas, modelos) {
    const out = [];
    for (const e of R.ETAPAS) {
      const antes = (caso.valoresFeitos || {})[e.id];
      if (!antes || !(caso.feitas || []).includes(e.id)) continue;
      const dados = dadosDaPeca(caso, e.id, modelos).filter((f) => f.id in antes && antes[f.id] !== (respostas[f.id] === undefined ? "" : respostas[f.id])).map((f) => f.cfg.rotulo || f.nome);
      if (dados.length) out.push({ id: e.id, titulo: e.titulo, dados });
    }
    return out;
  }

  // Telas da peça escolhida (caso.escolhida): abertura, seletor, as decisões do caso que mudam as perguntas dela e
  // ainda estão sem resposta, o aviso de peças anteriores não feitas, os dados gerais que ela usa e faltam, e os campos dela.
  function telasDaPeca(caso, modelos, respostas) {
    respostas = respostas || {};
    const id = caso.escolhida;
    const todas = telas(caso, modelos);
    const iSel = todas.findIndex((t) => t.tipo === "seletor");
    const t = todas.slice(0, iSel + 1);
    if (!R.ETAPAS.some((e) => e.id === id)) return todas;
    const ABERTURA = ["rito", "sindicado", "classificacao"];
    const falta = (c) => dadosDaPeca(c, id, modelos).filter((f) => respostas[f.id] === undefined);
    const propria = (c) => instancias(c).filter((i) => i.etapa.id === id && (!i.etapa.repetir || i.k === (c.escolhidaK || 1)));
    const assinatura = (c) => [...falta(c), ...propria(c).flatMap((i) => campos(i, c, modelos))].map((f) => f.id).join();
    for (const d of R.DECISOES) {
      if (ABERTURA.includes(d.id) || caso[d.id] !== undefined || (d.quando && !d.quando(caso)) || !d.opcoes || d.tipo !== "escolha") continue;
      const sigs = new Set(d.opcoes.map(([v]) => assinatura({ ...caso, [d.id]: v })));
      if (sigs.size > 1) t.push({ tipo: "decisao", id: "caso|" + d.id, decisao: d });
    }
    const anteriores = [];
    for (const i of instancias(caso)) {
      if (i.etapa.id === id) break;
      if (!["gerais", "expedientes"].includes(i.etapa.id) && !(caso.feitas || []).includes(i.etapa.id) && !anteriores.includes(i.etapa.titulo)) anteriores.push(i.etapa.titulo);
    }
    if (anteriores.length) t.push({ tipo: "aviso", id: "aviso", anteriores });
    for (const c of falta(caso)) t.push({ tipo: "campo", id: c.id, campo: c, inst: c.inst });
    for (const inst of propria(caso)) {
      const cs = campos(inst, caso, modelos);
      t.push({ tipo: "etapa", id: "etapa|" + inst.chave, inst, quantos: cs.length });
      for (const c of cs) t.push({ tipo: "campo", id: c.id, campo: c, inst });
    }
    t.push({ tipo: "fim", id: "fim" });
    return t;
  }

  // Escolhe a peça do seletor; sem argumento, volta ao percurso completo (uma peça atrás da outra).
  function escolher(caso, id) {
    if (!id) {   // percurso completo: parte de ao menos uma testemunha (a pergunta "quantas" não existe mais)
      delete caso.escolhida; delete caso.escolhidaK;
      caso.testemunhas = Math.max(1, +caso.testemunhas || 0);
      return;
    }
    forcar(caso, id);
    caso.escolhida = id;
    const rep = R.ETAPAS.find((e) => e.id === id).repetir;
    if (rep) caso.escolhidaK = Math.max(1, +caso[rep] || 0);   // reabre a última; "nova peça" cria a seguinte
    else delete caso.escolhidaK;
  }

  const repetivel = (caso) => (R.ETAPAS.find((e) => e.id === caso.escolhida) || {}).repetir;
  const podeRepetir = (caso) => !!repetivel(caso);
  // "Nova peça deste tipo": cria a seguinte da peça escolhida, sem tocar nas anteriores nem herdar delas (chaves próprias por número).
  function novaPeca(caso) {
    const rep = repetivel(caso);
    if (!rep) throw new Error("A peça escolhida não se repete.");
    caso[rep] = Math.max(1, +caso[rep] || 0) + 1;
    caso.escolhidaK = caso[rep];
  }

  // Repetições vazias do fim, de cada peça que se repete: sem resposta em nenhum campo (caso.feitas é por tipo, não conta). Só vale do fim para trás.
  function vaziasDoFim(caso, respostas) {
    const r = respostas || {}, out = [], todas = instancias(caso);
    // Agrupa por contador (e.repetir): comparecimento e inquirição de testemunha dividem caso.testemunhas.
    for (const rep of new Set(R.ETAPAS.filter((x) => x.repetir).map((x) => x.repetir))) {
      const grupo = todas.filter((i) => i.etapa.repetir === rep);
      const vazia = (k) => grupo.filter((i) => i.k === k).every((i) => !Object.keys(r).some((c) => c.startsWith(i.chave + "|") && r[c] !== undefined));
      const trecho = [];
      for (let k = Math.max(0, ...grupo.map((i) => i.k)); k >= 1 && vazia(k); k--)
        trecho.unshift(...grupo.filter((i) => i.k === k).map((i, _, ir) => ({ chave: i.chave, id: i.etapa.id, k, titulo: i.titulo, repetir: rep, irmas: ir.map((x) => x.titulo) })));
      out.push(...trecho);
    }
    return out;
  }
  // Tira a última repetição, se vazia em todos os tipos do mesmo contador: diminui a contagem, apaga as respostas e solta a escolha. Não renumera.
  function cancelarPeca(caso, respostas, chave) {
    const v = vaziasDoFim(caso, respostas).find((x) => x.chave === chave);
    if (!v || vaziasDoFim(caso, respostas).some((x) => x.repetir === v.repetir && x.k > v.k)) throw new Error("Só se cancela a última repetição vazia de uma peça que se repete.");
    const ids = R.ETAPAS.filter((x) => x.repetir === v.repetir).map((x) => x.id);
    for (const c of Object.keys(respostas || {})) if (ids.some((id) => c.startsWith(id + v.k + "|"))) delete respostas[c];
    caso[v.repetir] = v.k - 1;
    if (v.k > 1) { if (ids.includes(caso.escolhida) && caso.escolhidaK === v.k) caso.escolhidaK = v.k - 1; return v; }
    caso.forcadas = (caso.forcadas || []).filter((x) => !ids.includes(x));
    if (caso.feitas) caso.feitas = caso.feitas.filter((x) => !ids.includes(x));   // sem nenhuma repetição, o tipo não tem mais o que "feita" marcar
    for (const id of ids) if (caso.valoresFeitos) delete caso.valoresFeitos[id];
    if (ids.includes(caso.escolhida)) { delete caso.escolhida; delete caso.escolhidaK; }
    return v;
  }

  // Peças por fase do rito, cada uma feita ou não; as incompatíveis com o rito e a natureza ficam em "Outras peças".
  function seletor(caso) {
    const compativel = (e) => (!e.natureza || (e.natureza === "processual") === (caso.sindicado === "sim")) && (!e.rito || e.rito === caso.rito);
    const feitas = caso.feitas || [];
    // Peças repetíveis: quantas o caso tem (a mesma conta de instancias()) e repete:true; as demais não ganham os campos.
    const item = (e) => ({ id: e.id, titulo: e.titulo, anexo: e.anexo || "", feita: feitas.includes(e.id),
      ...(e.repetir ? { repete: true, quantas: Math.max((caso.forcadas || []).includes(e.id) ? 1 : 0, +caso[e.repetir] || 0) } : {}) });
    const porId = Object.fromEntries(R.ETAPAS.map((e) => [e.id, e]));
    const grupos = R.FASES.map((f) => ({ titulo: f.titulo, pecas: f.etapas.map((id) => porId[id]).filter(compativel).map(item) }));
    const outras = R.FASES.flatMap((f) => f.etapas).map((id) => porId[id]).filter((e) => !compativel(e)).map(item);
    if (outras.length) grupos.push({ titulo: "Outras peças", pecas: outras });
    return grupos.filter((g) => g.pecas.length);
  }

  // Ids das peças assinadas, pelos nomes em assinadas/ (NN_tipo[_numero].pdf, como o atalho de montar as gera). Só lê nomes.
  function pecasAssinadas(nomes) {
    const tipos = R.ETAPAS.filter((e) => e.modelo).map((e) => ({ id: e.id, t: e.modelo.replace(/-/g, "_") })).sort((a, b) => b.t.length - a.t.length);
    const ids = new Set();
    for (const n of nomes) {
      const m = /^\d+_(.+)\.pdf$/i.exec(n), base = m && m[1].toLowerCase(), t = base && tipos.find((x) => base === x.t || base.startsWith(x.t + "_"));
      if (t) ids.add(t.id);
    }
    return [...ids];
  }

  // Põe uma peça no caso mesmo que as respostas de abertura não a incluam (sem bloquear o usuário).
  function forcar(caso, id) {
    caso.forcadas = caso.forcadas || [];
    if (!caso.forcadas.includes(id)) caso.forcadas.push(id);
  }

  // Marcador que humanizar() põe no lugar de um dado geral ainda sem resposta: \getAutoridadePosto -> "[autoridade posto]".
  const marcadorDeDado = (n) => "[" + n.replace(/([A-Z])/g, " $1").trim().toLowerCase() + "]";
  // Todo \getX usado em dados/*.tex (o teste da conferência confere que a lista não envelhece).
  const DADOS_GERAIS = ["AutoridadeFuncao", "AutoridadeNome", "AutoridadePosto", "Objeto", "Om", "Portaria", "SindicadoCPF", "SindicadoIdentidade",
    "SindicadoNome", "SindicadoOM", "SindicadoPosto", "SindicadoSU", "SindicanteNome", "SindicanteOM", "SindicantePosto"];

  // Texto que a pessoa vê para um valor com \getX (ex.: \getOm -> nome da OM informado).
  function humanizar(v, respostas) {
    const mapa = { Om: "om", SindicadoNome: "sindicadoNome", SindicadoPosto: "sindicadoPosto", SindicanteNome: "sindicanteNome",
      SindicantePosto: "sindicantePosto", AutoridadeNome: "autoridadeNome", AutoridadePosto: "autoridadePosto", Portaria: "portaria",
      SindicadoIdentidade: "sindicadoIdentidade", SindicadoCPF: "sindicadoCPF", SindicanteOM: "om", SindicadoOM: "om" };
    return v.replace(/\\get([A-Za-z]+)(\\ )?/g, (_, n, esp) => {
      const r = respostas["gerais|" + (mapa[n] || n.charAt(0).toLowerCase() + n.slice(1)) + "|0"];
      return (r !== undefined && r !== "" ? r : marcadorDeDado(n)) + (esp ? " " : "");
    }).replace(/\\,|\\ /g, " ");
  }

  // Numeração por série. O registro é derivado das respostas (que já vão no rascunho, na cópia de segurança
  // e no salvamento automático): o último número respondido de cada série, na ordem das telas. A sugestão é
  // só valor inicial; o campo continua texto livre. Na classe, número em branco usa \proximoDiex/\proximoOficio.
  const SERIES = { diex: "DIEx", oficio: "Ofício", precatoria: "Carta precatória", portaria: "Portaria", documento: "Documento" };
  // Campo do roteiro -> série. Substituição, comparecimento, remessa e prorrogação já saem como DIEx; a carta
  // precatória e a portaria têm série própria. As notificações entram em DIEx, salvo se a resposta da pergunta
  // "Para quem vai esta notificação?" (TIPO_DO_NUMERO) disser Ofício; a Notificação do Débito, sem resposta,
  // fica na série Documento. A certidão não tem número próprio (cita o do DIEx/ofício que abriu o prazo) e fica fora.
  const SERIE_DO_CAMPO = {
    diexNumero: "diex", comparecimentoSindicadoNumero: "diex", comparecimentoTestemunhaNumero: "diex", diexRemessaNumero: "diex",
    substituicaoSindicanteNumero: "diex", prorrogacaoNumero: "diex",
    notificacaoNumero: "diex", notificacaoNovoSindicadoNumero: "diex", notificacaoDiligenciasNumero: "diex",
    vistaAlegacoesNumero: "diex", notificacaoSolucaoNumero: "diex",
    oficioNumero: "oficio", cartaPrecatoriaNumero: "precatoria", portariaNumero: "portaria",
    notificacaoDebitoNumero: "documento", parcelamentoInfoNumero: "documento" };
  const TIPO_DO_NUMERO = { notificacaoNumero: "notificacaoTipo", notificacaoNovoSindicadoNumero: "notificacaoTipo", notificacaoDiligenciasNumero: "notificacaoTipo",
    vistaAlegacoesNumero: "notificacaoTipo", notificacaoSolucaoNumero: "notificacaoTipo", notificacaoDebitoNumero: "notificacaoDebitoTipo" };
  // chave: a peça do campo (inst.chave), para achar a resposta dela. Sem resposta, vale o padrão antigo.
  function serieDoCampo(nome, respostas, chave) {
    let tipo = TIPO_DO_NUMERO[nome] && respostas && respostas[chave + "|" + TIPO_DO_NUMERO[nome] + "|0"];
    // Pergunta ainda sem resposta: vale o tipo sugerido pelo canal (o mesmo que a tela mostra), exceto no débito.
    if (tipo === undefined && respostas && TIPO_DO_NUMERO[nome] === "notificacaoTipo") tipo = tipoSugerido(chave, respostas);
    return tipo === "diex" || tipo === "oficio" ? tipo : SERIE_DO_CAMPO[nome] || null;
  }
  // Sugestão da pergunta DIEx ou Ofício, pela forma de entrega: postal, e-mail e edital -> Ofício. Peças sem a
  // pergunta de entrega (vista, solução, débito) seguem a da notificação prévia ou de qualquer outra respondida.
  function tipoSugerido(chave, respostas) {
    const ids = Object.keys(respostas).filter((id) => id.endsWith("|notificacaoCanal|0"));
    const canal = respostas[chave + "|notificacaoCanal|0"] || respostas["notificacaoPrevia|notificacaoCanal|0"] || respostas[ids[0]];
    return ["ar", "email", "edital-dou"].includes(canal) ? "oficio" : "diex";
  }

  // Soma 1 ao primeiro grupo de dígitos, mantendo zeros à esquerda, prefixo e sufixo: 001 -> 002; 012/2026 -> 013/2026.
  // Sem dígitos, não há sugestão (""). Sem reinício na virada do ano.
  function proximoNumero(n) {
    const m = /^([^0-9]*)(\d+)([\s\S]*)$/.exec(String(n || ""));
    if (!m) return "";
    return m[1] + String(BigInt(m[2]) + 1n).padStart(m[2].length, "0") + m[3];
  }

  // { registro: { serie: último número }, sugestao: { idDoCampo: próximo } } para o caso.
  function numeracao(caso, respostas, modelos) {
    const registro = {}, sugestao = {};
    for (const t of telas(caso, modelos)) {
      if (t.tipo !== "campo") continue;
      if (/^notificacao(Debito)?Tipo$/.test(t.campo.nome) && respostas[t.id] === undefined) sugestao[t.id] = tipoSugerido(t.inst.chave, respostas);
      const serie = serieDoCampo(t.campo.nome, respostas, t.inst.chave);
      if (!serie) continue;
      const dado = respostas[t.id];
      let v = dado;
      if (dado === undefined) {
        const prox = proximoNumero(registro[serie]);
        if (prox) sugestao[t.id] = prox;
        v = prox || valorInicial(t.campo, respostas);
      }
      if (typeof v === "string" && v.trim()) registro[serie] = v.trim();
    }
    return { registro, sugestao };
  }

  // Valor inicial mostrado na tela. sug: numeracao(...).sugestao, para os campos de número.
  function valorInicial(c, respostas, sug) {
    if (respostas[c.id] !== undefined) return respostas[c.id];
    if (sug && sug[c.id]) return sug[c.id];
    if (c.nome === "dataDocumento" || c.args.length > 1) return "";
    const v = c.args[0];
    if (temAutomatico(v)) {
      // Trecho condicional do modelo (\SeCampoPreenchido) e linha comentada não viram texto da tela; sobrando comando, não sugere nada.
      const h = humanizar(v, respostas).replace(/\\SeCampoPreenchido\{[^{}]*\}\{(?:[^{}]|\{[^{}]*\})*\}/g, "").replace(/^\s*%\s?/gm, "").trim();
      return /\\[A-Za-z]/.test(h) ? "" : h;
    }
    if (ehMarcador(v) || /^%/.test(v.trim())) return "";
    if (c.cfg.tipo === "escolha" || c.cfg.tipo === "numero" || !c.cfg.tipo || c.cfg.tipo === "texto") return v;
    return "";
  }
  // Reaproveitamento (#74): sugere, para um campo curto ainda não respondido, a resposta mais recente do
  // mesmo comando em outra peça. Devolve { valor, origem } (origem = título da peça) ou null.
  // "Sugerido" não é "respondido": o motor nunca grava a sugestão em `respostas`; quem chama só a
  // grava se o usuário avançar com ela. Assim gerar() e o rascunho (versão 1) não mudam.
  // Fica de fora: datas, *Numero, textos longos/listas/perguntas, campos
  // de vários argumentos, dados da pessoa ouvida (testemunha) e qualquer peça repetida como origem
  // (a testemunha 2 não herda da 1, nem a juntada 2 da 1). "Mais recente" = a peça mais adiante
  // no rito (ordem das telas do caso) que já tenha resposta.
  // Marcos do caso (#90, emenda ao ADR 0008): datas que marcam o andamento. Ficam nas respostas da peça de origem
  // (nome do campo + peça) e valem como sugestão nas peças seguintes. A data da própria peça segue sempre perguntada.
  const MARCOS = [
    { id: "portaria", rotulo: "Portaria", nome: "dataDocumento", chave: /^portaria[AB]$/ },
    { id: "publicacaoBI", rotulo: "Publicação em BI", nome: "dataPublicacaoPortariaISO" },
    { id: "cienciaSindicado", rotulo: "Ciência do sindicado", nome: "marcoCienciaSindicado" },
    { id: "inquiricao", rotulo: "Inquirição", nome: "dataInquiricao" },
    { id: "encerramentoInstrucao", rotulo: "Encerramento da instrução", nome: "dataDocumento", chave: /^encerramentoInstrucao$/ },
  ];
  function marcos(caso, respostas) {
    const out = {};
    for (const id of Object.keys(respostas || {})) {
      const [chave, nome] = id.split("|"), v = respostas[id];
      const m = MARCOS.find((x) => x.nome === nome && (!x.chave || x.chave.test(chave)));
      if (m && partesData(v)) out[m.id] = v;
    }
    return MARCOS.reduce((o, m) => (out[m.id] ? { ...o, [m.id]: out[m.id] } : o), {});
  }
  const somarDias = (v, n) => { const d = new Date(v + "T12:00:00Z"); d.setUTCDate(d.getUTCDate() + n); return d.toISOString().slice(0, 10); };
  // shortcut: só fim de semana, sem feriados; trocar por calendário se o prazo exigir (ADR 0001).
  const primeiroDiaUtil = (v) => { let d = v; while ([0, 6].includes(new Date(d + "T12:00:00Z").getUTCDay())) d = somarDias(d, 1); return d; };
  // Campos sugeridos pelos marcos: o prazo da sindicância corre do primeiro dia útil do recebimento da portaria (ADR 0001).
  const DO_MARCO = {
    comparecimentoSindicadoData: (m) => m.inquiricao,
    prorrogacaoTerminoPrazoAtual: (m, r) => {
      const rec = r["gerais|dataRecebimentoPortariaISO|0"], ini = partesData(rec) ? rec : m.publicacaoBI || m.portaria;
      return ini ? somarDias(primeiroDiaUtil(ini), +r["gerais|portariaPrazoDias|0"] || 30) : "";
    },
  };
  const PESSOAL = /^(testemunha|inquiricaoTestemunha|comparecimentoTestemunha|manifestacaoDefesaInquiricao)/;
  function reaproveitar(c, respostas, caso) {
    const tipo = c.cfg.tipo || "texto";
    if (respostas[c.id] !== undefined) return null;
    if (c.nome in DO_MARCO) { const v = DO_MARCO[c.nome](marcos(caso, respostas), respostas); return v ? { valor: v, origem: "marcos do caso" } : null; }
    if (!["texto", "escolha", "hora"].includes(tipo)) return null;
    if (c.inst.etapa.id === "gerais") return null;   // dado do caso: vale o da ficha, nunca a sugestão de outra peça (#89)
    if (c.args.length > 1 || /Numero$|^notificacao(Debito)?Tipo$/.test(c.nome) || PESSOAL.test(c.nome)) return null;
    const ordem = {}, porChave = {};
    instancias(caso).forEach((i, n) => { porChave[i.chave] = i; ordem[i.chave] = n; });
    const ehEscolhaValida = (v) => tipo !== "escolha" || c.cfg.posto || (c.cfg.opcoes || []).some((o) => o[0] === v);
    let achado = null, rank = -1;
    for (const id of Object.keys(respostas)) {
      const [chave, nome] = id.split("|");
      const v = respostas[id];
      if (nome !== c.nome || chave === c.inst.chave || typeof v !== "string" || !v.trim() || !ehEscolhaValida(v)) continue;
      const origem = porChave[chave];
      if (!origem || origem.etapa.repetir || ordem[chave] < rank) continue;
      rank = ordem[chave];
      achado = { valor: v, origem: origem.titulo };
    }
    return achado;
  }
  // Comentários e valores dos arquivos de dados falam em comandos LaTeX: isso não pode aparecer na tela.
  const semJargao = (t) => (/\\[A-Za-z]|\.tex\b|\bdados\//.test(t) ? "" : t);
  function exemplo(c) {
    if (c.cfg.exemplo) return c.cfg.exemplo;
    const v = (c.args[0] || "").replace(/^\s*%\s?/gm, "").trim();
    return v && !temAutomatico(v) ? semJargao(v.slice(0, 300)) : "";
  }

  // ---------------- Texto com formatação (campos com editor) ----------------
  // Guardado como Markdown mínimo: **negrito**, *itálico*, __sublinhado__, "- " e "1. " no início da linha.
  // Barra invertida + \ * _ - . vira o próprio caractere. Árvore: [{t:"p", runs}|{t:"ul"|"ol", itens:[runs]}],
  // runs = [{s, b, i, u}]. O editor e o LaTeX saem da mesma árvore.
  function marcasEmLinha(s) {
    const toks = [];   // {tipo:"b"|"i"|"u"|"txt", v}
    let txt = "";
    const solta = () => { if (txt) { toks.push({ tipo: "txt", v: txt }); txt = ""; } };
    for (let k = 0; k < s.length; k++) {
      const c = s[k];
      if (c === "\\" && "\\*_-.".includes(s[k + 1] || " ")) { txt += s[++k]; continue; }
      if (c === "*" && s[k + 1] === "*") { solta(); toks.push({ tipo: "b", v: "**" }); k++; continue; }
      if (c === "_" && s[k + 1] === "_") { solta(); toks.push({ tipo: "u", v: "__" }); k++; continue; }
      if (c === "*") { solta(); toks.push({ tipo: "i", v: "*" }); continue; }
      txt += c;
    }
    solta();
    for (const t of ["b", "i", "u"]) {   // marca sem par vira texto
      const ms = toks.filter((x) => x.tipo === t);
      if (ms.length % 2) ms[ms.length - 1].tipo = "txt";
    }
    const runs = [], e = { b: false, i: false, u: false };
    for (const x of toks) {
      if (x.tipo !== "txt") { e[x.tipo] = !e[x.tipo]; continue; }
      const u = runs[runs.length - 1];
      if (u && u.b === e.b && u.i === e.i && u.u === e.u) u.s += x.v; else runs.push({ s: x.v, b: e.b, i: e.i, u: e.u });
    }
    return runs;
  }

  function markdownParaArvore(md, modo) {
    const linhas = String(md).replace(/\r\n?/g, "\n").trim().split("\n").map((l) => l.trim());
    if (modo === "linha") { const r = marcasEmLinha(linhas.filter(Boolean).join(" ")); return r.length ? [{ t: "p", runs: r }] : []; }
    const blocos = [];
    let par = [];
    const fechar = () => { if (par.length) blocos.push({ t: "p", runs: marcasEmLinha(par.join("\n")) }); par = []; };
    for (const l of linhas) {
      const m = /^(?:(-)|\d+\.) (.*)$/.exec(l);
      if (m) {
        fechar();
        const t = m[1] ? "ul" : "ol", u = blocos[blocos.length - 1];
        const itens = u && u.t === t && u.aberta ? u : blocos[blocos.push({ t, itens: [], aberta: true }) - 1];
        itens.itens.push(marcasEmLinha(m[2]));
      } else if (l === "") { fechar(); const u = blocos[blocos.length - 1]; if (u && u.aberta) delete u.aberta; }
      else { par.push(l); }
    }
    fechar();
    for (const b of blocos) delete b.aberta;
    return blocos;
  }

  function arvoreParaMarkdown(blocos) {
    const esc = (s) => s.replace(/[\\*_]/g, "\\$&");
    const runs = (rs) => rs.map((r) => { let t = esc(r.s); if (r.u) t = "__" + t + "__"; if (r.i) t = "*" + t + "*"; if (r.b) t = "**" + t + "**"; return t; }).join("");
    const saida = [];
    for (const b of blocos) {
      if (b.t === "p") {
        const t = runs(b.runs);
        if (t.trim()) saida.push(t.replace(/^(\s*)-( )/, "$1\\-$2").replace(/^(\s*\d+)\. /, "$1\\. "));
      } else if (b.itens.length) saida.push(b.itens.map((it, n) => (b.t === "ul" ? "- " : (n + 1) + ". ") + runs(it)).join("\n"));
    }
    return saida.join("\n\n");
  }

  const ESC_LATEX = { "\\": "\\textbackslash{}", "{": "\\{", "}": "\\}", "~": "\\textasciitilde{}", "^": "\\textasciicircum{}",
    "%": "\\%", "&": "\\&", "#": "\\#", "$": "\\$", "_": "\\_", '"': "\\textquotedbl{}", "<": "\\textless{}", ">": "\\textgreater{}", "|": "\\textbar{}" };
  const escaparTotal = (s) => s.replace(/[\\{}~^%&#$_"<>|]/g, (c) => ESC_LATEX[c]);
  const runsLatex = (rs) => rs.map((r) => { let t = escaparTotal(r.s); if (r.u) t = "\\uline{" + t + "}"; if (r.i) t = "\\textit{" + t + "}"; if (r.b) t = "\\textbf{" + t + "}"; return t; }).join("");

  // modo "bloco": parágrafos e listas; "linha": uma frase só, sem lista.
  // pontoFinal: se o texto visível não terminar em . ; ! ?, o ponto entra dentro do último trecho (e da marca).
  function markdownParaLatex(md, modo, pontoFinal) {
    const blocos = markdownParaArvore(md, modo);
    if (pontoFinal && blocos.length) {
      const u = blocos[blocos.length - 1], rs = u.t === "p" ? u.runs : u.itens[u.itens.length - 1], r = rs[rs.length - 1];
      if (r && !/[.;!?]$/.test(r.s)) r.s += ".";
    }
    const partes = blocos.map((b) => b.t === "p" ? runsLatex(b.runs)
      : "\\begin{" + (b.t === "ul" ? "itemize" : "enumerate") + "}\n" + b.itens.map((it) => "\\item{} " + runsLatex(it)).join("\n") + "\n\\end{" + (b.t === "ul" ? "itemize" : "enumerate") + "}");
    const s = partes.join("\n\n");
    return /\n/.test(s) ? "%\n" + s + "\n" : s;
  }

  // Valor digitado -> argumento LaTeX, conforme o tipo.
  function formatar(c, valor) {
    const tipo = c.cfg.tipo || "texto";
    const linhas = () => String(valor).split("\n").map((l) => l.trim()).filter(Boolean);
    switch (tipo) {
      case "data": { const d = partesData(valor); return d ? dataExtenso(d) : escapar(valor); }
      case "iso": { const d = partesData(valor); return d ? d.ano + pad(d.mes) + pad(d.dia) : valor; }
      case "hora": return horaTexto(valor);
      case "escolha": return valor;
      case "lista": {
        const itens = linhas().map((l) => "  \\item " + escapar(l)).join("\n");
        if (!itens) return "";
        return /begin\{enumerate\}/.test(c.args[0]) ? "%\n  \\begin{enumerate}[label=\\alph*)]\n" + itens + "\n  \\end{enumerate}\n" : "%\n" + itens + "\n";
      }
      case "perguntas": {
        const ps = linhas().map((l) => { const [q, ...r] = l.split("=>"); return "\\PergRespAberta{" + escapar(q.trim()) + "}{" + escapar(r.join("=>").trim()) + "}"; });
        return ps.length ? "%\n" + ps.join("\n") + "\n" : "";
      }
      case "longo": {
        if (c.cfg.editor) {
          const s = markdownParaLatex(valor, c.cfg.editor, c.cfg.fraseSeguida);
          return c.cfg.fraseSeguida && s ? s + " " : s;
        }
        let s = escapar(String(valor).trim());
        if (c.cfg.fraseSeguida && s && !/[.;!?]$/.test(s)) s += ".";   // o modelo emenda o texto seguinte
        if (c.cfg.fraseSeguida && s) s += " ";
        return s.includes("\n") ? "%\n" + s + "\n" : s;
      }
      default: return escapar(String(valor).replace(/\s*\n\s*/g, " ").trim());
    }
  }

  // Aplica respostas e valores derivados ao modelo de um arquivo.
  function preencher(texto, chaves, caso, respostas, inst) {
    const partes = ler(texto);
    const ocorr = {};
    const r = (nome, occ) => { for (const ch of chaves) { const v = respostas[ch + "|" + nome + "|" + (occ || 0)]; if (v !== undefined) return v; } };
    const abertura = partesData(respostas["gerais|aberturaData|0"]);
    let inicio = null, fim = null;
    for (const p of partes) {
      if (p.tipo !== "comando") continue;
      const nome = p.nome === "newcommand" ? p.args[0].replace(/^\\/, "") : p.nome;
      const occ = (ocorr[nome] = (ocorr[nome] || 0) + 1) - 1;
      const cfg = pergunta(nome);
      const definir = (v) => { if (p.nome === "newcommand") p.args[1] = v; else p.args[0] = v; };
      // Derivados
      if (nome === "dataDocumento" || nome === "chaveCronologica") {
        const d = partesData(r("dataDocumento", 0));
        if (!d) { if (nome === "dataDocumento" && ehMarcador(p.args.join(" "))) p.args = ["", "", "", ""]; continue; }
        if (nome === "dataDocumento") p.args = [String(d.dia), MESES[d.mes - 1], d.ano, escapar(respostas["gerais|cidade|0"] || "")];
        else p.args = [d.ano + pad(d.mes) + pad(d.dia)];
        continue;
      }
      if (/DataAta$/.test(nome)) { p.args = [""]; continue; }
      if (/^(juntadaNumero|despachoNumero|inquiricaoTestemunhaNumero|designacaoEscrivaoNumero)$/.test(nome)) { p.args = [String(inst ? inst.k : 1)]; continue; }
      if (nome === "ritoSindicancia") { p.args = [caso.rito || "ordinario"]; continue; }
      if (nome === "naturezaSindicancia") { p.args = [caso.sindicado === "sim" ? "processual" : "investigatoria"]; continue; }
      if (nome === "partePrincipalSindicancia") { p.args = [caso.sindicado === "sim" ? "sindicado" : "nenhuma"]; continue; }
      if (nome === "classificacaoSindicancia") { p.args = [caso.classificacao || "ostensiva"]; continue; }
      if (nome === "danoErario") { p.args = [caso.dano === "sim" ? "sim" : "nao"]; continue; }
      if (abertura && nome === "dia") { p.args = [pad(abertura.dia)]; continue; }
      if (abertura && nome === "mes") { p.args = [MESES[abertura.mes - 1]]; continue; }
      if (abertura && nome === "ano") { p.args = [abertura.ano]; continue; }
      if (nome === "horaInicioInquiricao") inicio = r(nome, occ);
      if (nome === "horaFimInquiricao") fim = r(nome, occ);
      if (nome === "inquiricaoHorarioMinutos" && minutos(inicio) && minutos(fim)) { p.args = [minutos(inicio), minutos(fim)]; continue; }
      // Cabeçalho: com a resposta nova, os três campos antigos saem vazios; sem ela, valem os antigos.
      if (/^om(Superior|Complemento|NomeHistorico)$/.test(nome) && (respostas[ID_CABECALHO] || r(nome, occ) === undefined)) { definir(""); continue; }
      // Respostas
      const v = r(nome, occ);
      const campo = { cfg, args: p.nome === "newcommand" ? [p.args[1]] : p.args };
      if (v !== undefined && typeof v === "object") { p.args = p.args.map((a, i) => (v[i] !== undefined ? escapar(v[i]) : a)); continue; }
      if (v !== undefined) {
        const atual = campo.args[0];
        if (temAutomatico(atual) && v === humanizar(atual, respostas)) continue;   // manteve o automático
        definir(v === "" ? "" : formatar(campo, v));
        continue;
      }
      if (!cfg.oculto && p.args.length === 1 && ehMarcador(p.args[0]) && !temAutomatico(p.args[0])) definir("");
    }
    const novo = chaves.includes("gerais") && respostas[ID_CABECALHO];
    if (novo) {
      const l = linhasCabecalho(respostas), i = partes.findIndex((p) => p.tipo === "comando" && p.nome === "omNomeHistorico");
      const cmds = [...l.acima.map((x) => "\\linhaCabecalhoAcima{" + escaparLinha(x) + "}"), ...l.abaixo.map((x) => "\\linhaCabecalhoAbaixo{" + escaparLinha(x) + "}")];
      if (i >= 0 && cmds.length) partes.splice(i + 1, 0, { tipo: "texto", valor: "\n" + cmds.join("\n") });
    }
    return gravar(partes);
  }

  // Peça que entra no main.pdf: com uma peça escolhida, as já feitas mais a escolhida (os dados vêm das respostas guardadas); sem escolha, todas.
  const entra = (caso, e) => !caso.escolhida || e.id === caso.escolhida || (caso.feitas || []).includes(e.id);

  // Todos os arquivos do caso: dados/*.tex preenchidos e main.tex.
  function gerar(caso, respostas, modelos) {
    const insts = instancias(caso);
    const arquivos = new Map();
    const porArquivo = new Map();
    for (const inst of insts) {
      if (!porArquivo.has(inst.arquivo)) porArquivo.set(inst.arquivo, []);
      porArquivo.get(inst.arquivo).push(inst);
    }
    for (const [arquivo, lista] of porArquivo) {
      arquivos.set(arquivo, preencher(modelos[lista[0].etapa.arquivo], lista.map((i) => i.chave), caso, respostas, lista[0]));
    }
    const m = [];
    m.push("% ============================================================",
      "% MAIN DA SINDICÂNCIA, gerado pelo assistente (ferramentas/assistente.html)",
      "% As peças estão na ordem do rito. Para não gerar uma peça, comente as linhas dela com %.",
      "% Para gerar o PDF, dê dois cliques no atalho de compilação do pacote.",
      "% ============================================================", "",
      "\\documentclass{sindicancia}", "\\input{dados/dados-sindicancia.tex}", "\\InputIfFileExists{dados/controle-expedientes.tex}{}{}");
    if (caso.dano === "sim") m.push("\\input{dados/dados-dano-erario.tex}");
    m.push("", "\\begin{document}");
    for (const inst of insts) {
      const e = inst.etapa;
      if (!e.modelo || !entra(caso, e)) continue;
      m.push("", "% " + inst.titulo + (e.anexo ? " (Anexo " + e.anexo + ")" : ""));
      if (e.dataNoMain) {
        const d = partesData(respostas[inst.chave + "|dataDocumento|0"]);
        if (d) m.push("\\dataDocumento{" + d.dia + "}{" + MESES[d.mes - 1] + "}{" + d.ano + "}{" + escapar(respostas["gerais|cidade|0"] || "") + "}",
          "\\chaveCronologica{" + d.ano + pad(d.mes) + pad(d.dia) + "}");
      } else m.push("\\input{dados/" + inst.arquivo + "}");
      m.push("\\GerarDocumento{" + e.modelo + "}");
    }
    m.push("", "\\end{document}", "");
    const saida = [{ nome: "main.tex", texto: m.join("\n") }];
    for (const [nome, texto] of arquivos) saida.push({ nome: "dados/" + nome, texto });
    return saida;
  }

  // Posto na tela <-> texto gravado (que é o impresso). "" = civil; o que não coincide com uma opção (caso antigo) abre como "outro".
  const POSTOS = R.OPCOES_POSTO.map((o) => o[0]).filter((v) => v !== "civil" && v !== "outro");
  const postoDaTela = (opcao, texto) => (opcao === "civil" ? "" : opcao === "outro" ? String(texto || "").trim() : opcao);
  const postoParaTela = (v) => (v === undefined ? { opcao: undefined, texto: "" } : v === "" ? { opcao: "civil", texto: "" } : POSTOS.includes(v) ? { opcao: v, texto: "" } : { opcao: "outro", texto: v });

  const VERSAO = "3.2.1";   // gravada no arquivo do caso
  const api = { VERSAO, marcadorDeDado, DADOS_GERAIS, SERIES, serieDoCampo, proximoNumero, numeracao, instancias, entra, campos, telas, telasDaPeca, podeRepetir, novaPeca, vaziasDoFim, cancelarPeca, marcarFeitas, desatualizadas, escolher, seletor, pecasAssinadas, forcar, valorInicial, postoDaTela, postoParaTela, reaproveitar, MARCOS, marcos, exemplo, humanizar, formatar, gerar, markdownParaLatex, markdownParaArvore, arvoreParaMarkdown, ehMarcador, MESES, linhasCabecalho, previaCabecalho, escaparLinha, ID_CABECALHO };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.AssistenteMotor = api;
})(this);
