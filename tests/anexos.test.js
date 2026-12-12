// Autoteste dos PDFs anexados às juntadas: node tests/anexos.test.js
const assert = require("assert");
const A = require("../ferramentas/anexos.js");
const { criarZip } = require("../ferramentas/zip.js");

const pdf = (name) => ({ name, bytes: new Uint8Array([0x25, 0x50, 0x44, 0x46, 0x2d, 0xff, 0x00, 0x80]) });
assert.strictEqual(A.nomeNoZip(3), "documentos/docjuntada3.pdf");
assert.strictEqual(A.problema(pdf("Ofício final.PDF")), "");
assert.ok(A.problema({ name: "foto.png", bytes: new Uint8Array([1, 2, 3, 4, 5]) }).includes("não é um PDF"));
assert.ok(A.problema({ name: "falso.pdf", bytes: new TextEncoder().encode("<html>") }).includes("não parece ser um PDF"));
assert.ok(A.problema({ name: "vazio.pdf", bytes: new Uint8Array() }));

const base = [{ nome: "main.tex", texto: "x" }];
// Todo PDF anexado é gravado, sem depender de quantas juntadas o percurso completo perguntou (peça escolhida pelo seletor).
const saida = A.incluir(base, { 1: pdf("a.pdf"), 2: pdf("b.pdf") });
assert.deepStrictEqual(saida.map((a) => a.nome), ["main.tex", "documentos/docjuntada1.pdf", "documentos/docjuntada2.pdf"]);
assert.deepStrictEqual(A.incluir(base, { 1: pdf("a.pdf") }).map((a) => a.nome), ["main.tex", "documentos/docjuntada1.pdf"]);
assert.strictEqual(base.length, 1, "não altera a lista original");

// O zip guarda os bytes do PDF sem alterá-los (inclusive os que não são UTF-8 válido).
const zip = Buffer.from(criarZip(saida));
assert.ok(zip.includes(Buffer.from(saida[1].bytes)), "bytes do PDF intactos no .zip");
assert.ok(zip.includes(Buffer.from("documentos/docjuntada2.pdf")));
// Juntadas sem PDF: só as que entram nas peças geradas, sem olhar caso.juntadas.
const gerados = [1, 2, 3].map((k) => ({ nome: "dados/dados-anexo-e-l-juntada" + k + ".tex", texto: "" })).concat(base);
assert.deepStrictEqual(A.semPdf(gerados, { 2: pdf("b.pdf") }), [1, 3]);
assert.deepStrictEqual(A.semPdf(gerados, { 1: pdf("a.pdf"), 2: pdf("b.pdf"), 3: pdf("c.pdf") }), []);
assert.deepStrictEqual(A.semPdf(base, {}), [], "sem peça de juntada, nada a avisar");
console.log("anexos: ok");
