// Kit do painel (ADR 0022): a entrada dos clientes e dos usuários (passkey oferecida, código no e-mail, "lembrar este
// aparelho" e "Criar conta", que grava o lead no primeiro passo). As telas e os textos são os do protótipo aprovado em
// 15/12/2026; a regra mora no banco (painel_entrada) e o workflow "NN - Sistema - Entrada do painel" só chama as funções
// dele. O irmão é o kit da Central (templates/entrada/central/): o que é igual veio de lá.
// A sessão fica só nesta aba (sessionStorage); a lembrança do aparelho, no localStorage (o banco guarda só o resumo).
'use strict';

// ===== TROQUE: o endereço do webhook do n8n da empresa (o mesmo domínio do connect-src no index.html) =====
const ENDERECO = 'https://n8n.exemplo.com.br/webhook/painel-entrada';

(() => {
  const SESSAO = 'painel_sessao';
  const LEMBRANCA = 'painel_lembranca';
  const $ = (s, el = document) => el.querySelector(s);
  const $$ = (s, el = document) => [...el.querySelectorAll(s)];
  const ANDROID = /Android/i.test(navigator.userAgent);
  const APARELHO = /iPad/.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1) ? 'iPad'
    : /iPhone/.test(navigator.userAgent) ? 'iPhone' : ANDROID ? 'Android' : '';
  const FACE = ANDROID ? 'a digital' : 'o Face ID';
  const Face = ANDROID ? 'A digital' : 'O Face ID';
  const AGORA_NAO = 'painel_agora_nao';   // "Agora não" no Ativar o Face ID: não pergunta de novo neste aparelho por 30 dias
  const COM_APARELHO = ['passkey_desafio', 'entrar_email', 'entrar_codigo'];
  const estado = { email: '', desafio: '', reenviarEm: 0, timer: 0, conditional: null, aparelhos: 0, antigas: [], depoisTermos: null, modo: 'entrar', conta: null, perdi: false, eu: null, meu: '' };

  // ---------- conversa com o n8n
  async function pedido(acao, dados = {}) {
    try {
      const cab = { 'Content-Type': 'application/json', 'x-painel-entrada': '1' };
      const s = sessionStorage.getItem(SESSAO);
      if (s) cab['x-painel-sessao'] = s;
      if (APARELHO) cab['x-painel-aparelho'] = APARELHO;
      // O aparelho lembrado tem o seu próprio limite de erros: quem erra de fora não o trava (o banco confere a lembrança).
      const l = localStorage.getItem(LEMBRANCA);
      if (l && COM_APARELHO.includes(acao) && !dados.lembranca) dados = { ...dados, lembranca: l };
      const r = await fetch(ENDERECO, { method: 'POST', headers: cab, body: JSON.stringify({ acao, dados }), cache: 'no-store', credentials: 'omit' });
      const j = await r.json();
      if (j && j.lembranca) guardarLembranca(j.lembranca);
      if (j && j.sair) { sairLocal(!!j.esquecer); }
      return j || { ok: false, falha: true };
    } catch (e) {
      return { ok: false, falha: true };
    }
  }
  function guardarLembranca(l) {
    localStorage.setItem(LEMBRANCA, l);
    pedido('lembranca_usada', { lembranca: l });
  }
  function sairLocal(esquecer) {
    sessionStorage.removeItem(SESSAO);
    if (esquecer) localStorage.removeItem(LEMBRANCA);
    mostrar('entrar');
  }

  // ---------- base64url
  const b64 = buf => btoa(String.fromCharCode(...new Uint8Array(buf))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  const deB64 = s => Uint8Array.from(atob(s.replace(/-/g, '+').replace(/_/g, '/') + '==='.slice((s.length + 3) % 4)), c => c.charCodeAt(0));

  // ---------- telas
  function mostrar(tela, sub) {
    $$('[data-tela]').forEach(el => { el.hidden = el.dataset.tela !== tela; });
    $$('[data-janela]').forEach(el => { el.hidden = true; });
    if (tela === 'dentro') {
      $$('[data-sub]').forEach(el => { el.hidden = el.dataset.sub !== (sub || 'conteudo'); });
      $('#menu-conta').hidden = true;
      $('[data-acao="menu"]').setAttribute('aria-expanded', 'false');
    }
    if (tela === 'entrar') iniciarSugestao();
    else pararSugestao();
    const foco = $(`[data-tela="${tela}"] .entrada:not([disabled])`);
    if (foco && tela !== 'entrar') foco.focus();
  }
  // Mensagem no padrão do protótipo: a marca do estado em palavra, o título em negrito e o resto.
  function mensagem(el, tipo, titulo, texto) {
    const marca = { erro: 'Erro', espera: 'Espera', ok: 'Pronto' }[tipo];
    el.className = 'mensagem mensagem--' + tipo;
    el.replaceChildren();
    const m = document.createElement('span'); m.className = 'marca-estado'; m.textContent = marca;
    const t = document.createElement('span');
    const s = document.createElement('strong'); s.textContent = titulo;
    t.append(s, texto);
    el.append(m, t);
    el.hidden = false;
  }
  const falha = el => mensagem(el, 'erro', 'Não deu certo agora.', 'Tente de novo.');
  function aplicarFace() {
    $$('[data-face]').forEach(el => { el.textContent = FACE; });
    $$('[data-apple]').forEach(el => { el.hidden = ANDROID; });
  }

  // ---------- a passkey (WebAuthn)
  async function usarPasskey(r, extra = {}, mediation) {
    const opcoes = { publicKey: { challenge: deB64(r.desafio), rpId: r.rp_id, userVerification: 'required', timeout: 60000,
      allowCredentials: (r.chaves || []).map(id => ({ type: 'public-key', id: deB64(id) })) } };
    if (mediation) { estado.conditional = new AbortController(); opcoes.mediation = mediation; opcoes.signal = estado.conditional.signal; }
    const c = await navigator.credentials.get(opcoes);
    const resp = c.response;
    return pedido('passkey_entrar', { credencial: c.id, cliente: b64(resp.clientDataJSON), autenticador: b64(resp.authenticatorData),
      assinatura: b64(resp.signature), usuario: resp.userHandle ? b64(resp.userHandle) : '', lembranca: localStorage.getItem(LEMBRANCA) || '', ...extra });
  }
  // A passkey sugerida pelo teclado na tela Entrar (o preenchimento automático).
  async function iniciarSugestao() {
    pararSugestao();
    if (!window.PublicKeyCredential || !PublicKeyCredential.isConditionalMediationAvailable) return;
    if (!(await PublicKeyCredential.isConditionalMediationAvailable())) return;
    const r = await pedido('passkey_desafio');
    if (!r.ok || $('[data-tela="entrar"]').hidden) return;
    try {
      const e = await usarPasskey(r, {}, 'conditional');
      if (e.ok && e.sessao) return entrou(e.sessao);
      mensagem($('[data-tela="entrar"] [data-msg]'), 'erro', `${Face} não confirmou.`, 'Tente de novo ou entre pelo código no e-mail.');
    } catch (err) { /* a pessoa não escolheu a chave: segue pelo e-mail */ }
  }
  function pararSugestao() {
    if (estado.conditional) { estado.conditional.abort(); estado.conditional = null; }
  }
  // Confirmar o Face ID de novo (ação perigosa: remover uma chave, trocar o e-mail). A empresa usa no que só o dono faz.
  async function confirmarFaceId() {
    const r = await pedido('reconfirmar_desafio');
    if (!r.ok) return false;
    try { return (await usarPasskey(r)).ok === true; } catch (e) { return false; }
  }

  // ---------- abrir a página: o aparelho lembrado abre direto (0 toques)
  async function abrir() {
    aplicarFace();
    if (sessionStorage.getItem(SESSAO)) {
      const r = await pedido('eu');
      if (r.ok) return dentro(r);
    }
    const l = localStorage.getItem(LEMBRANCA);
    if (!l) return mostrar('entrar');
    mostrar('lembrado');
    const r = await pedido('retomar', { lembranca: l });
    if (r.ok && r.sessao) return entrou(r.sessao);
    if (r.esquecer) localStorage.removeItem(LEMBRANCA);
    mostrar('entrar');
    if (r.esquecer) mensagem($('[data-tela="entrar"] [data-msg]'), 'erro', 'Este aparelho foi esquecido.', 'Passaram 30 dias sem uso, ou ele saiu por "Sair de todos". Entre de novo.');
  }
  async function entrou(sessao) {
    sessionStorage.setItem(SESSAO, sessao);
    const r = await pedido('eu');
    if (r.ok) return dentro(r);
    mostrar('entrar');
  }

  // ---------- Entrar e Código
  async function mandarCodigo() {
    const tela = $('[data-tela="codigo"]');
    const r = estado.modo === 'conta' ? await pedido('conta_pedir', estado.conta) : await pedido('entrar_email', { email: estado.email });
    if (r.ok) {
      estado.desafio = r.desafio;
      estado.reenviarEm = Date.now() + 60000;
      codigoTela('enviado', r);
    } else if (r.bloqueado) {
      codigoTela('bloqueado', r);
    } else if (r.limite) {
      codigoTela('limite', r);
    } else if (estado.modo === 'conta') {
      mostrar('criar');
      const msg = $('[data-tela="criar"] [data-msg]');
      if (r.nome_invalido) mensagem(msg, 'erro', 'Falta o seu nome.', '');
      else if (r.email_invalido) mensagem(msg, 'erro', 'E-mail inválido.', 'Confira o endereço.');
      else if (r.whatsapp_invalido) mensagem(msg, 'erro', 'WhatsApp inválido.', 'Use o DDD e o número.');
      else if (r.aceite_falta) mensagem(msg, 'erro', 'Falta o aceite.', 'Marque que leu e aceita os Termos e a Política.');
      else falha(msg);
    } else if (!r.email_invalido) {
      mostrar('entrar'); falha($('[data-tela="entrar"] [data-msg]'));
    }
    return tela;
  }
  function codigoTela(caso, r = {}) {
    const tela = $('[data-tela="codigo"]');
    const msg = $('[data-msg]', tela); const campo = $('#e-codigo'); const principal = $('[data-principal]', tela);
    const reenviar = $('[data-acao="reenviar"]', tela); const outro = $('[data-acao="outro-email"]', tela);
    if (r.email_mascarado) $('[data-email]', tela).textContent = r.email_mascarado;
    msg.hidden = true; campo.disabled = false; campo.classList.remove('entrada--erro'); campo.removeAttribute('aria-invalid');
    principal.disabled = false; principal.removeAttribute('aria-busy'); principal.textContent = 'Entrar'; principal.dataset.modo = 'entrar';
    $('[data-intro]', tela).hidden = false; $('[data-vale]', tela).hidden = false; $('[data-conferindo]', tela).hidden = true;
    reenviar.hidden = false; outro.hidden = false;
    clearInterval(estado.timer);
    if (caso === 'enviado') { campo.value = ''; contarReenvio(); }
    if (caso === 'errado') {
      $('[data-vale]', tela).hidden = true;
      campo.classList.add('entrada--erro'); campo.setAttribute('aria-invalid', 'true');
      mensagem(msg, 'erro', 'Código errado.', `Confira o e-mail. Restam ${r.restam} tentativa${r.restam === 1 ? '' : 's'}.`);
      liberarReenvio();
    }
    if (caso === 'vencido') {
      $('[data-intro]', tela).hidden = true;
      mensagem(msg, 'erro', 'Este código venceu.', 'Ele vale 10 minutos e só uma vez. Peça outro.');
      campo.value = ''; campo.disabled = true;
      principal.textContent = 'Mandar outro código'; principal.dataset.modo = 'reenviar';
      reenviar.hidden = true;
    }
    if (caso === 'bloqueado') {
      $('[data-intro]', tela).hidden = true;
      mensagem(msg, 'espera', 'Muitas tentativas.', `Por segurança, a entrada por código está parada por 15 minutos. Tente de novo às ${r.ate_hora}.`);
      campo.value = ''; campo.disabled = true;
      principal.disabled = true; principal.textContent = `Entrar (às ${r.ate_hora})`;
      reenviar.hidden = true; outro.hidden = true;
    }
    if (caso === 'limite') {
      $('[data-vale]', tela).hidden = true;
      // O de 3 por hora tem o texto do protótipo; os outros (1 por minuto, 10 por dia e os tetos por e-mail e por IP),
      // o do Jean de 21/12/2026 (saas-standards#111). A hora de pedir de novo fica no "Mandar outro código às …".
      if (r.por_hora) mensagem(msg, 'espera', 'Já mandamos 3 códigos nesta hora.', `Use o último que chegou ou peça outro às ${r.ate_hora}.`);
      else mensagem(msg, 'espera', 'Muitas tentativas.', 'Espere um pouco e tente de novo.');
      reenviar.setAttribute('aria-disabled', 'true'); reenviar.textContent = `Mandar outro código às ${r.ate_hora}`;
      outro.hidden = true;
    }
    if (caso === 'conferindo') {
      $('[data-intro]', tela).hidden = true; $('[data-conferindo]', tela).hidden = false;
      campo.disabled = true; principal.disabled = true; principal.setAttribute('aria-busy', 'true');
      principal.replaceChildren(Object.assign(document.createElement('span'), { className: 'carregando' }), ' Entrando…');
      principal.firstChild.setAttribute('aria-hidden', 'true');
      reenviar.hidden = true; outro.hidden = true;
    }
    if (caso === 'enviado' || $('[data-tela="codigo"]').hidden) mostrar('codigo');
  }
  // "Mandar outro código" só depois de 60 segundos (o banco também confere).
  function contarReenvio() {
    const b = $('[data-tela="codigo"] [data-acao="reenviar"]');
    const passo = () => {
      const falta = Math.ceil((estado.reenviarEm - Date.now()) / 1000);
      if (falta <= 0) { clearInterval(estado.timer); return liberarReenvio(); }
      b.setAttribute('aria-disabled', 'true');
      b.textContent = `Mandar outro código em ${Math.floor(falta / 60)}:${String(falta % 60).padStart(2, '0')}`;
    };
    passo(); estado.timer = setInterval(passo, 1000);
  }
  function liberarReenvio() {
    const b = $('[data-tela="codigo"] [data-acao="reenviar"]');
    if (Date.now() < estado.reenviarEm) return contarReenvio();
    b.removeAttribute('aria-disabled'); b.textContent = 'Mandar outro código';
  }
  async function entrarCodigo() {
    const codigo = $('#e-codigo').value.replace(/\D/g, '');
    if (codigo.length !== 6) return $('#e-codigo').focus();
    codigoTela('conferindo');
    const r = await pedido(estado.modo === 'conta' ? 'conta_confirmar' : 'entrar_codigo', { desafio: estado.desafio, codigo });
    if (r.ok && r.sessao) {
      sessionStorage.setItem(SESSAO, r.sessao);
      // O convidado (e quem retomou o "Criar conta" com versões novas) aceita os Termos antes de tudo, até do Face ID.
      const eu = await pedido('eu');
      if (eu.ok && eu.aceitar_termos) return termosTela(oferecerFaceId);
      return oferecerFaceId();
    }
    if (r.bloqueado) return codigoTela('bloqueado', r);
    if (r.errado && !r.vencido) { codigoTela('errado', r); $('#e-codigo').value = codigo; return; }
    if (r.vencido || r.errado) return codigoTela('vencido', r);
    codigoTela('enviado'); falha($('[data-tela="codigo"] [data-msg]'));
  }

  // ---------- Ativar o Face ID (oferecido; "Agora não" é permitido)
  async function oferecerFaceId() {
    const nao = Number(localStorage.getItem(AGORA_NAO) || 0);
    const pode = window.PublicKeyCredential && PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable
      && await PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable().catch(() => false);
    if (!pode || (!estado.perdi && Date.now() - nao < 30 * 86400000)) return entrou(sessionStorage.getItem(SESSAO));
    ativarTela();
  }
  function ativarTela(caso) {
    const tela = $('[data-tela="ativar"]'); const msg = $('[data-msg]', tela); const b = $('[data-acao="ativar"]', tela);
    msg.hidden = true; $$('[data-intro]', tela).forEach(el => { el.hidden = false; }); $$('[data-apple]', tela).forEach(el => { el.hidden = ANDROID; });
    b.dataset.modo = 'ativar'; b.replaceChildren('Ativar ', Object.assign(document.createElement('span'), { textContent: FACE }));
    if (caso === 'cancelado') {
      $$('[data-intro]', tela).forEach(el => { el.hidden = true; });
      mensagem(msg, 'erro', 'A chave não foi criada.', `${Face} foi cancelado. Você pode tentar de novo ou seguir sem.`);
      b.textContent = 'Tentar de novo';
    }
    if (caso === 'prazo') {
      $$('[data-intro]', tela).forEach(el => { el.hidden = true; });
      mensagem(msg, 'espera', 'Passaram 5 minutos desde a entrada.', 'Por segurança, a chave só é criada logo depois de entrar. Siga sem ela; da próxima vez que entrar pelo código, a tela oferece de novo.');
      b.textContent = 'Seguir sem a chave'; b.dataset.modo = 'seguir';
    }
    mostrar('ativar');
  }
  async function ativar() {
    const r = await pedido('passkey_opcoes');
    if (r.prazo) return ativarTela('prazo');
    if (!r.ok) return ativarTela('cancelado');
    let c;
    try {
      c = await navigator.credentials.create({ publicKey: {
        challenge: deB64(r.desafio), rp: { id: r.rp_id, name: r.rp_nome },
        user: { id: deB64(r.usuario), name: r.email, displayName: r.email },
        pubKeyCredParams: [{ type: 'public-key', alg: -7 }, { type: 'public-key', alg: -8 }, { type: 'public-key', alg: -257 }],
        authenticatorSelection: { residentKey: 'required', requireResidentKey: true, userVerification: 'required' },
        attestation: 'none', timeout: 120000,
        excludeCredentials: (r.excluir || []).map(id => ({ type: 'public-key', id: deB64(id) })) } });
    } catch (e) { return ativarTela('cancelado'); }
    const resp = c.response;
    const chave = resp.getPublicKey && resp.getPublicKey();
    if (!chave) return ativarTela('cancelado');
    const g = await pedido('passkey_criar', { credencial: c.id, chave: b64(chave), algoritmo: resp.getPublicKeyAlgorithm(),
      cliente: b64(resp.clientDataJSON), autenticador: b64(resp.getAuthenticatorData()) });
    if (g.prazo) return ativarTela('prazo');
    if (!g.ok) return ativarTela('cancelado');
    estado.antigas = estado.perdi ? (g.chaves_antigas || []) : [];
    estado.perdi = false;
    seguirDepoisDaChave();
  }
  // Depois de "Perdi o aparelho ou o Face ID", antes de entrar: a tela "Tirar as chaves antigas?" (a do aparelho perdido; #112).
  function seguirDepoisDaChave() {
    if (!estado.antigas.length) return entrou(sessionStorage.getItem(SESSAO));
    const tela = $('[data-tela="chaves-antigas"]');
    $('[data-lista]', tela).replaceChildren(...estado.antigas.map(k =>
      item(nomeChave(k.aparelho), [[`Criada em ${dia(k.criada_em)}${k.ultimo_uso_em ? ` · usada ${quando(k.ultimo_uso_em)}` : ''}`]])));
    $('[data-msg]', tela).hidden = true; $('[data-intro]', tela).hidden = false;
    mostrar('chaves-antigas');
  }
  async function tirarAntigas() {
    const tela = $('[data-tela="chaves-antigas"]');
    const r = await pedido('chaves_antigas_remover');
    if (!r.ok) return falha($('[data-msg]', tela));
    estado.antigas = [];
    entrou(sessionStorage.getItem(SESSAO));
  }
  // ---------- Dentro: menu, Segurança e Pessoas
  // ---------- Aceitar os Termos no primeiro acesso (o convidado; saas-standards#113): antes de tudo, uma vez.
  function termosTela(depois) {
    const tela = $('[data-tela="termos"]');
    estado.depoisTermos = depois;
    $('#t-aceite').checked = false; $('[data-msg]', tela).hidden = true;
    mostrar('termos');
  }
  async function aceitarTermos() {
    const tela = $('[data-tela="termos"]'); const msg = $('[data-msg]', tela); const c = $('#t-aceite');
    if (!c.checkValidity()) return c.reportValidity();
    const r = await pedido('aceitar_termos', { aceite: c.checked });
    if (r.ok) { const depois = estado.depoisTermos; estado.depoisTermos = null; return depois(); }
    if (r.aceite_falta) return mensagem(msg, 'erro', 'Falta o aceite.', 'Marque que leu e aceita os Termos e a Política.');
    if (!r.sair) falha(msg);
  }
  function dentro(eu) {
    if (eu.aceitar_termos) return termosTela(() => entrou(sessionStorage.getItem(SESSAO)));
    estado.eu = eu;
    $('[data-nome]').textContent = eu.nome || eu.email;
    $('#menu-conta [data-so-dono]').hidden = eu.papel !== 'dono';
    mostrar('dentro');
    document.dispatchEvent(new CustomEvent('painel-entrou', { detail: { nome: eu.nome, email: eu.email, papel: eu.papel, conta: eu.conta_id } }));
  }
  const quando = iso => {
    if (!iso) return '';
    const d = new Date(iso); const agora = new Date();
    const hora = `${d.getHours()}h${String(d.getMinutes()).padStart(2, '0')}`;
    if (agora - d < 5 * 60000) return 'agora';
    const dia = x => new Date(x.getFullYear(), x.getMonth(), x.getDate()).getTime();
    if (dia(agora) - dia(d) === 86400000) return `ontem, ${hora}`;
    if (dia(agora) === dia(d)) return `hoje, ${hora}`;
    return `${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}`;
  };
  const dia = iso => { const d = new Date(iso); return `${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}`; };
  const COMO = { passkey: 'Face ID', lembrado: 'Lembrado', codigo: 'Código no e-mail' };
  function item(titulo, linhas, botao) {
    const li = document.createElement('li');
    const t = document.createElement('span'); t.className = 'item-texto';
    t.append(Object.assign(document.createElement('strong'), { textContent: titulo }));
    for (const [texto, classe] of linhas) t.append(Object.assign(document.createElement('span'), { textContent: texto, className: classe || '' }));
    li.append(t);
    // Um botão, ou mais de um, um embaixo do outro (Pessoas: "Trocar o e-mail" e "Remover").
    if (Array.isArray(botao)) { const a = document.createElement('span'); a.className = 'item-acoes'; a.append(...botao.filter(Boolean)); li.append(a); }
    else if (botao) li.append(botao);
    return li;
  }
  function botaoPequeno(texto, fn) {
    const b = Object.assign(document.createElement('button'), { type: 'button', className: 'botao botao--pequeno', textContent: texto });
    b.addEventListener('click', fn);
    return b;
  }
  async function aparelhos() {
    const r = await pedido('seguranca');
    if (!r.ok) return;
    estado.aparelhos = r.aparelhos.length;
    const lista = $('[data-sub="aparelhos"] [data-lista]');
    lista.replaceChildren(...r.aparelhos.map(a => item(a.nome.split(' · ')[0] || a.nome,
      a.este ? [[`${COMO[a.como] || a.como} · agora`], ['Este aparelho', 'rotulo-este']] : [[`${COMO[a.como] || a.como} · ${quando(a.ultimo_uso_em)}`]],
      a.este ? null : botaoPequeno('Esquecer', async () => { await pedido('aparelho_esquecer', { id: a.id }); if (sessionStorage.getItem(SESSAO)) aparelhos(); }))));
    mostrar('dentro', 'aparelhos');
    return r;
  }
  const nomeChave = a => /iPhone|iPad|Mac/.test(a) ? 'iCloud (iPhone e iPad)' : /Android/.test(a) ? 'Google (Android)' : (a.split(' · ')[0] || a);
  async function chaves(r) {
    r = r || await pedido('seguranca');
    if (!r.ok) return;
    const tela = $('[data-sub="chaves"]');
    $('[data-lista]', tela).replaceChildren(...r.chaves.map(k =>
      item(nomeChave(k.aparelho), [[`Criada em ${dia(k.criada_em)} · usada ${quando(k.ultimo_uso_em)}`]], botaoPequeno('Remover', () => removerChave(k.id)))));
    mostrar('dentro', 'chaves');
  }
  async function perigosa(acao, dados) {
    let r = await pedido(acao, dados);
    if (r.pedir_faceid && await confirmarFaceId()) r = await pedido(acao, dados);
    return r;
  }
  async function removerChave(id) {
    await perigosa('passkey_remover', { id });
    chaves();
  }
  // A lista junta as pessoas e os convites (o convidado que já tem conta noutra aparece igual; saas-standards#113).
  // Quem já entra: "Trocar o e-mail" e "Remover"; o convite: só "Remover" (o convite errado sai e outro é feito).
  async function pessoas(aviso) {
    const r = await pedido('pessoas');
    if (!r.ok) return;
    const tela = $('[data-sub="pessoas"]');
    $('[data-lista]', tela).replaceChildren(...r.pessoas.map(p => item(p.email, [[p.papel === 'dono' ? 'Dono da conta'
      : p.situacao === 'convidada' ? `Equipe · convite enviado, vale até ${dia(p.convite_ate)}` : 'Equipe']],
      r.dono && p.papel !== 'dono' ? [p.situacao === 'ativa' ? botaoPequeno('Trocar o e-mail', () => trocarEmail(p.email)) : null,
        botaoPequeno('Remover', () => remover(p))] : null)));
    $$('[data-so-dono]', tela).forEach(el => { el.hidden = !r.dono; });
    mostrar('dentro', 'pessoas');
    const msg = $('[data-msg]', tela);
    if (aviso) mensagem(msg, ...aviso); else msg.hidden = true;
  }

  // O dono remove alguém da equipe ou um convite (fluxo, seção 6.1): janela própria, a confirmação recente (o Face ID) e
  // a espera enquanto o banco corta a entrada; a pessoa perde a entrada na hora e o e-mail fica livre.
  function remover(p) {
    const j = $('[data-janela="remover"]');
    estado.remover = p;
    $('[data-email-remover]', j).textContent = p.email;
    $('[data-remover-ativa]', j).hidden = p.situacao !== 'ativa';
    $('[data-remover-convite]', j).hidden = p.situacao === 'ativa';
    $('[data-msg]', j).hidden = true;
    j.hidden = false; $('[data-acao="remover-nao"]', j).focus();
  }
  async function removerConfirmar() {
    const j = $('[data-janela="remover"]'); const msg = $('[data-msg]', j); const b = $('[data-acao="remover-sim"]', j);
    const p = estado.remover;
    b.disabled = true; b.setAttribute('aria-busy', 'true'); b.textContent = 'Removendo…';
    mensagem(msg, 'espera', 'Removendo.', ` ${p.email} perde a entrada agora.`);
    const r = await perigosa('pessoa_remover', { id: p.id });
    b.disabled = false; b.removeAttribute('aria-busy'); b.textContent = 'Remover';
    if (r.ok) {
      j.hidden = true;
      return pessoas(['ok', `${p.email} saiu.`, p.situacao === 'ativa' ? ' A entrada caiu em todos os aparelhos.' : ' O convite não vale mais.']);
    }
    if (r.pedir_faceid) return mensagem(msg, 'erro', `${Face} não confirmou.`, ' Tente de novo.');
    if (r.nao_achou) { j.hidden = true; return pessoas(['erro', 'Esta pessoa já saiu da lista.', ' Nada mudou.']); }
    falha(msg);
  }

  // Alguém da equipe perdeu o e-mail: o dono troca o e-mail de entrada dele (pede o Face ID do dono; o antigo recebe aviso).
  function trocarEmail(atual) {
    const j = $('[data-janela="trocar-email"]');
    estado.trocar = atual; $('[data-email-atual]', j).textContent = atual;
    $('#e-novo').value = ''; $('[data-msg]', j).hidden = true; j.hidden = false; $('#e-novo').focus();
  }
  async function trocarEmailConfirmar() {
    const j = $('[data-janela="trocar-email"]'); const campo = $('#e-novo');
    if (!campo.checkValidity()) return campo.reportValidity();
    const r = await perigosa('pessoa_trocar_email', { email_atual: estado.trocar, email_novo: campo.value.trim() });
    if (r.ok) { j.hidden = true; return pessoas(); }
    if (r.limite) return mensagem($('[data-msg]', j), 'espera', 'Muitos pedidos agora.', ` Tente de novo às ${r.ate_hora}.`);
    if (r.email_invalido) return mensagem($('[data-msg]', j), 'erro', 'E-mail inválido.', 'Confira o endereço.');
    falha($('[data-msg]', j));
  }

  // ---------- Segurança › Trocar o e-mail (o próprio): código no e-mail novo; o antigo recebe um aviso (#112)
  function meuEmail() {
    const tela = $('[data-sub="meu-email"]');
    $('[data-email-atual]', tela).textContent = (estado.eu && estado.eu.email) || '';
    $('#f-meu-email').hidden = false; $('#f-meu-codigo').hidden = true; $('#e-meu-novo').value = ''; $('#e-meu-codigo').value = '';
    $('[data-msg]', tela).hidden = true; $('[data-intro]', tela).hidden = false;
    $('[data-acao="meu-email-seguir"]').textContent = 'Mandar o código'; estado.meu = '';
    mostrar('dentro', 'meu-email');
  }
  async function meuEmailSeguir() {
    const tela = $('[data-sub="meu-email"]'); const msg = $('[data-msg]', tela);
    if (!estado.meu) {
      const campo = $('#e-meu-novo');
      if (!campo.checkValidity()) return campo.reportValidity();
      const r = await perigosa('email_trocar', { email_novo: campo.value.trim() });
      if (r.ok) {
        estado.meu = r.desafio;
        $('#f-meu-email').hidden = true; $('#f-meu-codigo').hidden = false; $('[data-intro]', tela).hidden = true;
        mensagem(msg, 'ok', 'Código enviado.', ` Digite o código que chegou em ${r.email_mascarado}. Ele vale 10 minutos.`);
        $('[data-acao="meu-email-seguir"]').textContent = 'Trocar o e-mail'; $('#e-meu-codigo').focus();
        return;
      }
      if (r.email_invalido) return mensagem(msg, 'erro', 'E-mail inválido.', ' Confira o endereço.');
      if (r.limite) return mensagem(msg, 'espera', 'Muitos códigos agora.', ` Peça outro às ${r.ate_hora}.`);
      if (r.pedir_faceid) return mensagem(msg, 'espera', 'Confirme que é você.', ' Saia e entre de novo pelo código no e-mail para trocar o e-mail.');
      return falha(msg);
    }
    const codigo = $('#e-meu-codigo').value.replace(/\D/g, '');
    if (codigo.length !== 6) return $('#e-meu-codigo').focus();
    const r = await pedido('email_confirmar', { desafio: estado.meu, codigo });
    if (r.ok) { const eu = await pedido('eu'); if (eu.ok) estado.eu = eu; meuEmail(); return mensagem(msg, 'ok', 'E-mail trocado.', ' Os outros aparelhos saíram.'); }
    if (r.errado && !r.vencido) return mensagem(msg, 'erro', 'Código errado.', ` Confira o e-mail. Restam ${r.restam} tentativa${r.restam === 1 ? '' : 's'}.`);
    if (r.bloqueado) return mensagem(msg, 'espera', 'Muitas tentativas.', ` Tente de novo às ${r.ate_hora}.`);
    meuEmail(); mensagem(msg, 'erro', 'Este código venceu.', ' Peça outro.');
  }

  // ---------- os toques
  document.addEventListener('DOMContentLoaded', () => {
    $('#f-entrar').addEventListener('submit', async ev => {
      ev.preventDefault();
      const campo = $('#e-email');
      if (!campo.checkValidity()) return campo.reportValidity();
      pararSugestao();
      $('[data-tela="entrar"] [data-msg]').hidden = true;
      estado.email = campo.value.trim(); estado.modo = 'entrar';
      mandarCodigo();
    });
    // "Não consigo entrar": as três saídas (não recebi o código, perdi o aparelho, perdi o e-mail); fluxo, seção 5.
    $('[data-acao="nao-consigo"]').addEventListener('click', () => mostrar('nao-consigo'));
    document.addEventListener('click', ev => {
      const b = ev.target.closest('[data-acao]');
      if (!b) return;
      const a = b.dataset.acao;
      if (a === 'ir') {
        if (b.dataset.para === 'nao-recebi') {
          $('[data-tela="nao-recebi"] [data-se-email]').hidden = !estado.email;
          $('[data-tela="nao-recebi"] [data-email]').textContent = estado.email;
        }
        clearInterval(estado.timer); mostrar(b.dataset.para);
      }
      if (a === 'voltar-entrar') { estado.perdi = false; clearInterval(estado.timer); mostrar('entrar'); $('#e-email').focus(); }
      if (a === 'outro-email') { clearInterval(estado.timer); if (estado.modo === 'conta') return mostrar('criar'); mostrar('entrar'); $('#e-email').focus(); }
      if (a === 'criar-conta') { $('[data-tela="criar"] [data-msg]').hidden = true; mostrar('criar'); $('#c-nome').focus(); }
      // "Perdi o aparelho ou o Face ID": pelo código no e-mail; depois de ativar o Face ID, a tela oferece tirar as chaves antigas.
      if (a === 'perdi-entrar') { estado.perdi = true; mostrar('entrar'); $('#e-email').focus(); }
      if (a === 'aparelhos') aparelhos();
      // Sem e-mail digitado ainda, "Mandar outro código" leva ao campo do e-mail.
      if (a === 'pedir-outro') { if (estado.email) mandarCodigo(); else { mostrar('entrar'); $('#e-email').focus(); } }
    });
    $('#f-codigo').addEventListener('submit', ev => {
      ev.preventDefault();
      if ($('[data-principal]').dataset.modo === 'reenviar') return mandarCodigo();
      entrarCodigo();
    });
    $('[data-acao="reenviar"]').addEventListener('click', ev => { if (ev.currentTarget.getAttribute('aria-disabled') !== 'true') mandarCodigo(); });
    // "Criar conta": o mínimo (o nome, o e-mail, o WhatsApp e o aceite); o lead fica gravado já neste passo.
    $('#f-criar').addEventListener('submit', ev => {
      ev.preventDefault();
      for (const id of ['#c-nome', '#c-email', '#c-zap', '#c-aceite']) { const c = $(id); if (!c.checkValidity()) return c.reportValidity(); }
      const q = new URLSearchParams(location.search);
      estado.email = $('#c-email').value.trim(); estado.modo = 'conta';
      estado.conta = { nome: $('#c-nome').value.trim(), email: estado.email, whatsapp: $('#c-zap').value, aceite: $('#c-aceite').checked,
        origem: [document.referrer ? new URL(document.referrer).pathname : '', q.get('utm_source') || ''].filter(Boolean).join(' · '),
        campanha: q.get('utm_campaign') || '' };
      mandarCodigo();
    });
    $('[data-acao="ativar"]').addEventListener('click', ev => {
      if (ev.currentTarget.dataset.modo === 'seguir') return entrou(sessionStorage.getItem(SESSAO));
      ativar();
    });
    $('[data-acao="agora-nao"]').addEventListener('click', () => { localStorage.setItem(AGORA_NAO, String(Date.now())); estado.perdi = false; entrou(sessionStorage.getItem(SESSAO)); });
    $('[data-acao="meu-email"]').addEventListener('click', meuEmail);
    $('[data-acao="meu-email-seguir"]').addEventListener('click', meuEmailSeguir);
    $('#f-meu-email').addEventListener('submit', ev => { ev.preventDefault(); meuEmailSeguir(); });
    $('#f-meu-codigo').addEventListener('submit', ev => { ev.preventDefault(); meuEmailSeguir(); });
    $('[data-acao="tirar-antigas"]').addEventListener('click', tirarAntigas);
    $('#f-termos').addEventListener('submit', ev => { ev.preventDefault(); aceitarTermos(); });
    $('[data-acao="termos-sair"]').addEventListener('click', () => pedido('sair'));
    $('[data-acao="antigas-nao"]').addEventListener('click', () => { estado.antigas = []; entrou(sessionStorage.getItem(SESSAO)); });
    $('[data-acao="menu"]').addEventListener('click', ev => {
      const m = $('#menu-conta'); m.hidden = !m.hidden; ev.currentTarget.setAttribute('aria-expanded', String(!m.hidden));
    });
    $('[data-acao="chaves"]').addEventListener('click', () => chaves());
    $('[data-acao="pessoas"]').addEventListener('click', pessoas);
    $('[data-acao="sair"]').addEventListener('click', () => pedido('sair'));
    $('[data-acao="sair-todos"]').addEventListener('click', () => {
      $('[data-qtd]').textContent = estado.aparelhos > 1 ? `os ${estado.aparelhos} aparelhos` : 'este aparelho';
      $('[data-janela="sair-todos"]').hidden = false;
      $('[data-acao="sair-todos-nao"]').focus();
    });
    $('[data-acao="sair-todos-nao"]').addEventListener('click', () => { $('[data-janela="sair-todos"]').hidden = true; });
    $('[data-acao="sair-todos-sim"]').addEventListener('click', () => pedido('sair_todos'));
    document.addEventListener('keydown', ev => { if (ev.key === 'Escape') $$('[data-janela]').forEach(j => { j.hidden = true; }); });
    $('#f-trocar').addEventListener('submit', ev => { ev.preventDefault(); trocarEmailConfirmar(); });
    $('[data-acao="trocar-nao"]').addEventListener('click', () => { $('[data-janela="trocar-email"]').hidden = true; });
    $('[data-acao="remover-sim"]').addEventListener('click', removerConfirmar);
    $('[data-acao="remover-nao"]').addEventListener('click', () => { $('[data-janela="remover"]').hidden = true; });
    $('#f-convidar').addEventListener('submit', async ev => {
      ev.preventDefault();
      const campo = $('#e-convite');
      if (!campo.checkValidity()) return campo.reportValidity();
      const r = await pedido('convidar', { email: campo.value.trim() });
      if (r.ok) { campo.value = ''; return pessoas(['ok', 'Convite enviado.', ' Ele vale 7 dias.']); }
      if (r.limite) return pessoas(['espera', 'Muitos convites agora.', ` Tente de novo às ${r.ate_hora}.`]);
      if (r.email_invalido) return pessoas(['erro', 'E-mail inválido.', ' Confira o endereço.']);
      pessoas(['erro', 'Não deu certo agora.', ' Tente de novo.']);
    });
    abrir();
  });

  // Para o painel da empresa: a confirmação do Face ID para a ação perigosa.
  window.painelEntrada = { confirmarFaceId };
})();
