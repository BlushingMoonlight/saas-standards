# Importar o arquivo FIT/TCX/GPX do próprio usuário (Garmin, Coros, Suunto, Apple) e o que a Polar AccessLink entrega para triathlon

Pesquisa feita em 10/12/2026 (horário de Brasília). Contexto: Toada, PWA gratuito, backend n8n + Postgres, sem empresa/CNPJ, usado só por amigos do Jean no Brasil.

## 1. O usuário consegue exportar o FIT original da atividade em 2026? (Garmin web e app, exportação em massa, Coros, Suunto, Apple Watch)

### Takeaway
Sim, em todos os quatro ecossistemas, mas com atritos diferentes: Garmin exporta o FIT original atividade por atividade pela web (fluxo documentado começa "num computador"; no celular é por navegador, e o app oficial não tem caminho documentado), e tem a exportação da conta inteira (ZIP); Coros e Suunto exportam FIT direto do app do celular; Apple Watch não gera FIT sozinho, precisa de app de terceiro (HealthFit, pago, US$ 6,99).

### Cited Findings
- Garmin Connect web: abrir a atividade (não a lista), engrenagem no canto superior direito, "Export File" entrega o arquivo no formato gravado pelo relógio (FIT), compactado em ZIP que precisa ser descompactado; o passo a passo começa "On a computer" e não descreve o app do celular — [Strava Support: Exporting Files from Garmin Connect](https://support.strava.com/hc/en-us/articles/216917807)
- Em navegador móvel, usuários relataram que a exportação baixava um arquivo de 66 bytes com erro 403; o mesmo usuário depois disse "Looks like it works from Safari. Wouldn't work from Chrome or Firefox" (tópico de mais de 5 anos, travado) — [Garmin Forums: export activity to file on iPhone](https://forums.garmin.com/apps-software/mobile-apps-web/f/garmin-connect-web/239924/export-activity-to-file-on-iphone)
- Há relatos no fórum Android de bug "unable to export GPX and FIT files" no app Garmin Connect (não li o conteúdo, só o título) — [Garmin Forums: bug unable to export gpx and fit files](https://forums.garmin.com/apps-software/mobile-apps-web/f/garmin-connect-mobile-andriod/388530/bug-unable-to-export-gpx-and-fit-files/1848082)
- Exportação em massa da Garmin: garmin.com/account/datamanagement/ no navegador de computador, "Export Your Data" › "Request Data Export"; entrega típica em 24–48 h, contas grandes até 30 dias; o link do e-mail expira; o ZIP traz JSON e os .fit brutos (o guia é inconsistente sobre a pasta exata); o guia diz que o app móvel exporta atividades individuais, mas não o arquivo completo — [TakeoutDay: How to export Garmin Connect data](https://takeoutday.org/guides/how-to-export-garmin-connect-data). Observação: a afirmação "o app móvel exporta atividades individuais" conflita com a Strava, que só documenta o caminho web; não confirmei na fonte da Garmin.
- Em 24/10/2026 (última atualização do artigo), "Manual export still works, including individual FIT files and Garmin's bulk account export", mesmo com a API de parceiros da Garmin fechada a novas conexões — [the5krunner, 14/09/2026](https://the5krunner.com/2026/09/14/garmin-developer-api-access-paused/)
- Coros (app): abrir o treino na aba Workout, canto superior direito › "Export Data", escolher FIT (recomendado quando há frequência cardíaca) ou GPX; o artigo sugere mandar o arquivo por e-mail para o PC — [COROS Support: Exporting Workout Data](https://support.coros.com/hc/en-us/articles/360043975752-Exporting-Workout-Data-and-Uploading-to-3rd-Party-Apps). A Coros também tem exportação em massa do histórico — [COROS Support: Bulk Export Historical Activity Data](https://support.coros.com/hc/en-us/articles/33125636125204-Bulk-Export-Historical-Activity-Data) (não li o conteúdo).
- Suunto (app, iOS e Android iguais): abrir o treino › três pontos › escolher o formato; FIT é "a file including all the relevant information from your workout" e é o formato preferido; GPX tem menos dados; treino sem GPS só exporta FIT; dá para salvar no aparelho ou abrir direto em outro app — [Suunto FAQ: What type of files can I export](https://www.suunto.com/pt-br/Support/faq-articles/suunto-app/what-type-of-files-can-i-export-from-the-suunto-app)
- Apple Watch: o HealthFit exporta em FIT, GPX, CSV e Google Sheets, "fully supports multisport and interval workouts" e exporta multisport como treino de várias sessões; custa US$ 6,99 com compras opcionais, sem assinatura; a página da App Store não detalha comprimentos de piscina — [App Store: HealthFit](https://apps.apple.com/us/app/healthfit/id1202650514)

### Inferences
- Para os amigos do Jean, o caminho com menos atrito é: Suunto e Coros (direto do app para o "Compartilhar"/Arquivos), Garmin pelo Safari em connect.garmin.com (ou computador), Apple Watch via HealthFit. Garmin no celular é o ponto mais frágil; o Toada deveria ter um mini-guia por marca.
- A exportação em massa da Garmin serve para importar o histórico de uma vez (ZIP com muitos .fit), mas exige computador e espera de dias.

### Gaps
- Não achei página oficial da Garmin (support.garmin.com) confirmando, em 2026, se o app Garmin Connect (iOS/Android) tem "Exportar arquivo original"; as fontes conflitam.
- Não confirmei se o FIT exportado pelo HealthFit preserva os comprimentos de piscina (lengths) da natação do Apple Watch.

## 2. Licença do FIT SDK da Garmin, ToS da Garmin e cláusula de IA: é permitido ler FIT num app gratuito sem empresa?

### Takeaway
Ler FIT é permitido: o próprio SDK oficial é gratuito e licenciado a "pessoa ou entidade", sem exigir empresa nem cadastro, e sem regra de atribuição. Mas a licença do SDK oficial tem cláusulas estranhas para um site público (proíbe "distribuir/disponibilizar" o SDK a terceiros e o trata como "Confidential Information"); a alternativa limpa é um parser independente com licença MIT (fit-file-parser). A cláusula de "não treinar IA" e as regras de API da Garmin valem para parceiros da API (contrato), não para um arquivo que o próprio usuário exportou e enviou — não encontrei nada na Garmin que proíba isso.

### Cited Findings
- O FIT SDK (incluindo o `@garmin/fitsdk` JavaScript) é regido pelo "Flexible and Interoperable Data Transfer (FIT) Protocol License Agreement", acordo entre a Garmin e "the person or entity using the Licensed Technology"; aceita-se pelo uso ("BY USING THE LICENSED TECHNOLOGY, YOU SIGNIFY YOUR AGREEMENT") — [LICENSE.txt do fit-javascript-sdk](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/LICENSE.txt); [FIT SDK download](https://developer.garmin.com/fit/download/)
- Concessão: licença "non-exclusive, royalty-free, non-transferable, non-sublicensable, limited ... for Licensee's internal business purposes, including to use the FIT protocol in any software created by Licensee" — [LICENSE.txt](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/LICENSE.txt)
- Restrições relevantes: não "rent, lease, lend, sell, sublicense, assign, distribute, publish, transfer or otherwise make available the Licensed Technology ... to any third party" (2.c); não colocar sob licença copyleft (2.d); não usar em aplicação crítica de segurança onde falha leve a lesão (2.g); seguir o protocolo FIT (2.h); manter a interoperabilidade (3); "the Licensed Technology is Confidential Information of Garmin" (4); modificações ficam licenciadas de volta à Garmin (5); "AS IS", indenização à Garmin (6, 7) — [LICENSE.txt](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/LICENSE.txt)
- Não há cláusula de atribuição/créditos na licença do SDK (resumo da página de download também não menciona) — [FIT SDK download](https://developer.garmin.com/fit/download/); [LICENSE.txt](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/LICENSE.txt)
- npm: `@garmin/fitsdk` versão 21.223.0, licença "SEE LICENSE IN LICENSE.txt", ~1,47 MB descompactado; o arquivo de perfil começa com "Copyright 2026 Garmin International, Inc. Licensed under the ... FIT Protocol License" — [registry npm @garmin/fitsdk](https://registry.npmjs.org/@garmin/fitsdk/latest); [profile.js](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/src/profile.js)
- Programa de API da Garmin (Connect Developer Program): desde a primavera de 2026 não aceita novas conexões ("new connections are not being accepted", meados de setembro de 2026); parceiros já aprovados seguem; o artigo não cita nenhuma cláusula de IA do contrato da Garmin, só especula, e diz "Garmin has not said this is what it is doing"; a restrição de IA concreta citada é a da Strava (novembro de 2024) — [the5krunner](https://the5krunner.com/2026/09/14/garmin-developer-api-access-paused/)

### Inferences
- A cláusula 2.c ("distribute ... or otherwise make available ... to any third party") somada à 4 ("Confidential Information") cria uma zona cinzenta para servir o código do `@garmin/fitsdk` num site público (o navegador do usuário baixa o código). Na prática a própria Garmin publica o SDK no GitHub e no npm, e muitos apps web o usam, mas a leitura literal é desconfortável. Usar o `fit-file-parser` (MIT, independente) elimina a dúvida. Jean, formado em Direito, pode avaliar.
- A cláusula de "uso interno" ("internal business purposes") também é ambígua para um app usado por terceiros (os amigos); de novo, o parser MIT evita.
- Qualquer restrição de IA da Garmin seria contratual entre Garmin e parceiro da API. Um arquivo que o titular exportou da própria conta e entrega por vontade própria não passa pela API; o Toada não aceita os termos do programa de desenvolvedor. A LGPD ainda dá ao titular o direito à portabilidade (art. 18) — ver item 6.

### Gaps
- Não consegui ler o texto atual do "Garmin Connect Developer Program Agreement" (PDFs em [www8.garmin.com](https://www8.garmin.com/en-US/GARMINCONNECTDEVELOPERPROGRAMAGREEMENT/GARMINCONNECTDEVELOPERPROGRAMAGREEMENT_EN.pdf) e [developerportal.garmin.com](https://developerportal.garmin.com/sites/default/files/Garmin%20Connect%20Developer%20Program%20Agreement.pdf)) para citar a cláusula de IA literalmente.
- Não li os Termos de Uso do Garmin Connect para o usuário final; não encontrei fonte dizendo que eles proíbem o usuário de entregar os próprios arquivos a terceiros (a existência do botão "Export" e da exportação em massa indica o contrário, mas é inferência).

## 3. Técnico: parsers FIT em JavaScript, rodar no navegador (arquivo não sai do celular) e o que o FIT tem para natação, triathlon, potência e FC

### Takeaway
Dá para ler o FIT 100% no navegador do celular e mandar ao n8n só o resumo (ou nada bruto). Opções: `fit-file-parser` (MIT, tem modo "cascade" que já aninha sessões › voltas › registros e comprimentos) ou o `@garmin/fitsdk` oficial (roda em navegador, licença própria). O formato FIT tem tudo o que um triatleta quer: mensagem `length` (piscina, por comprimento: braçadas, estilo, ativo/descanso), `session` com SWOLF, comprimento da piscina, potência normalizada e TSS, e multisport como várias `session` com o esporte "transition".

### Cited Findings
- `@garmin/fitsdk`: "requires Node.js v14.0 or higher, or a browser with a compatible JavaScript runtime engine", ES modules; aceita `Stream.fromByteArray()` / `Stream.fromArrayBuffer()`; `decoder.checkIntegrity()` e `decoder.read()` devolvem `{ messages, errors }` — [GitHub garmin/fit-javascript-sdk](https://github.com/garmin/fit-javascript-sdk)
- `fit-file-parser`: versão 6.2.12, licença MIT, ~1,6 MB descompactado (pacote, não o bundle) — [registry npm fit-file-parser](https://registry.npmjs.org/fit-file-parser/latest); o README documenta uso "for browser file input"; o modo `cascade` aninha "sessions contain their laps and laps contain their records and lengths"; opção `elapsedRecordField` — [README jimmykane/fit-parser](https://github.com/jimmykane/fit-parser)
- Mensagens do perfil FIT: ACTIVITY 34, SESSION 18, LAP 19, LENGTH 101, RECORD 20, SPLIT 312, SPLIT_SUMMARY 313 — [profile.js do SDK oficial](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/src/profile.js)
- Campos da mensagem `length` (natação em piscina, um por comprimento): startTime, totalElapsedTime, totalTimerTime, totalStrokes, avgSpeed, swimStroke, avgSwimmingCadence, totalCalories, lengthType (ativo/descanso), entre outros — [profile.js](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/src/profile.js)
- Campos da `session` úteis: sport, subSport, totalDistance, totalTimerTime, avgHeartRate/maxHeartRate, avgPower/maxPower, normalizedPower, trainingStressScore, intensityFactor, thresholdPower, leftRightBalance, timeInHrZone, timeInPowerZone, numLengths, numActiveLengths, poolLength, poolLengthUnit, swimStroke, avgStrokeCount, avgStrokeDistance, avgStrokesPerLength, avgSwolf, avgSwimmingCadence, firstLapIndex/numLaps, workoutRpe, workoutFeel — [profile.js](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/src/profile.js)
- Campos da `record` (amostra por segundo): positionLat/Long, altitude, heartRate, cadence, distance, speed, power, leftRightBalance, temperature, etc. — [profile.js](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/src/profile.js)
- Multisport: o enum de esporte tem `3: "transition" // Mulitsport transition` e `18: "multisport"`; subesportes `triathlon`, `duathlon`, `brick`, `swimRun` marcados "Multisport" — [profile.js](https://raw.githubusercontent.com/garmin/fit-javascript-sdk/main/src/profile.js)

### Inferences
- Triathlon num FIT de relógio multisport aparece como uma atividade com várias `session` em sequência (natação, transição, ciclismo, transição, corrida), cada uma com seus laps/records; o tempo de T1/T2 sai da `session` de sport = transition. (Inferência pelo perfil; não li o "cookbook" de multisport da Garmin, a página não carregou.)
- Águas abertas: sport = swimming com subSport de águas abertas, sem `length`, mas com GPS em `record` (distância/ritmo); a piscina usa `length`.
- Privacidade: lendo no navegador e enviando só um resumo (por sessão: esporte, duração, distância, FC média, potência, SWOLF), o arquivo bruto com GPS (endereço de casa) nunca chega ao servidor. Isso reduz muito o risco LGPD e o volume no Postgres/n8n.
- Peso: carregar o parser só na tela de importação (import dinâmico) para não pesar o PWA.

### Gaps
- Não medi o tamanho minificado/gzip de cada parser no bundle do navegador.
- A página "Decoding Activity Files" do cookbook da Garmin não carregou para confirmar a estrutura exata de multisport (sessions × transitions).

## 4. Dá para enviar o arquivo pelo Safari do iPhone num PWA (seletor do app Arquivos / compartilhar)?

### Takeaway
Sim, com `<input type="file">` o iOS abre o seletor do app Arquivos. Armadilha conhecida: `accept=".fit"` pode deixar os .fit acinzentados no iOS (o WebKit filtra por tipo, não por extensão); a solução é não restringir o `accept` (ou aceitar também `.zip`) e validar o conteúdo no código (o FIT tem cabeçalho ".FIT"). Receber direto pelo "Compartilhar" do iOS num PWA não foi confirmado.

### Cited Findings
- Desde o iOS 16, no intervals.icu "The file picker dialog does not allow to choose files with the .fit extension", enquanto "Zip and gz files are still accepted"; o contorno do usuário foi renomear para .GZ (21/12/2022); outro relato: o Safari no iPad às vezes acrescenta ".txt" ao .fit baixado (22/12/2022) — [intervals.icu forum](https://forum.intervals.icu/t/ios-file-upload-for-fit-files-broken/25707)
- Bug do WebKit "File input element accept attribute doesn't allow filtering by file extension" (setembro de 2024) — [WebKit mailing list, Bug 279606](https://lists.webkit.org/pipermail/webkit-unassigned/2024-September/1184163.html)
- Usuários também relataram não conseguir selecionar .fit para upload no próprio Garmin Connect web pelo iPhone — [Garmin Forums: cannot select fit file ... on iPhone](https://forums.garmin.com/apps-software/mobile-apps-web/f/garmin-connect-web/214135/cannot-select-fit-file-for-upload-in-garmin-connect-web-on-iphone/1524143)
- O ZIP que a Garmin entrega precisa ser descompactado antes do upload em outros serviços — [Strava Support](https://support.strava.com/hc/en-us/articles/216917807)

### Inferences
- O Toada deve aceitar .fit, .zip (o que a Garmin entrega; descompactar no navegador), .tcx e .gpx, sem `accept` restritivo, e detectar o formato pelo conteúdo. Testar no iPhone real (WebKit) antes de liberar.

### Gaps
- Não confirmei se o Web Share Target (receber arquivo pelo "Compartilhar" do iOS) funciona em PWA instalado no iOS em 2026; trate como não disponível até testar.

## 5. Polar AccessLink: natação com comprimentos/braçadas, triathlon com transições, potência no ciclismo; termos sobre IA e uso não comercial

### Takeaway
A AccessLink é gratuita e aberta a qualquer usuário do Polar Flow (sem empresa), e entrega o FIT de cada treino (`/v3/exercises/{id}/fit`), além de TCX e GPX. O JSON resumido é pobre para triathlon: as amostras são só FC, velocidade, cadência, altitude, potência (com índice de pedalada e equilíbrio E/D), pressão, cadência de corrida, temperatura, distância e RR — nada de comprimentos/braçadas de piscina nem estrutura de transições. O tipo de esporte distingue TRIATHLON e suas pernas. Limite forte: só treinos enviados ao Flow nos últimos 30 dias e depois que o usuário autorizou. O contrato não fala de IA; exige crédito à Polar e consentimento explícito.

### Cited Findings
- "Any registered Polar Flow user can create API client to AccessLink by filling application details at https://admin.polaraccesslink.com"; OAuth2 — [Polar AccessLink API v3](https://www.polar.com/accesslink-api/)
- Endpoints de arquivo: `GET /v3/exercises/{exerciseId}/fit` ("FIT file for users exercise"), `/tcx` (TCX gzipado), `/gpx` — [Polar AccessLink API v3](https://www.polar.com/accesslink-api/)
- "Only Exercises uploaded to Flow in the last 30 days are returned. Only exercises that have been uploaded to Flow after the user is registered with your client will be returned." — [Polar AccessLink API v3](https://www.polar.com/accesslink-api/)
- Tipos de amostra: 0 FC (bpm), 1 velocidade (km/h), 2 cadência (rpm), 3 altitude, 4 potência (W), 5 índice de pedalada (%), 6 equilíbrio esquerda-direita (%), 7 pressão do ar, 8 cadência de corrida (spm), 9 temperatura, 10 distância (m), 11 intervalo RR (ms; só com cintas H6/H7/H9/H10) — [Polar AccessLink API v3, apêndice "Exercise sample types"](https://www.polar.com/accesslink-api/)
- Valores de `detailed_sport_info` incluem TRIATHLON, TRIATHLON_SWIMMING ("Open water swimming"), TRIATHLON_CYCLING, TRIATHLON_RUNNING, OFFROADTRIATHLON_*, SWIMMING, OPEN_WATER_SWIMMING, FREE_MULTISPORT — [Polar AccessLink API v3](https://www.polar.com/accesslink-api/)
- O objeto do treino traz id, start_time, duration, calories, distance, heart_rate (média, máx.), training_load, sport, detailed_sport_info, has_route, heart_rate_zones, samples, route, training_load_pro; samples e zones por parâmetro desde 16/11/2022; rota desde 21/03/2024; o endpoint transacional de treinos foi descontinuado em 18/08/2025; última novidade no changelog: 20/11/2026 (webhook NIGHTLY_RECHARGE) — [Polar AccessLink API v3](https://www.polar.com/accesslink-api/)
- Na documentação JSON não aparece nada de voltas (laps), comprimentos de piscina nem transições (busca no texto da página inteira) — [Polar AccessLink API v3](https://www.polar.com/accesslink-api/)
- Contrato "Polar API Limited License Agreement", última atualização 22/08/2025: gratuito ("At the moment Polar offers the use and activation of Polar API's free of charge", com direito de cobrar no futuro, §6); uso "solely for the purposes of proprietary application or services development" (§2.1) e "primary purpose ... extending and improving the Member's experience" (§2.2); usar dados só com "explicit authorization" (§3.1.1); informar claramente que coleta/armazena (§3.1.6); ter política de privacidade (§3.1.4); "credit Polar Ecosystem as the source of Data when displaying any Data" (§3.1.5); não usar a marca/logo Polar (§7.4); ao terminar, apagar todos os dados (§8.4); a Polar pode suspender "for any or no reason, with immediate effect" (§8.3); não fala de IA nem de uso comercial vs. não comercial; não exige empresa — [Polar API Agreement](https://www.polar.com/en/legal/polar-api-agreement)

### Inferences
- Para triathlon, o caminho na Polar é baixar o FIT pela API (ou o usuário exportar do Flow) e ler com o mesmo parser do item 3; o JSON sozinho não serve para piscina (sem comprimentos/SWOLF) nem para separar T1/T2. Se o FIT da Polar traz `length` e várias `session` no multisport não está confirmado.
- A janela de 30 dias obriga a puxar (webhook/rotina diária no n8n) e guardar; histórico antigo só pela exportação manual do Flow.
- Sem cláusula de IA, usar os dados para o personal de IA do Toada é compatível, desde que dentro da autorização do usuário e com crédito "Polar" na tela.

### Gaps
- Não confirmei se o FIT entregue pela AccessLink (ou exportado do Polar Flow) inclui a mensagem `length` da natação em piscina e as `session` separadas de triathlon com transições. Teste prático com um arquivo real resolve.
- A página de exportação do Polar Flow ([Polar Support](https://support.polar.com/tw-en/export-training-sessions-flow)) não foi lida.

## 6. LGPD, em resumo

### Takeaway
Dados de treino com FC, potência e afins são tratados no próprio Toada como dado de saúde (sensível): precisa de consentimento específico e destacado, finalidade dita, e o usuário vê, corrige e apaga. Ler o FIT no navegador e guardar só o resumo é a forma mais enxuta de cumprir.

### Cited Findings
- Na LGPD, dado de saúde é sensível; a base é o art. 11, I (consentimento "de forma específica e destacada, para finalidades específicas") ou a lista fechada do art. 11, II; legítimo interesse não vale — [Confidata](https://confidata.com.br/blog/dados-sensiveis-lgpd-bases-legais-cuidados); [Galicia](https://www.galiciaeducacao.com.br/blog/lgpd-dados-sensiveis-consentimento-e-alternativas-do-art-11/) (via docs/pesquisa/regulacao.md do toada-sistema)
- Direitos do art. 18: acesso, correção, eliminação, portabilidade, informação sobre compartilhamento, revogação do consentimento — [Tabela LGPD Fortaleza](https://transparencia-cdn.sefin.fortaleza.ce.gov.br/leiGeralProtecaoDados/GUIA/Tabelas%20LGPD.pdf) (via regulacao.md)
- Agente de pequeno porte (Res. CD/ANPD nº 2/2022) pode dispensar o encarregado, mas quem faz tratamento de alto risco não tem o tratamento diferenciado — [Machado Meyer](https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/direito-digital/empresas-de-pequeno-porte-podem-ser-dispensadas-de-ter-dpo) (via regulacao.md)
- A Polar exige autorização explícita, aviso claro de coleta/armazenamento, política de privacidade e exclusão dos dados no fim — [Polar API Agreement](https://www.polar.com/en/legal/polar-api-agreement)

### Inferences
- O GPS do FIT revela onde a pessoa mora/treina; descartar o traçado (ou nunca enviá-lo) e guardar só os números por sessão diminui o risco e simplifica o "apagar tudo".
- Uso só por amigos, gratuito, não tira o Toada da LGPD (a exceção do art. 4º é para uso "particular e não econômico" da pessoa natural; com terceiros usando o app, não se aplica) — inferência; não reconferi o texto do art. 4º nesta pesquisa.

### Gaps
- Não consegui baixar o texto da Lei 13.709/2018 no planalto.gov.br nesta sessão (falha de rede) para citar os artigos diretamente.
