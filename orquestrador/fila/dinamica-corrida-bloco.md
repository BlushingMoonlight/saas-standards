# Bloco do CLAUDE.md para o `dinamica-corrida`

O que é: o bloco v15 do `saas-standards`, pronto para o orquestrador colar no topo do `CLAUDE.md` do `dinamica-corrida` (repositório privado, app Android pessoal do Jean). A sessão que programa o app não mexe nele. Para quem: o orquestrador.

Como aplicar: abrir um PR no `dinamica-corrida` com o texto abaixo (entre as duas marcas) no topo do `CLAUDE.md`, antes do conteúdo local. As linhas "Banco", "Recurso compartilhado" e "Tarefas do Jean" ficam como no padrão; no app elas valem por exclusão: não há banco, servidor, n8n, Dokploy nem VPS. Se o Jean tornar o repositório público, vale a mesma coisa (nada interno no texto).

Texto local sugerido (depois do bloco): "App Android pessoal, sem servidor, sem banco, sem n8n. Dado de saúde, GPS e arquivos de corrida nunca entram no repositório, em PR, Issue, log ou exemplo; exemplos são inventados. Build e instalador (APK) saem pelo GitHub Actions."

```
<!-- bloco-saas-standards v15 — início (copiado do saas-standards; não editar à mão). ADICIONADO no topo do CLAUDE.md do repo; o conteúdo local continua abaixo. -->
Este repositório segue os padrões de `saas-standards` (fonte única da verdade).
**Em conflito entre este bloco e o conteúdo local abaixo, o bloco vence** (ex.: fluxo, PR, revisão, merge).

- **Fluxograma primeiro:** toda feature nova **ou mudança de comportamento** passa pelo fluxograma antes do design. Depois: pesquisa → protótipo em HTML → código. O fluxograma é fluxo/dados/conexões/toques, não visual.
- **Git é a única via de escrita em produção;** MCP é leitura/rascunho.
- **Tudo por PR em português, com revisor independente; nunca push na `main`.** Quem dá o merge é o **orquestrador** (sessão do `saas-standards`), com a CI verde; PR que apaga dado em produção precisa do ok do Jean antes. Esta sessão abre o PR e para; não mergeia. A sessão pode ser um agente aberto pelo orquestrador (ADR 0019): ela não abre subagentes, e a revisão independente fica com ele.
- **Alinhamento perfeito:** o PR escreve a doc no estado de **depois do merge** ("saiu", "concluída", nunca "aberto" sobre si mesmo); o último PR de um trabalho fecha tudo; Issues e índice são atualizados logo depois do merge.
- **Transversal é ADR; local é DEC; ADR vence DEC.**
- **Banco:** mora no projeto de cada um no Dokploy, no Postgres do modelo "n8n with Postgres", num banco separado do banco do n8n (ADR 0012). **Sem Supabase.** Mudança de banco só por plano aprovado — não migre nem adapte por conta própria.
- **Tarefas do Jean:** a lista única do que o Jean faz à mão é a Issue "Tarefas do Jean" do `saas-standards` (saas-standards#2, ADR 0015); só o orquestrador escreve nela. A sessão não mantém lista própria: termina cada resultado com "O que o Jean faz à mão", só o obrigatório, passo a passo.
- **GitHub Actions econômico (ADR 0016):** todo workflow de PR com `concurrency` e `cancel-in-progress` (a publicação e a cópia não cancelam), `timeout-minutes`, `paths` nos testes pesados (os de tela só quando mexe em tela; PR só de `docs/` roda só a conferência leve), o leve antes do pesado, cache, só `ubuntu-latest` e rotina agendada no mínimo necessário.
- **Começo, meio e fim (ADR 0018):** todo prompt diz quando está pronto; chegou lá, pare e responda. Achado novo que não impede o fim vai para as Pendências do PR, não vira trabalho agora (só segurança, dado de terceiro, cliente parado ou dinheiro entram na hora). No máximo 3 itens por prompt e teto duro de 1 hora: perto disso, abra o PR com o que está pronto, liste o que faltou e pare; uma rodada de revisor por PR e só os testes do que mudou; o cliente esperando vem antes da melhoria; abra o PR e pare, sem esperar a CI longa.
- **Recurso compartilhado: pare e pergunte.** A VPS da Hostinger e o Dokploy são de todos os projetos (ADR 0011); dentro deles, cada projeto tem o seu n8n, banco e Evolution, sem nada dividido entre projetos. A "Central RXSync" é o painel admin do RXSync e **fica**.
<!-- bloco-saas-standards v15 — fim -->
```
