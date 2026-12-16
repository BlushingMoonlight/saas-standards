// Kit da Central (ADR 0022): o teste dos dois nós de código do workflow, com chaves inventadas na hora.
// Uso: node templates/entrada/central/teste/workflow.mjs   (Node 18 ou mais novo; não precisa do n8n)
// Confere: a lista fechada e o cabeçalho do "Conferir o pedido" (e que a página não manda assinatura_ok), e a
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
console.log('Todos os testes do workflow do kit da Central passaram.');
