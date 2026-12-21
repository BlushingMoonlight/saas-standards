// Kit do painel (ADR 0022): o teste dos dois nós de código do workflow, com chaves inventadas na hora.
// Uso: node templates/entrada/painel/teste/workflow.mjs   (Node 18 ou mais novo; não precisa do n8n)
// Confere: a lista fechada, o cabeçalho e o IP (só o x-real-ip) do "Conferir o pedido" (e que a página não manda assinatura_ok), e a
// assinatura da passkey no "Conferir a assinatura" com ES256, RS256 e Ed25519, certa e adulterada.
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';

const require = createRequire(import.meta.url);
const arquivo = new URL('../n8n/NN - Sistema - Entrada do painel.json', import.meta.url);
const w = JSON.parse(readFileSync(arquivo, 'utf8'));
const codigo = nome => w.nodes.find(n => n.name === nome).parameters.jsCode;
const rodar = (nome, json, nos = {}) =>
  new Function('$json', '$', 'require', codigo(nome))(json, n => ({ first: () => ({ json: nos[n] }) }), require)[0].json;

// 1) Conferir o pedido
const cab = { 'x-painel-entrada': '1', 'user-agent': 'Mozilla/5.0 (iPhone) Safari/605.1' };
assert.equal(rodar('Conferir o pedido', { headers: {}, body: { acao: 'entrar_email' } }).caminho, 'recusar', 'sem o cabeçalho próprio: recusa');
assert.equal(rodar('Conferir o pedido', { headers: cab, body: { acao: 'apagar_tudo' } }).caminho, 'recusar', 'ação fora da lista: recusa');
assert.equal(rodar('Conferir o pedido', { headers: cab, body: { acao: 'recuperar' } }).caminho, 'recusar', 'o painel não tem a recuperação da Central');
const conta = rodar('Conferir o pedido', { headers: cab, body: { acao: 'conta_pedir', dados: { nome: 'Ana', aceite: true } } });
assert.equal(conta.caminho, 'direto'); assert.equal(conta.dados.aceite, true, 'o aceite (verdadeiro ou falso) passa');
const termos = rodar('Conferir o pedido', { headers: { ...cab, 'x-painel-sessao': 'a'.repeat(64) }, body: { acao: 'aceitar_termos', dados: { aceite: true } } });
assert.equal(termos.caminho, 'direto', 'o aceite dos Termos do convidado passa (#113)'); assert.equal(termos.dados.aceite, true);
let p = rodar('Conferir o pedido', { headers: cab, body: { acao: 'passkey_entrar', dados: { credencial: 'abc', assinatura_ok: true, _x: 1, obj: {} } } });
assert.equal(p.caminho, 'passkey');
assert.deepEqual(p.dados, { credencial: 'abc' }, 'assinatura_ok, chaves com _ e objetos nunca vêm da página');
assert.equal(p.nav, 'iPhone · Safari');
const rem = rodar('Conferir o pedido', { headers: cab, body: { acao: 'pessoa_remover', dados: { id: 'p12' } } });
assert.equal(rem.caminho, 'direto'); assert.equal(rem.dados.id, 'p12', 'o "Remover" de Pessoas passa, com o id da lista');
assert.equal(rodar('Conferir o pedido', { headers: { ...cab, 'x-painel-sessao': 'nao-e-token' }, body: { acao: 'eu' } }).caminho, 'recusar', 'sessão fora do formato');
// O IP: só o x-real-ip (o Traefik grava); o x-forwarded-for, que quem pede escreve, nunca conta.
const ipDe = headers => rodar('Conferir o pedido', { headers: { ...cab, ...headers }, body: { acao: 'eu' } }).ip;
assert.equal(ipDe({ 'x-real-ip': '198.51.100.7', 'x-forwarded-for': '203.0.113.9' }), '198.51.100.7', 'o IP é o x-real-ip');
assert.equal(ipDe({ 'x-real-ip': '2001:db8::1' }), '2001:db8::1', 'IPv6 passa');
assert.equal(ipDe({ 'x-forwarded-for': '203.0.113.9, 10.0.0.1' }), '', 'sem o x-real-ip, o x-forwarded-for não vira IP');
assert.equal(ipDe({}), '', 'sem cabeçalho nenhum, o IP fica vazio');
assert.equal(ipDe({ 'x-real-ip': '1.2.3.4, 5.6.7.8' }), '', 'x-real-ip fora do formato fica vazio');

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

// 4) A Maria: o lead só sai com a config ligada no banco; o nó "Avisar a Maria" nasce desligado e sem endereço.
const lead = rodar('Juntar a resposta', { r: { resposta: { ok: true }, maria: { email: 'ana@exemplo.com.br' } } });
const sepMaria = new Function('$json', '$', 'require', codigo('Separar o lead da Maria'));
assert.equal(sepMaria({}, () => ({ first: () => ({ json: lead }) }), require).length, 1, 'com o lead: um item');
assert.equal(sepMaria({}, () => ({ first: () => ({ json: junta }) }), require).length, 0, 'sem o lead: nada');
const avisar = w.nodes.find(n => n.name === 'Avisar a Maria (desligado)');
assert.equal(avisar.disabled, true, 'nasce desligado'); assert.equal(avisar.parameters.url, '', 'sem endereço');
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
// A tela "Antes de entrar" (o aceite do convidado, #113): existe, tem a marca obrigatória e o JavaScript a usa.
{
  const html = readFileSync(new URL('../index.html', import.meta.url), 'utf8');
  const js = readFileSync(new URL('../entrada.js', import.meta.url), 'utf8');
  assert.match(html, /data-tela="termos"[\s\S]*id="t-aceite" required[\s\S]*Aceitar e entrar/, 'a tela dos Termos');
  assert.match(js, /pedido\('aceitar_termos'/, 'o JavaScript manda o aceite');
  assert.match(js, /if \(eu\.aceitar_termos\) return termosTela/, 'o aceite vem antes de abrir o painel');
}
console.log('Todos os testes do workflow do kit do painel passaram.');
