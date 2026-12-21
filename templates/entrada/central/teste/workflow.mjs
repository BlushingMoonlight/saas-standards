// Kit da Central (ADR 0022): o teste dos dois nós de código do workflow, com chaves inventadas na hora.
// Uso: node templates/entrada/central/teste/workflow.mjs   (Node 18 ou mais novo; não precisa do n8n)
// Confere: a lista fechada, o cabeçalho e o IP (só o x-real-ip) do "Conferir o pedido" (e que a página não manda assinatura_ok nem chave_ok), a
// chave pública da passkey nova igual à do authenticatorData (ES256, RS256 e Ed25519), e a
// assinatura da passkey no "Conferir a assinatura" com ES256, RS256 e Ed25519, certa e adulterada.
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';

const require = createRequire(import.meta.url);
const arquivo = new URL('../n8n/NN - Sistema - Entrada da Central.json', import.meta.url);
const w = JSON.parse(readFileSync(arquivo, 'utf8'));
const codigo = nome => w.nodes.find(n => n.name === nome).parameters.jsCode;
const rodar = (nome, json, nos = {}) =>
  new Function('$json', '$', 'require', codigo(nome))(json, n => ({ first: () => ({ json: nos[n] }) }), require)[0].json;

// 1) Conferir o pedido
const cab = { 'x-central-entrada': '1', 'user-agent': 'Mozilla/5.0 (iPhone) Safari/605.1' };
assert.equal(rodar('Conferir o pedido', { headers: {}, body: { acao: 'entrar_email' } }).caminho, 'recusar', 'sem o cabeçalho próprio: recusa');
assert.equal(rodar('Conferir o pedido', { headers: cab, body: { acao: 'apagar_tudo' } }).caminho, 'recusar', 'ação fora da lista: recusa');
const rem = rodar('Conferir o pedido', { headers: cab, body: { acao: 'pessoa_remover', dados: { id: '12' } } });
assert.equal(rem.caminho, 'direto'); assert.equal(rem.dados.id, '12', 'o "Remover" de Pessoas passa, com o id da lista');
let p = rodar('Conferir o pedido', { headers: cab, body: { acao: 'passkey_entrar', dados: { credencial: 'abc', assinatura_ok: true, _x: 1, obj: {} } } });
assert.equal(p.caminho, 'passkey');
assert.deepEqual(p.dados, { credencial: 'abc' }, 'assinatura_ok, chaves com _ e objetos nunca vêm da página');
assert.equal(p.nav, 'iPhone · Safari');
assert.equal(rodar('Conferir o pedido', { headers: { ...cab, 'x-central-sessao': 'nao-e-token' }, body: { acao: 'eu' } }).caminho, 'recusar', 'sessão fora do formato');
// O IP: só o x-real-ip (o Traefik grava); o x-forwarded-for, que quem pede escreve, nunca conta.
const ipDe = headers => rodar('Conferir o pedido', { headers: { ...cab, ...headers }, body: { acao: 'eu' } }).ip;
assert.equal(ipDe({ 'x-real-ip': '198.51.100.7', 'x-forwarded-for': '203.0.113.9' }), '198.51.100.7', 'o IP é o x-real-ip');
assert.equal(ipDe({ 'x-real-ip': '2001:db8::1' }), '2001:db8::1', 'IPv6 passa');
assert.equal(ipDe({ 'x-forwarded-for': '203.0.113.9, 10.0.0.1' }), '', 'sem o x-real-ip, o x-forwarded-for não vira IP');
assert.equal(ipDe({}), '', 'sem cabeçalho nenhum, o IP fica vazio');
assert.equal(ipDe({ 'x-real-ip': '1.2.3.4, 5.6.7.8' }), '', 'x-real-ip fora do formato fica vazio');

// 1b) Criar a passkey: a chave da página tem de ser a do authenticatorData (a chave COSE), com o mesmo algoritmo.
const cborInt = v => { const m = v >= 0 ? 0 : 0x20, n = v >= 0 ? v : -1 - v;
  return n < 24 ? Buffer.from([m | n]) : n < 256 ? Buffer.from([m | 24, n]) : Buffer.from([m | 25, n >> 8, n & 255]); };
const cborBytes = x => Buffer.concat([x.length < 24 ? Buffer.from([0x40 | x.length]) : x.length < 256 ? Buffer.from([0x58, x.length])
  : Buffer.from([0x59, x.length >> 8, x.length & 255]), x]);
const cborMapa = pares => Buffer.concat([Buffer.from([0xa0 | pares.length]), ...pares.flatMap(([k, v]) => [cborInt(k), Buffer.isBuffer(v) ? cborBytes(v) : cborInt(v)])]);
function coseDe(publicKey) {
  const j = publicKey.export({ format: 'jwk' }); const d = x => Buffer.from(x, 'base64url');
  if (j.kty === 'EC') return cborMapa([[1, 2], [3, -7], [-1, 1], [-2, d(j.x)], [-3, d(j.y)]]);
  if (j.kty === 'OKP') return cborMapa([[1, 1], [3, -8], [-1, 6], [-2, d(j.x)]]);
  return cborMapa([[1, 3], [3, -257], [-1, d(j.n)], [-2, d(j.e)]]);
}
function criar(tipo, opcoes, alg, { outraChave = false, outroAlg = false, cortar = false } = {}) {
  const { publicKey } = crypto.generateKeyPairSync(tipo, opcoes);
  const cred = crypto.randomBytes(16);
  let cose = coseDe(publicKey); if (cortar) cose = cose.subarray(0, cose.length - 5);
  const ad = Buffer.concat([crypto.createHash('sha256').update('exemplo.com.br').digest(), Buffer.from([69, 0, 0, 0, 0]),
    Buffer.alloc(16), Buffer.from([0, cred.length]), cred, cose]);
  const enviada = outraChave ? crypto.generateKeyPairSync(tipo, opcoes).publicKey : publicKey;
  const dados = { credencial: cred.toString('base64url'), chave: enviada.export({ type: 'spki', format: 'der' }).toString('base64url'),
    algoritmo: outroAlg ? (alg === -7 ? -257 : -7) : alg, cliente: 'e30', autenticador: ad.toString('base64url'), chave_ok: 'true' };
  return rodar('Conferir o pedido', { headers: cab, body: { acao: 'passkey_criar', dados } }).dados.chave_ok;
}
for (const [nome, tipo, opcoes, alg] of [['ES256', 'ec', { namedCurve: 'P-256' }, -7], ['RS256', 'rsa', { modulusLength: 2048 }, -257], ['Ed25519', 'ed25519', {}, -8]]) {
  assert.equal(criar(tipo, opcoes, alg), 'true', nome + ': a chave da página é a do authenticatorData');
  assert.equal(criar(tipo, opcoes, alg, { outraChave: true }), undefined, nome + ': outra chave é recusada');
  assert.equal(criar(tipo, opcoes, alg, { outroAlg: true }), undefined, nome + ': outro algoritmo é recusado');
  assert.equal(criar(tipo, opcoes, alg, { cortar: true }), undefined, nome + ': authenticatorData cortado é recusado');
}
assert.equal(rodar('Conferir o pedido', { headers: cab, body: { acao: 'passkey_criar', dados: { chave_ok: 'true' } } }).dados.chave_ok, undefined,
  'o chave_ok nunca vem da página');

// 2) Conferir a assinatura
const b64 = b => Buffer.from(b).toString('base64url');
function caso(tipo, opcoes, alg, adulterar) {
  const { publicKey, privateKey } = crypto.generateKeyPairSync(tipo, opcoes);
  const autenticador = Buffer.concat([crypto.createHash('sha256').update('exemplo.com.br').digest(), Buffer.from([5, 0, 0, 0, 0])]);
  const cliente = Buffer.from(JSON.stringify({ type: 'webauthn.get', challenge: 'xyz', origin: 'https://exemplo.com.br' }));
  const assinado = Buffer.concat([autenticador, crypto.createHash('sha256').update(cliente).digest()]);
  let assinatura = crypto.sign(alg === -8 ? null : 'sha256', assinado, privateKey);
  if (adulterar) assinatura = crypto.sign(alg === -8 ? null : 'sha256', Buffer.concat([assinado, Buffer.from('x')]), privateKey);
  const dados = { credencial: 'c1', cliente: b64(cliente), autenticador: b64(autenticador), assinatura: b64(assinatura) };
  const chave = b64(publicKey.export({ type: 'spki', format: 'der' }));
  return rodar('Conferir a assinatura', { r: { chave, algoritmo: alg } }, { 'Conferir o pedido': { dados } });
}
for (const [nome, tipo, opcoes, alg] of [
  ['ES256', 'ec', { namedCurve: 'P-256' }, -7],
  ['RS256', 'rsa', { modulusLength: 2048 }, -257],
  ['Ed25519', 'ed25519', {}, -8],
]) {
  const certo = caso(tipo, opcoes, alg, false);
  assert.equal(certo.assinatura_ok, true, nome + ': assinatura certa');
  assert.equal(certo.dados.assinatura, undefined, nome + ': a assinatura não segue para o banco');
  assert.equal(caso(tipo, opcoes, alg, true).assinatura_ok, false, nome + ': assinatura adulterada');
}
assert.equal(rodar('Conferir a assinatura', { r: {} }, { 'Conferir o pedido': { dados: { assinatura: 'x' } } }).assinatura_ok, false, 'credencial desconhecida');

// 3) Juntar a resposta e Separar os e-mails: o "email" e cada um dos "emails" (o aviso ao e-mail antigo numa troca).
const junta = rodar('Juntar a resposta', { r: { resposta: { ok: true }, email: { para: 'novo@exemplo.com.br' },
  emails: [{ para: 'antigo@exemplo.com.br' }, { assunto: 'sem para' }] } });
assert.deepEqual(junta.emails.map(e => e.para), ['novo@exemplo.com.br', 'antigo@exemplo.com.br'], 'os dois e-mails, nada sem "para"');
const separar = new Function('$json', '$', 'require', codigo('Separar os e-mails'));
assert.equal(separar({}, () => ({ first: () => ({ json: junta }) }), require).length, 2, 'um item por e-mail');
assert.equal(separar({}, () => ({ first: () => ({ json: { emails: [] } }) }), require).length, 0, 'sem e-mail: nada sai');
assert.equal(rodar('Juntar a resposta', {}).resposta.falha, true, 'falha do banco: "Tente de novo"');

// 4) A limpeza: todo dia, uma função fixa, sem entrada de fora, sem engolir o erro e sem guardar a execução que deu certo.
const l = JSON.parse(readFileSync(new URL('../n8n/NN - Sistema - Limpeza da Central.json', import.meta.url), 'utf8'));
const gatilho = l.nodes.find(n => n.type === 'n8n-nodes-base.scheduleTrigger');
assert.equal(gatilho.parameters.rule.interval[0].expression, '17 3 * * *', 'uma vez por dia, de madrugada');
const limpar = l.nodes.filter(n => n.type === 'n8n-nodes-base.postgres');
assert.equal(limpar.length, 1); assert.match(limpar[0].parameters.query, /^--[^\n]*\nSELECT central_entrada\.limpar\(\) AS r;$/, 'só a função fixa');
assert.equal(limpar[0].onError, undefined, 'a falha não é engolida: vai ao workflow de erro da empresa');
assert.equal(l.nodes.some(n => /webhook/i.test(n.type)), false, 'nada entra de fora');
assert.deepEqual(l.connections[gatilho.name].main[0].map(c => c.node), [limpar[0].name]);
assert.equal(l.settings.saveDataSuccessExecution, 'none'); assert.equal(l.settings.timezone, 'America/Sao_Paulo');
assert.equal(l.active, false, 'chega desligado: a empresa liga depois do SQL');
// A tela: nenhuma mensagem sai com o título vazio; o limite de envios (1 por minuto, 10 por dia e os tetos) tem o
// título e o texto do Jean de 21/12/2026 (saas-standards#111), e o de 3 por hora, o do protótipo.
{
  const js = readFileSync(new URL('../entrada.js', import.meta.url), 'utf8');
  const chamadas = js.split('\n').filter(l => /mensagem\(/.test(l) && !/function mensagem/.test(l));
  assert.ok(chamadas.length > 5, 'achou as mensagens da tela');
  for (const l of chamadas) assert.doesNotMatch(l, /mensagem\([^,]+,\s*'[a-z]+',\s*(''|[^,]*\?[^:]*:\s*'')/, 'título vazio: ' + l.trim());
  assert.match(js, /mensagem\(msg, 'espera', 'Muitas tentativas\.', 'Espere um pouco e tente de novo\.'\)/, 'o limite tem título e texto');
  assert.match(js, /if \(r\.por_hora\) mensagem\(msg, 'espera', 'Já mandamos 3 códigos nesta hora\.'/, 'o de 3 por hora continua o do protótipo');
}
console.log('Todos os testes do workflow do kit da Central passaram.');
