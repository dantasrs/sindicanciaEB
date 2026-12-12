// Salvamento do caso no navegador (localStorage) e no arquivo do caso (que o usuário baixa e abre). Sem DOM: testável em Node.
// O formato é o mesmo nos dois: { versao: 1, caso, respostas, tela }. Nada sai do computador.
(function (global) {
  "use strict";
  const CHAVE = "sindicanciaEB.assistente.rascunho";

  // "motor" (opcional): versão do assistente que gravou o arquivo do caso; o salvamento do navegador não precisa dela.
  const serializar = (estado, indentar, motor) =>
    JSON.stringify({ versao: 1, motor, caso: estado.caso, respostas: estado.respostas, tela: estado.tela }, null, indentar);

  // Texto do caso.json: o mesmo formato do arquivo do caso, mais a versão do motor que gravou a pasta.
  const textoCaso = (estado, motor, versaoMotor) => JSON.stringify({ ...JSON.parse(serializar(estado, 0, motor)), versaoMotor }, null, 1);

  // Devolve { caso, respostas, tela } ou null se o texto não for um rascunho do assistente.
  function restaurar(texto) {
    try {
      const r = JSON.parse(texto);
      if (!r || r.versao !== 1 || typeof r.caso !== "object" || r.caso === null) return null;
      const respostas = r.respostas && typeof r.respostas === "object" ? r.respostas : {};
      return Object.assign({ caso: r.caso, respostas, tela: r.tela }, typeof r.motor === "string" ? { motor: r.motor } : {});
    } catch { return null; }
  }

  // O navegador pode negar o acesso (privacidade, política, arquivo local): nunca lança, devolve ok:false.
  function guardar(armazem, estado) {
    try { armazem.setItem(CHAVE, serializar(estado)); return true; } catch { return false; }
  }
  function carregar(armazem) {
    try { const t = armazem.getItem(CHAVE); return t === null ? null : restaurar(t); } catch { return null; }
  }
  function apagar(armazem) {
    try { armazem.removeItem(CHAVE); return true; } catch { return false; }
  }

  const api = { CHAVE, serializar, textoCaso, restaurar, guardar, carregar, apagar };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.AssistenteArmazenamento = api;
})(this);
