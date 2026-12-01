#!/usr/bin/env node
// figma_ler.mjs — lê telas do Figma pela API REST (não pelo MCP) e grava as imagens e a estrutura.
// Para quem: as sessões do Claude Code de cada projeto, na etapa "Figma → código" (ADR 0004).
// Por quê: no plano Starter o MCP do Figma só deixa poucas leituras por mês; a API REST, com o assento
// Full, deixa 10 leituras por minuto. A escrita pelo MCP (desenhar) não tem esse limite.
//
// Como rodar:
//   FIGMA_TOKEN=... node scripts/figma_ler.mjs <link do Figma ou fileKey> [nodeId ...] [--pasta saida] [--escala 2]
//   Sem nodeId: lista as páginas e as telas (frames) do arquivo, com o id de cada uma.
//   Com nodeId: grava <pasta>/<id>.png (a captura) e <pasta>/<id>.json (a estrutura: textos, tamanhos, cores).
// O FIGMA_TOKEN é um token pessoal do Figma, só leitura de arquivo (file_content:read), guardado nas
// variáveis do ambiente do Claude Code. Nunca vai para o repositório.

import { mkdir, writeFile } from 'node:fs/promises';

const token = process.env.FIGMA_TOKEN;
if (!token) { console.error('Falta a variável FIGMA_TOKEN.'); process.exit(1); }

const args = process.argv.slice(2);
const opc = (nome, padrao) => { const i = args.indexOf(nome); if (i < 0) return padrao; const v = args[i + 1]; args.splice(i, 2); return v; };
const pasta = opc('--pasta', 'figma');
const escala = opc('--escala', '2');
let [alvo, ...ids] = args;
if (!alvo) { console.error('Uso: node scripts/figma_ler.mjs <link ou fileKey> [nodeId ...]'); process.exit(1); }

// Aceita o link inteiro: figma.com/design/<key>/...?node-id=1-2 (ou /branch/<key>/)
let fileKey = alvo;
const m = alvo.match(/figma\.com\/(?:design|file|proto)\/([^/?#]+)(?:\/branch\/([^/?#]+))?/);
if (m) {
  fileKey = m[2] || m[1];
  const n = alvo.match(/node-id=([^&#]+)/);
  if (n) ids.unshift(decodeURIComponent(n[1]));
}
ids = ids.map((id) => id.replace(/-/g, ':'));

async function api(caminho) {
  for (let tentativa = 1; tentativa <= 3; tentativa++) {
    const r = await fetch(`https://api.figma.com/v1${caminho}`, { headers: { 'X-Figma-Token': token } });
    if (r.status === 429) {
      const espera = Number(r.headers.get('retry-after') || 60);
      if (espera > 120) throw new Error(`Limite do Figma: espere ${Math.round(espera / 60)} min (tipo ${r.headers.get('x-figma-rate-limit-type')}).`);
      await new Promise((ok) => setTimeout(ok, espera * 1000));
      continue;
    }
    if (!r.ok) throw new Error(`Figma ${r.status}: ${await r.text()}`);
    return r.json();
  }
  throw new Error('Limite do Figma: três tentativas sem resposta.');
}

if (ids.length === 0) {
  const arq = await api(`/files/${fileKey}?depth=2`);
  console.log(`Arquivo: ${arq.name}`);
  for (const pagina of arq.document.children) {
    console.log(`\nPágina "${pagina.name}" (${pagina.id})`);
    for (const t of pagina.children || []) console.log(`  ${t.id}  ${t.type}  ${t.name}`);
  }
  process.exit(0);
}

await mkdir(pasta, { recursive: true });
const lista = ids.join(',');
const [nos, imgs] = await Promise.all([
  api(`/files/${fileKey}/nodes?ids=${encodeURIComponent(lista)}`),
  api(`/images/${fileKey}?ids=${encodeURIComponent(lista)}&format=png&scale=${escala}`),
]);
for (const id of ids) {
  const nome = id.replace(/[:;]/g, '-');
  await writeFile(`${pasta}/${nome}.json`, JSON.stringify(nos.nodes[id]?.document ?? null, null, 2));
  const url = imgs.images?.[id];
  if (url) {
    const png = await fetch(url);
    await writeFile(`${pasta}/${nome}.png`, Buffer.from(await png.arrayBuffer()));
    console.log(`${id}: ${pasta}/${nome}.png e .json`);
  } else console.log(`${id}: sem imagem (o Figma não renderizou)`);
}
