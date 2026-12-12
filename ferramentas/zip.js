// ZIP mínimo (método "store", sem compressão) para o assistente baixar vários arquivos de uma vez.
(function (global) {
  "use strict";
  const TABELA = (() => {
    const t = new Uint32Array(256);
    for (let n = 0; n < 256; n++) {
      let c = n;
      for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
      t[n] = c >>> 0;
    }
    return t;
  })();
  function crc32(bytes) {
    let c = 0xffffffff;
    for (let i = 0; i < bytes.length; i++) c = TABELA[(c ^ bytes[i]) & 0xff] ^ (c >>> 8);
    return (c ^ 0xffffffff) >>> 0;
  }

  // arquivos: [{nome: "dados/x.tex", texto: "..."} ou {nome, bytes: Uint8Array}] -> Uint8Array do .zip
  // Permissões Unix em modo (padrão 0o100644; 0o100755 executável; 0o40755 para pasta "x/"): o macOS e o Linux respeitam ao extrair.
  function criarZip(arquivos, data = new Date()) {
    const enc = new TextEncoder();
    const hora = (data.getHours() << 11) | (data.getMinutes() << 5) | (data.getSeconds() >> 1);
    const dia = ((data.getFullYear() - 1980) << 9) | ((data.getMonth() + 1) << 5) | data.getDate();
    const locais = [], centrais = [];
    let deslocamento = 0;
    for (const a of arquivos) {
      const nome = enc.encode(a.nome), dados = a.bytes || enc.encode(a.texto || ""), crc = crc32(dados);
      const loc = new DataView(new ArrayBuffer(30));
      loc.setUint32(0, 0x04034b50, true); loc.setUint16(4, 20, true); loc.setUint16(6, 0x0800, true);
      loc.setUint16(10, hora, true); loc.setUint16(12, dia, true); loc.setUint32(14, crc, true);
      loc.setUint32(18, dados.length, true); loc.setUint32(22, dados.length, true); loc.setUint16(26, nome.length, true);
      const cen = new DataView(new ArrayBuffer(46));
      cen.setUint32(0, 0x02014b50, true); cen.setUint16(4, 20, true); cen.setUint16(6, 20, true); cen.setUint16(8, 0x0800, true);
      cen.setUint16(12, hora, true); cen.setUint16(14, dia, true); cen.setUint32(16, crc, true);
      cen.setUint32(20, dados.length, true); cen.setUint32(24, dados.length, true); cen.setUint16(28, nome.length, true);
      cen.setUint16(4, (3 << 8) | 20, true); cen.setUint32(38, ((a.modo || 0o100644) << 16) >>> 0, true);
      cen.setUint32(42, deslocamento, true);
      locais.push(new Uint8Array(loc.buffer), nome, dados);
      centrais.push(new Uint8Array(cen.buffer), nome);
      deslocamento += 30 + nome.length + dados.length;
    }
    const tamCentral = centrais.reduce((s, b) => s + b.length, 0);
    const fim = new DataView(new ArrayBuffer(22));
    fim.setUint32(0, 0x06054b50, true); fim.setUint16(8, arquivos.length, true); fim.setUint16(10, arquivos.length, true);
    fim.setUint32(12, tamCentral, true); fim.setUint32(16, deslocamento, true);
    const partes = [...locais, ...centrais, new Uint8Array(fim.buffer)];
    const saida = new Uint8Array(partes.reduce((s, b) => s + b.length, 0));
    let i = 0;
    for (const p of partes) { saida.set(p, i); i += p.length; }
    return saida;
  }

  const api = { criarZip, crc32 };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else global.ZipSimples = api;
})(this);
