// Kit da Central (ADR 0022): a entrada do dono e dos administradores (passkey, código no e-mail, recuperação e
// "lembrar este aparelho"). As telas e os textos são os do protótipo aprovado em 15/12/2026; a regra mora no banco
// (central_entrada) e o workflow "NN - Sistema - Entrada da Central" só chama as funções dele.
// A sessão fica só nesta aba (sessionStorage); a lembrança do aparelho, no localStorage (o banco guarda só o resumo).
'use strict';

// ===== TROQUE: o endereço do webhook do n8n da empresa (o mesmo domínio do connect-src no index.html) =====
const ENDERECO = 'https://n8n.exemplo.com.br/webhook/central-entrada';

(() => {
  // Dentro de um frame (outro site por cima, para um clique escondido), a página não aparece nem liga nada. O cabeçalho
  // frame-ancestors faria isso do servidor, mas o <meta> da CSP não o aceita (o LEIA-ME, passo 3, diz como mandá-lo do servidor). Fora do frame, o
  // atributo data-solta mostra a página (o entrada.css a esconde até aqui).
  if (window.top !== window.self) { document.documentElement.replaceChildren(); return; }
  document.documentElement.dataset.solta = '';
  const SESSAO = 'central_sessao';
  const LEMBRANCA = 'central_lembranca';
  const $ = (s, el = document) => el.querySelector(s);
  const $$ = (s, el = document) => [...el.querySelectorAll(s)];
  const ANDROID = /Android/i.test(navigator.userAgent);
  const APARELHO = /iPad/.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1) ? 'iPad'
    : /iPhone/.test(navigator.userAgent) ? 'iPhone' : ANDROID ? 'Android' : '';
  const FACE = ANDROID ? 'a digital' : 'o Face ID';
  const Face = ANDROID ? 'A digital' : 'O Face ID';
  const COM_APARELHO = ['passkey_desafio', 'entrar_email', 'entrar_codigo', 'recuperar'];
  const estado = { email: '', desafio: '', reenviarEm: 0, timer: 0, codigos: [], conditional: null, aparelhos: 0, antigas: [] };

  // ---------- conversa com o n8n
  async function pedido(acao, dados = {}) {
    try {
      const cab = { 'Content-Type': 'application/json', 'x-central-entrada': '1' };
      const s = sessionStorage.getItem(SESSAO);
      if (s) cab['x-central-sessao'] = s;
      if (APARELHO) cab['x-central-aparelho'] = APARELHO;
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
  // Confirmar o Face ID de novo (ação perigosa: remover uma chave, gerar códigos novos). A empresa usa no nível 3.
  async function confirmarFaceId() {
    const r = await pedido('reconfirmar_desafio');
    if (!r.ok) return false;
    try { return (await usarPasskey(r)).ok === true; } catch (e) { return false; }
  }

  // ---------- abrir a página
  async function abrir() {
    aplicarFace();
    if (sessionStorage.getItem(SESSAO)) {
      const r = await pedido('eu');
      if (r.ok) return dentro(r);
      if (r.ativar_faceid) return ativarTela();
    }
    const l = localStorage.getItem(LEMBRANCA);
    if (!l) return mostrar('entrar');
    const r = await pedido('retomar', { lembranca: l });
    if (!r.ok) { if (r.esquecer) localStorage.removeItem(LEMBRANCA); return mostrar('entrar'); }
    $('[data-ola]').textContent = r.nome ? `Olá, ${r.nome}` : 'Olá';
    mostrar('lembrado');
    try {
      const e = await usarPasskey(r);
      if (e.ok && e.sessao) return entrou(e.sessao);
    } catch (err) { /* o Face ID não confirmou */ }
    mostrar('entrar');
    mensagem($('[data-tela="entrar"] [data-msg]'), 'erro', `${Face} não confirmou.`, 'Tente de novo ou entre pelo código no e-mail.');
  }
  async function entrou(sessao) {
    sessionStorage.setItem(SESSAO, sessao);
    const r = await pedido('eu');
    if (r.ok) return dentro(r);
    if (r.ativar_faceid) return ativarTela();
    mostrar('entrar');
  }

  // ---------- Entrar e Código
  async function mandarCodigo() {
    const tela = $('[data-tela="codigo"]');
    const r = await pedido('entrar_email', { email: estado.email });
    if (r.ok) {
      estado.desafio = r.desafio;
      estado.reenviarEm = Date.now() + 60000;
      codigoTela('enviado', r);
    } else if (r.bloqueado) {
      codigoTela('bloqueado', r);
    } else if (r.limite) {
      codigoTela('limite', r);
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
    const r = await pedido('entrar_codigo', { desafio: estado.desafio, codigo });
    if (r.ok && r.recuperar) { estado.desafio = r.desafio; $('#e-rec').value = ''; $('[data-tela="recuperar"] [data-msg]').hidden = true; return mostrar('recuperar'); }
    if (r.ok && r.sessao) { sessionStorage.setItem(SESSAO, r.sessao); return ativarTela(); }
    if (r.bloqueado) return codigoTela('bloqueado', r);
    if (r.errado && !r.vencido) { codigoTela('errado', r); $('#e-codigo').value = codigo; return; }
    if (r.vencido || r.errado) return codigoTela('vencido', r);
    codigoTela('enviado'); falha($('[data-tela="codigo"] [data-msg]'));
  }

  // ---------- Recuperar
  async function recuperar() {
    const tela = $('[data-tela="recuperar"]'); const campo = $('#e-rec'); const msg = $('[data-msg]', tela);
    if (campo.value.replace(/[^A-Za-z0-9]/g, '').length !== 16) return campo.focus();
    const r = await pedido('recuperar', { desafio: estado.desafio, codigo: campo.value });
    if (r.ok && r.sessao) { sessionStorage.setItem(SESSAO, r.sessao); return ativarTela(); }
    if (r.errado && !r.vencido) {
      $('[data-intro]', tela).hidden = true;
      campo.classList.add('entrada--erro'); campo.setAttribute('aria-invalid', 'true'); campo.setAttribute('aria-describedby', 'e-rec-erro');
      msg.id = 'e-rec-erro';
      return mensagem(msg, 'erro', 'Este código não vale.', `Ele está errado ou já foi usado. Restam ${r.restam} tentativa${r.restam === 1 ? '' : 's'}.`);
    }
    if (r.bloqueado) return codigoTela('bloqueado', r);
    if (r.vencido || r.errado) return codigoTela('vencido', r);
    falha(msg);
  }

  // ---------- Ativar o Face ID (obrigatório na Central) e os códigos de recuperação
  function ativarTela(caso) {
    const tela = $('[data-tela="ativar"]'); const msg = $('[data-msg]', tela); const b = $('[data-acao="ativar"]', tela);
    msg.hidden = true; $$('[data-intro]', tela).forEach(el => { el.hidden = false; }); $$('[data-apple]', tela).forEach(el => { el.hidden = ANDROID; });
    b.dataset.modo = 'ativar'; b.replaceChildren('Ativar ', Object.assign(document.createElement('span'), { textContent: FACE }));
    if (caso === 'cancelado') {
      $$('[data-intro]', tela).forEach(el => { el.hidden = true; });
      mensagem(msg, 'erro', 'A chave não foi criada.', `${Face} foi cancelado. Na Central, a chave é obrigatória para continuar.`);
      b.textContent = 'Tentar de novo';
    }
    if (caso === 'prazo') {
      $$('[data-intro]', tela).forEach(el => { el.hidden = true; });
      mensagem(msg, 'espera', 'Passaram 5 minutos desde a entrada.', 'Por segurança, a chave só é criada logo depois de entrar. Entre de novo.');
      b.textContent = 'Entrar de novo'; b.dataset.modo = 'entrar-de-novo';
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
    estado.antigas = g.chaves_antigas || [];
    if (g.codigos) return codigosTela(g.codigos);
    seguirDepoisDaChave();
  }
  // Depois de uma recuperação, antes de entrar: a tela "Tirar as chaves antigas?" (a do aparelho perdido; #112).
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
  function codigosTela(codigos) {
    estado.codigos = codigos;
    const tela = $('[data-tela="codigos"]');
    $('[data-lista]', tela).replaceChildren(...codigos.map(c => Object.assign(document.createElement('li'), { textContent: c })));
    $('[data-msg]', tela).hidden = true; $('[data-intro]', tela).hidden = false; $('[data-acao="copiar"]', tela).hidden = false;
    mostrar('codigos');
  }
  async function copiar() {
    try { await navigator.clipboard.writeText(estado.codigos.join('\n')); } catch (e) { return; }
    const tela = $('[data-tela="codigos"]');
    $('[data-intro]', tela).hidden = true; $('[data-msg]', tela).hidden = false; $('[data-acao="copiar"]', tela).hidden = true;
  }

  // ---------- Dentro: menu, Segurança e Pessoas
  function dentro(eu) {
    $('[data-nome]').textContent = eu.nome || eu.email;
    mostrar('dentro');
    document.dispatchEvent(new CustomEvent('central-entrou', { detail: { nome: eu.nome, email: eu.email, papel: eu.papel } }));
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
  const COMO = { passkey: 'Face ID', lembrado: 'Lembrado', codigo: 'Código no e-mail', recuperacao: 'Código no e-mail' };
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
  const cidade = a => (a.cidade ? ` · ${a.cidade} (aprox.)` : '');
  async function aparelhos() {
    const r = await pedido('seguranca');
    if (!r.ok) return r.ativar_faceid ? ativarTela() : undefined;
    estado.aparelhos = r.aparelhos.length;
    const lista = $('[data-sub="aparelhos"] [data-lista]');
    lista.replaceChildren(...r.aparelhos.map(a => item(a.nome.split(' · ')[0] || a.nome,
      // A cidade aproximada vem do banco só quando a empresa carregou a base de faixas de IP (o LEIA-ME, passo 12).
      a.este ? [[`${COMO[a.como] || a.como} · agora${cidade(a)}`], ['Este aparelho', 'rotulo-este']] : [[`${COMO[a.como] || a.como} · ${quando(a.ultimo_uso_em)}${cidade(a)}`]],
      a.este ? null : botaoPequeno('Esquecer', async () => { await pedido('aparelho_esquecer', { id: a.id }); if (sessionStorage.getItem(SESSAO)) aparelhos(); }))));
    mostrar('dentro', 'aparelhos');
    return r;
  }
  const nomeChave = a => /iPhone|iPad|Mac/.test(a) ? 'iCloud (iPhone e iPad)' : /Android/.test(a) ? 'Google (Android)' : (a.split(' · ')[0] || a);
  async function chaves(r) {
    r = r || await pedido('seguranca');
    if (!r.ok) return;
    const tela = $('[data-sub="chaves"]');
    const unica = r.chaves.length <= 1;
    $('[data-lista]', tela).replaceChildren(...r.chaves.map(k => {
      const b = botaoPequeno('Remover', () => removerChave(k.id));
      b.disabled = unica;
      return item(nomeChave(k.aparelho), [[`Criada em ${dia(k.criada_em)} · usada ${quando(k.ultimo_uso_em)}`]], b);
    }));
    $('[data-msg]', tela).hidden = !unica;
    mostrar('dentro', 'chaves');
  }
  async function perigosa(acao, dados) {
    let r = await pedido(acao, dados);
    if (r.pedir_faceid && await confirmarFaceId()) r = await pedido(acao, dados);
    return r;
  }
  async function removerChave(id) {
    const r = await perigosa('passkey_remover', { id });
    if (r.ultima) $('[data-sub="chaves"] [data-msg]').hidden = false;
    chaves();
  }
  async function codigosNovos() {
    const r = await perigosa('codigos_novos', {});
    if (r.ok && r.codigos) codigosTela(r.codigos);
  }
  // Quem já entra: "Trocar o e-mail" e "Remover"; o convite: só "Remover" (o convite errado sai e outro é feito).
  async function pessoas(aviso) {
    const r = await pedido('pessoas');
    if (!r.ok) return;
    const tela = $('[data-sub="pessoas"]');
    $('[data-lista]', tela).replaceChildren(...r.pessoas.map(p => item(p.email, [[p.papel === 'dono' ? 'Dono · definido por SQL num PR'
      : p.situacao === 'convidada' ? `Administrador · convite enviado, vale até ${dia(p.convite_ate)}` : 'Administrador']],
      r.dono && p.papel !== 'dono' ? [p.situacao === 'ativa' ? botaoPequeno('Trocar o e-mail', () => trocarEmail(p.email)) : null,
        botaoPequeno('Remover', () => remover(p))] : null)));
    $$('[data-so-dono]', tela).forEach(el => { el.hidden = !r.dono; });
    mostrar('dentro', 'pessoas');
    const msg = $('[data-msg]', tela);
    if (aviso) mensagem(msg, ...aviso); else msg.hidden = true;
  }

  // O dono remove um administrador ou um convite (fluxo, seção 6.1): janela própria, o Face ID do dono e a espera
  // enquanto o banco corta a entrada; a pessoa perde a entrada na hora e o e-mail fica livre.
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

  // O administrador perdeu o e-mail: o dono troca o e-mail de entrada dele (pede o Face ID do dono).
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
    if (r.ja_entra) return mensagem($('[data-msg]', j), 'erro', 'Este e-mail já está na lista.', 'Use outro e-mail.');
    if (r.email_invalido) return mensagem($('[data-msg]', j), 'erro', 'E-mail inválido.', 'Confira o endereço.');
    falha($('[data-msg]', j));
  }

  // ---------- os toques
  document.addEventListener('DOMContentLoaded', () => {
    $('#f-entrar').addEventListener('submit', async ev => {
      ev.preventDefault();
      const campo = $('#e-email');
      if (!campo.checkValidity()) return campo.reportValidity();
      pararSugestao();
      $('[data-tela="entrar"] [data-msg]').hidden = true;
      estado.email = campo.value.trim();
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
      if (a === 'voltar-entrar' || a === 'outro-email') { clearInterval(estado.timer); mostrar('entrar'); $('#e-email').focus(); }
      if (a === 'sem-codigo') mostrar('sem-codigo');
      // Sem e-mail digitado ainda, "Mandar outro código" leva ao campo do e-mail.
      if (a === 'pedir-outro') { if (estado.email) mandarCodigo(); else { mostrar('entrar'); $('#e-email').focus(); } }
    });
    $('#f-codigo').addEventListener('submit', ev => {
      ev.preventDefault();
      if ($('[data-principal]').dataset.modo === 'reenviar') return mandarCodigo();
      entrarCodigo();
    });
    $('[data-acao="reenviar"]').addEventListener('click', ev => { if (ev.currentTarget.getAttribute('aria-disabled') !== 'true') mandarCodigo(); });
    $('#f-recuperar').addEventListener('submit', ev => { ev.preventDefault(); recuperar(); });
    $('[data-acao="ativar"]').addEventListener('click', ev => {
      if (ev.currentTarget.dataset.modo === 'entrar-de-novo') { sairLocal(false); return; }
      ativar();
    });
    $('[data-acao="copiar"]').addEventListener('click', copiar);
    $('[data-acao="ja-guardei"]').addEventListener('click', () => { estado.codigos = []; seguirDepoisDaChave(); });
    $('[data-acao="tirar-antigas"]').addEventListener('click', tirarAntigas);
    $('[data-acao="antigas-nao"]').addEventListener('click', () => { estado.antigas = []; entrou(sessionStorage.getItem(SESSAO)); });
    $('[data-acao="menu"]').addEventListener('click', ev => {
      const m = $('#menu-conta'); m.hidden = !m.hidden; ev.currentTarget.setAttribute('aria-expanded', String(!m.hidden));
    });
    $('[data-acao="aparelhos"]').addEventListener('click', aparelhos);
    $('[data-acao="chaves"]').addEventListener('click', () => chaves());
    $('[data-acao="pessoas"]').addEventListener('click', pessoas);
    $('[data-acao="codigos-novos"]').addEventListener('click', codigosNovos);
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
      if (r.ok || r.ja_entra) campo.value = '';
      pessoas();
    });
    abrir();
  });

  // Para a Central da empresa: o mesmo pedido (com a sessão) e a confirmação do Face ID para a ação perigosa.
  window.centralEntrada = { confirmarFaceId };
})();
