// Autoteste do salvamento no navegador: node tests/armazenamento.test.js
const assert = require("assert");
const A = require("../ferramentas/assistente-armazenamento.js");

const memoria = () => { const d = {}; return { setItem: (k, v) => { d[k] = String(v); }, getItem: (k) => (k in d ? d[k] : null), removeItem: (k) => { delete d[k]; } }; };
const estado = { caso: { perfil: "saj", testemunhas: 2 }, respostas: { "a#1": "Ação \"x\" \\ % & ç", b: { 0: "1", 1: "2" } }, tela: "campo:3" };

// ida e volta preserva tudo, inclusive acentos e caracteres especiais
const m = memoria();
assert.strictEqual(A.guardar(m, estado), true);
assert.deepStrictEqual(A.carregar(m), estado);

// o texto da cópia de segurança e o do navegador são o mesmo formato, e a versão continua 1
assert.strictEqual(JSON.parse(A.serializar(estado, 1)).versao, 1);
assert.deepStrictEqual(A.restaurar(A.serializar(estado, 1)), estado);

// vazio, lixo e formato de outra versão não restauram
assert.strictEqual(A.carregar(memoria()), null);
for (const ruim of ["", "não é json", "null", '{"versao":2,"caso":{}}', '{"versao":1,"caso":null}', '{"versao":1}']) assert.strictEqual(A.restaurar(ruim), null, ruim);
assert.deepStrictEqual(A.restaurar('{"versao":1,"caso":{}}'), { caso: {}, respostas: {}, tela: undefined });

// apagar remove tudo
A.apagar(m);
assert.strictEqual(A.carregar(m), null);

// navegador que nega o acesso: não lança
const negado = { setItem() { throw new Error("SecurityError"); }, getItem() { throw new Error("SecurityError"); }, removeItem() { throw new Error("SecurityError"); } };
assert.strictEqual(A.guardar(negado, estado), false);
assert.strictEqual(A.carregar(negado), null);
assert.strictEqual(A.apagar(negado), false);
console.log("armazenamento: ok");
