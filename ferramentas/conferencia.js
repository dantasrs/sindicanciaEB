// Conferência antes de gerar: campos obrigatórios vazios, datas fora da ordem do rito e números repetidos.
// Sem DOM: roda no navegador e no Node (tests/conferencia.test.js). Prazos e aplicabilidade ficam na classe.
(function (global) {
  "use strict";
  const req = typeof require === "function";
  const M = req ? require("./assistente-motor.js") : global.AssistenteMotor;

  // Campos que algum modelo exige (\CampoObrigatorio em modelos/*.tex); o teste confere que a lista não envelhece.
  const OBRIGATORIOS = new Set(["cidade", "debitoEnquadramento", "debitoSintese", "matrizConduta", "matrizIrregularidade", "matrizNexo",
    "notificacaoDebitoNarrativa", "notificacaoDebitoNumero", "nup", "objeto", "om", "portaria", "responsavelEnderecoResidencial",
    "responsavelIdentidade", "sindicadoCPF", "sindicadoIdentidade", "sindicadoNome", "sindicadoPosto", "sindicanteNome", "sindicantePosto",
    "solucaoDanoConclusao", "dataDocumento"]);

  // Ponto de extensão (ticket #76): qual série de numeração um campo de número integra. Padrão: o mesmo rótulo.
  // Devolve null para campo que não é número de documento.
  function serieDoCampo(c) {
    return /Numero$/.test(c.nome) && c.cfg.rotulo ? c.cfg.rotulo : null;
  }

  const rotuloDe = (c) => c.cfg.rotulo || c.nome.replace(/([A-Z])/g, " $1").toLowerCase();
  const textoDe = (v) => (v && typeof v === "object" ? Object.values(v).join(" ") : v === undefined || v === null ? "" : String(v)).trim();
  const dataBr = (iso) => iso.split("-").reverse().join("/");

  // Regra do #82: só conta o marcador exato que o assistente gera para dado geral sem resposta
  // ("[objeto]", "[autoridade posto]"...). Colchete do usuário ("[sic]", "[1]", "[Sindicante]", "[INSERIR ...]") não conta.
  const MARCADORES = M.DADOS_GERAIS.map((n) => M.marcadorDeDado(n));
  const temMarcador = (v) => MARCADORES.filter((m) => v.includes(m));

  // Devolve [{ pecaId, peca, tipo: "vazio"|"data"|"numero"|"colchetes", campoId, rotulo, texto }] na ordem do rito.
  function conferir(caso, respostas, modelos, opcoes) {
    const serie = (opcoes && opcoes.serieDoCampo) || serieDoCampo;
    const itens = [], series = new Map();
    let maior = null;
    for (const t of M.telas(caso, modelos)) {
      if (t.tipo !== "campo" || (t.inst.etapa.modelo && !M.entra(caso, t.inst.etapa))) continue;   // só as peças que vão para o main.pdf
      const c = t.campo, peca = t.inst.titulo + (t.inst.etapa.anexo ? " (Anexo " + t.inst.etapa.anexo + ")" : "");
      const base = { pecaId: t.inst.chave, peca, campoId: c.id, rotulo: rotuloDe(c) };
      const valor = textoDe(respostas[c.id] !== undefined ? respostas[c.id] : M.valorInicial(c, respostas));
      if (!valor && OBRIGATORIOS.has(c.nome)) itens.push({ ...base, tipo: "vazio", texto: "Campo obrigatório sem resposta." });
      if (!valor) continue;
      const pend = temMarcador(valor);
      if (pend.length) itens.push({ ...base, tipo: "colchetes", texto: "O texto ainda tem " + pend.join(", ") + ", que não foi preenchido e sairia assim no PDF. Preencha os dados gerais ou troque essa parte pelo texto certo." });
      if (c.nome === "dataDocumento" && /^\d{4}-\d{2}-\d{2}$/.test(valor)) {
        if (maior && valor < maior.valor) itens.push({ ...base, tipo: "data", texto: "Data " + dataBr(valor) + " é anterior à de \"" + maior.peca + "\" (" + dataBr(maior.valor) + "). As peças seguem a ordem do rito." });
        else maior = { valor, peca };
      }
      const s = respostas[c.id] !== undefined && serie(c, respostas);   // só o que a pessoa digitou: o valor de exemplo do modelo se repete
      if (s) {
        const k = s + "|" + valor.toLowerCase();
        if (!series.has(k)) series.set(k, []);
        series.get(k).push(base);
      }
    }
    for (const lista of series.values()) {
      if (lista.length < 2) continue;
      for (const b of lista) {
        const outras = lista.filter((x) => x !== b).map((x) => x.peca).join(", ");
        itens.push({ ...b, tipo: "numero", texto: "Este número já foi usado em: " + outras + "." });
      }
    }
    return itens;
  }

  const api = { conferir, temMarcador, serieDoCampo, OBRIGATORIOS };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.Conferencia = api;
})(this);
