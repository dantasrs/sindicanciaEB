// CHANGELOG em duas camadas e extração do texto do release (histórico fictício).
const assert = require('assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { spawnSync } = require('child_process');

const raiz = path.join(__dirname, '..');
const script = path.join(raiz, 'ferramentas', 'notas-da-versao.sh');
const extrair = (versao, arquivo) => spawnSync('bash', [script, versao, arquivo], { encoding: 'utf8' });

// 1. O CHANGELOG real: de 3.0.0 em diante, "O que mudou para você" antes de "Detalhe técnico".
const real = fs.readFileSync(path.join(raiz, 'CHANGELOG.md'), 'utf8');
const secoes = real.split(/^## /m).slice(1);
const posteriores = secoes.filter((s) => {
  const [maior] = s.match(/^\d+\.\d+\.\d+/) || [];
  return maior && parseInt(maior, 10) >= 3;
});
assert(posteriores.length >= 2, 'esperava ao menos a 3.0.0 e a 3.1.0');
for (const s of posteriores) {
  const titulo = s.split('\n')[0];
  assert(/^\d+\.\d+\.\d+ - \d{4}-\d{2}-\d{2}$/.test(titulo), `título fora do formato: ${titulo}`);
  const a = s.indexOf('\n### O que mudou para você\n');
  const b = s.indexOf('\n### Detalhe técnico\n');
  assert(a >= 0 && b > a, `${titulo}: faltam as duas camadas, nessa ordem`);
  const simples = s.slice(a, b);
  assert(!/LaTeX|\.tex|JSON|Markdown|compilar|\.json|`/i.test(simples), `${titulo}: jargão na camada simples`);
}

// 2. Extração, com histórico fictício.
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'chg-'));
const ficticio = path.join(dir, 'CHANGELOG.md');
fs.writeFileSync(ficticio, [
  '# Histórico de versões', '',
  '## 2.0.0 - 2026-02-02', '', '### O que mudou para você', '', 'Coisa B.', '',
  '### Detalhe técnico', '', 'Técnico B.', '',
  '## 1.0.0 - 2026-01-01', '', 'Última versão do arquivo.', '',
  '## 0.1.0 - 2025-12-01', '',
].join('\n'));

let r = extrair('v2.0.0', ficticio);
assert.strictEqual(r.status, 0, r.stderr);
assert(r.stdout.includes('Coisa B.') && r.stdout.includes('Técnico B.'), 'seção completa');
assert(!r.stdout.includes('Última versão') && !/^## /m.test(r.stdout), 'só a seção pedida, sem o título');

r = extrair('1.0.0', ficticio); // sem o "v", e no fim do arquivo
assert.strictEqual(r.status, 0, r.stderr);
assert.strictEqual(r.stdout.trim(), 'Última versão do arquivo.');

r = extrair('v2.0', ficticio); // 2.0 não pode casar com 2.0.0
assert.notStrictEqual(r.status, 0);

r = extrair('v9.9.9', ficticio);
assert.notStrictEqual(r.status, 0);
assert.strictEqual(r.stdout, '');
assert(/9\.9\.9/.test(r.stderr), 'o erro cita a versão');

r = extrair('v0.1.0', ficticio); // seção vazia
assert.notStrictEqual(r.status, 0);
assert(/vazia/.test(r.stderr));

// 3. O CHANGELOG real tem seção para a versão mais recente.
r = extrair(`v${secoes[0].match(/^\d+\.\d+\.\d+/)[0]}`, path.join(raiz, 'CHANGELOG.md'));
assert.strictEqual(r.status, 0, r.stderr);

fs.rmSync(dir, { recursive: true });
console.log('changelog.test.js: ok');
