# Treino para triatlo (do sprint ao Ironman): o que a ciência e a prática pedem de um app

Notas de pesquisa (10/12/2026), para comparar com a lista de funcionalidades do Toada (`00_toada_funcionalidades.md`).
Lembrete do que o Toada tem e não tem: **não tem natação**; corrida até 21 km fora do Modo profissional (15.12);
**sem GPS** (6.03); só a **Polar** (17.x, com potência na bike, zonas, voltas, FIT/TCX/GPX); carga = **esforço × minutos**
somada entre modalidades (8.10, a sRPE de Foster); musculação com ciclo e deload (5.07, 5.08); zonas pela fala e pelo
esforço, FC por fórmula opcional (6.05); teste de campo de 12 min (6.07); VFC e FC de repouso como sinais do deload
(17.16); energia disponível baixa como alerta (2.12); nada de "razão de carga do relógio como risco de lesão".

Limite desta pesquisa: o PubMed bloqueou a leitura direta (página de verificação), e uma busca ficou sem aprovação no
fim; vários pontos clássicos (TSS/CTL, teste de FTP, hiponatremia em números, idade média no Ironman) ficaram em
"Lacunas" ou em "Inferências" marcados como conhecimento geral não conferido nesta rodada.

## 1. Periodização até a data da prova, distribuição de intensidade e polimento (taper)

### Takeaway
O triatleta treina **para uma data**: base → construção → pico → polimento, com a maior parte do volume em baixa
intensidade (pirâmide ou polarizado; a diferença entre os dois é pequena) e um polimento de ~2 semanas que corta 41–60%
do volume mantendo a intensidade e a frequência. Um app para triatletas precisa de **prova-alvo com data** e de um plano
que se organiza de trás para frente a partir dela.

### Cited Findings
- Meta-análise de 27 estudos (Bosquet et al., Med Sci Sports Exerc 2007): polimento ideal de **cerca de 2 semanas** (efeito 0,59 ± 0,33); **reduzir o volume de forma exponencial em 41–60%** foi o fator mais forte (efeito 0,72 ± 0,36); **manter a intensidade** (0,33 ± 0,14) e **manter a frequência** (0,35 ± 0,17) — [PubMed 17762369](https://pubmed.ncbi.nlm.nih.gov/17762369/)
- Há uma meta-análise mais recente só com atletas de endurance (2023) sobre o polimento — [PubMed 37163550](https://pubmed.ncbi.nlm.nih.gov/37163550/) (não foi possível ler os números; ver Lacunas). Mujika tem texto específico sobre polimento no triatlo — [inigomujika.com](https://www.inigomujika.com/2011/08/18/tapering-for-triathlon-competition-4/1695/)
- Meta-análise de 17 estudos, n = 437 (Oliveira, Boppre e Fonseca, Sports Med 2024): o **polarizado** foi melhor que as outras distribuições só no **VO2pico**, com efeito pequeno (SMD 0,24; IC 0,01–0,48; certeza GRADE alta); **sem diferença no contrarrelógio** (SMD −0,01), no tempo até a exaustão e na velocidade/potência no limiar 2 — [PMC11329428](https://pmc.ncbi.nlm.nih.gov/articles/PMC11329428/)
- No mesmo estudo: a vantagem do polarizado no VO2pico apareceu em intervenções **< 12 semanas** (SMD 0,40) e sumiu em ≥ 12 semanas (SMD 0,04); apareceu em atletas **muito treinados/nível nacional** (SMD 0,46) e não em treinados/em desenvolvimento; muitos estudos relatam mal a distribuição — [PMC11329428](https://pmc.ncbi.nlm.nih.gov/articles/PMC11329428/)
- Revisão narrativa (Sun et al., Front Physiol 2025, com nota de correção de 2026): na preparação geral, 78–91% do tempo na zona 1; na preparação específica, a zona 3 sobe e "pode chegar a 11–15% em atividades interdisciplinares como o triatlo" (Sperlich et al., 2023); perto da prova, desloca-se para o polarizado; para o triatlo, Sperlich et al. (2023) descrevem uma mistura pirâmide/polarizado conforme a fase e a prova — [PMC12568352](https://pmc.ncbi.nlm.nih.gov/articles/PMC12568352/)
- Dado de triatletas (Cejuela et al., 2022, citado na mesma revisão): **82% abaixo do LT1, 7% entre LT1 e LT2, 11% acima do LT2** — [PMC12568352](https://pmc.ncbi.nlm.nih.gov/articles/PMC12568352/)
- A mesma revisão aponta que atletas recreativos podem ter mais risco de lesão no polarizado (menos capacidade de lidar com a carga) e que ~20% de alta intensidade pode pesar para jovens e recreativos — [PMC12568352](https://pmc.ncbi.nlm.nih.gov/articles/PMC12568352/)
- Panorama clássico da distribuição de intensidade em atletas de endurance bem treinados (Stöggl e Sperlich, 2015) — [PMC4621419](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC4621419/)

### Inferences
- Para o app: a **distribuição de intensidade em 3 zonas** é mais útil que escolher "polarizado vs pirâmide"; o essencial é medir quanto do tempo fica em baixa intensidade (~80%) e não deixar o amador "morar" na zona do meio. O teste da fala do Toada (6.05) separa bem a zona 1 (fala frases) da 3 (não fala), o que basta para controlar essa distribuição.
- A falta mais clara do Toada aqui é a **prova-alvo com data** e o **polimento** automático; o ciclo e o deload (5.07, 5.08) existem só para a musculação. O deload do Toada (semana leve) é parecido com o polimento na lógica (cortar volume, manter intensidade), mas não está amarrado a uma data de prova.
- Conhecimento geral de treinadores (Friel, "Triathlete's Training Bible"; não conferido nesta rodada): blocos de base, construção, pico e corrida; polimento mais longo para o Ironman do que para o sprint.

### Gaps
- Os números da meta-análise de 2023 (PubMed 37163550) e a recomendação de Mujika por distância (sprint vs Ironman) não foram lidos (PubMed bloqueado).
- Não achei estudo controlado comparando periodização em bloco vs tradicional especificamente em triatletas amadores.

## 2. Natação: quão central é, técnica, CSS e águas abertas

### Takeaway
A natação é a **parte mais curta em tempo e a mais perigosa**: cerca de **2/3 das mortes e paradas cardíacas** em
triatlos nos EUA aconteceram na natação. Nadadores usam o **CSS** (velocidade crítica de nado, por 400 + 200 m) para
zonas de ritmo por 100 m; é confiável, mas tende a **superestimar** a velocidade verdadeira. Um app de triatlo sem
natação deixa de fora uma das três modalidades e o ponto de maior risco.

### Cited Findings
- Harris et al. (Annals of Internal Medicine, 2017; triatlos nos EUA, 1985–2016): **135** mortes súbitas, paradas cardíacas ressuscitadas e mortes por trauma, entre 4.776.443 participantes (**1,74 por 100 mil**); **90 de 135 (~67%) na natação**, 7 na bike, 15 na corrida, 8 depois da chegada, mais 15 mortes por trauma na bike; idade média 47 — [Healio](https://www.healio.com/news/cardiology/20170918/death-cardiac-arrest-not-rare-during-triathlons)
- Velocidade crítica na natação (Scott, Burden e Dekerle, J Hum Kinet 2023): o protocolo de duas distâncias (200 m e 400 m) é **confiável** (erro típico ≤ 0,04 m/s; CV < 4%), mas os testes curtos dão **velocidade crítica mais alta** que protocolos com trechos de 800 m ou mais; o teste de 12 × 25 m superestima; a velocidade crítica se sustenta só por **~14 a 39 minutos** (não "para sempre"); zonas a partir de um CS superestimado perdem precisão — [PMC10875687](https://pmc.ncbi.nlm.nih.gov/articles/PMC10875687/)
- Menor mudança que importa no CS: 0,01–0,02 m/s; menor mudança detectável no indivíduo: 0,07–0,12 m/s — [PMC10875687](https://pmc.ncbi.nlm.nih.gov/articles/PMC10875687/)
- Alternativa de laboratório/piscina: teste de limiar individual de lactato com marcador de luz no fundo da piscina; a velocidade de prova em 800 e 1.500 m ficou ~3,4% acima da carga de máximo estado estável de lactato (Hering e Stepan, Front Physiol 2021) — [PMC8107465](https://pmc.ncbi.nlm.nih.gov/articles/PMC8107465)
- Na transição natação → bike, nadar forte aumenta o custo do começo do pedal (menor eficiência, mais lactato); quem sai na frente da água pedala mais econômico, o que se liga a uma corrida melhor (Walsh, Sports 2019) — [PMC6571801](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571801)
- Ritmo sugerido na natação de prova curta de elite: largada forte por 400–500 m e depois ritmo constante abaixo de ~90% da velocidade máxima — [PMC6571801](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571801)
- Em 3 edições do Ironman Italia (10.653 largadas), o único quadro com risco de vida foi um quase afogamento na natação (colisão e exaustão); os autores dizem que a natação pode ser a perna mais letal; 27 queimaduras de água-viva — [PMC8851118](https://pmc.ncbi.nlm.nih.gov/articles/PMC8851118)
- Guias de prática (GTN/TrainingPeaks) explicam o CSS como ritmo por 100 m a partir de 400 m e 200 m — [TrainingPeaks](https://www.trainingpeaks.com/blog/gtn-presents-what-is-your-critical-swim-speed-and-how-to-increase-it/)

### Inferences
- Sem a natação, o Toada não consegue: fazer zonas de ritmo por 100 m, contar a carga da natação na semana (só se a pessoa registrar como "outro"), planejar a progressão até 1,9 km / 3,8 km, nem alertar para a prática em águas abertas (nadar acompanhado, roupa de neoprene, aquecer, largada calma), que é onde mais se morre.
- A Polar registra natação na piscina (braçadas, distância por voltas) e em águas abertas; a importação do Toada (17.07) provavelmente já recebe esses treinos, mas o app não tem onde planejá-los nem como medi-los.
- Técnica pesa mais na natação do que nas outras duas (conhecimento geral do meio; não conferido aqui): exercícios de técnica, vídeo e treinador de piscina são o padrão; um app não substitui isso, mas pode lembrar e organizar.

### Gaps
- Não encontrei estudo que quantifique, em amadores, quanto do tempo de prova ou do ganho de desempenho vem da natação versus bike e corrida.
- Não conferi evidência sobre habilidades de águas abertas (navegação, largada em massa) além dos relatos de risco.

## 3. Transições, treinos combinados (brick) e sessões específicas de prova

### Takeaway
Pedalar antes de correr piora a economia de corrida em parte dos atletas (~3,7% num estudo), e a evidência de que o
treino combinado (bike → corrida) melhora o desempenho é **fraca**; ainda assim, é prática universal e melhora as
medidas da transição. Um app precisa saber **juntar duas sessões em uma** (bike + corrida em sequência) e contar a
carga das duas.

### Cited Findings
- Revisão de Walsh (Sports 2019): pedalar variado afeta pouco a maioria dos atletas de elite, mas piora a corrida de alguns: **economia de corrida 3,7 ± 0,9% pior** num estudo, ativação muscular mais variável, passadas mais curtas e cadência maior — [PMC6571801](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571801)
- Evidência sobre o brick é limitada: **6 semanas de sessões bike → corrida não melhoraram o desempenho bike-corrida**, embora as medidas da transição tenham melhorado; o autor sugere esforços repetidos, variados e intensos de bike → corrida para quem sofre na troca — [PMC6571801](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571801)
- Ritmo de prova: na bike, cadência perto de 90 rpm e esforço constante; na corrida do olímpico, começar ~5% mais lento que o ritmo de 10 km no primeiro quilômetro — [PMC6571801](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571801)
- Pedalar por muito tempo reduz a eficiência mecânica da corrida que vem depois — [Penn State](https://pure.psu.edu/en/publications/prolonged-cycling-lowers-subsequent-running-mechanical-efficiency/)

### Inferences
- O Toada trata cada sessão sozinha (6.03, 7.02); a junção de repetidos (17.08) serve para o mesmo treino de duas fontes, não para duas modalidades em sequência. Falta o tipo de sessão "combinada" (e a transição cronometrada, que a Polar registra como "multiesporte").
- Ensaios de prova (o "simulado" com nutrição e ritmo) são prática comum em planos de treinadores; o preparo do dia do Toada (6.02, comida, água e sal antes do treino longo) é uma boa base para isso.

### Gaps
- Não achei meta-análise sobre treino combinado; a evidência é de poucos estudos pequenos.

## 4. Métricas de carga: TSS, CTL/ATL/TSB e sRPE de Foster; somar as três modalidades

### Takeaway
Não há método validado específico para somar a carga das três modalidades; a revisão disponível recomenda **um método
aplicado sempre igual**, combinando carga externa (potência, ritmo) e interna (FC, esforço percebido), e dá mais peso às
medidas **subjetivas**. A sRPE (esforço × minutos, que o Toada já usa) é uma forma aceita e comum a todas as
modalidades; TSS e o gráfico CTL/ATL/TSB são o padrão de mercado (TrainingPeaks), mas não são "provados" como
preditores, e a razão aguda/crônica tem crítica forte.

### Cited Findings
- Etxebarria, Mujika e Pyne (Sports 2019), "Training and competition readiness in triathlon": carga externa (potência, distância, horas) e interna (FC, esforço percebido); comparar as duas revela fadiga (FC alta para uma potência baixa conhecida); recomenda combinar medidas externas, internas, subjetivas e objetivas, aplicar **um método de forma consistente**, coletar bem-estar subjetivo de preferência diariamente e mudar a carga em passos **< 10%** — [PMC6571715](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571715)
- O método específico do triatlo de Cejuela e Esteve-Lanao (2011), com coeficientes por modalidade (natação, bike, corrida), "precisa de mais validação científica" — [PMC6571715](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571715); [JHSE](https://www.jhse.ua.es/article/view/2011-v6-n2-supp-training-load-quantification-in-triathlon)
- Em ciclistas profissionais, cargas por esforço percebido, FC e potência foram todas confiáveis; qualquer método aplicado de forma consistente tem valor parecido (van Erp, Foster e de Koning, IJSPP 2019, citado na revisão) — [PMC6571715](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571715)
- Revisão sistemática (Saw, Main e Gastin, BJSM 2016, citada na revisão): medidas subjetivas relatadas pelo atleta foram **mais informativas** que as objetivas comuns — [PMC6571715](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571715)
- Crítica à razão de carga aguda:crônica (Impellizzeri e outros): editorial "Acute:Chronic Workload Ratio: Is There Scientific Evidence?" e textos sobre o papel da carga crônica — [PMC8138569](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8138569/); [Impellizzeri, Sports Med 2021](https://iris.univr.it/retrieve/e34cfb98-e922-4c2f-aab5-18583ab7e31b/Impellizzeri_What%20Role%20Do%20Chronic%20Workloads%20Play_SportMed_2021.pdf)
- TrainingPeaks tem material próprio sobre carga de treino de amadores de triatlo (fonte de mercado, não científica) — [TrainingPeaks](https://www.trainingpeaks.com/coach-blog/age-group-triathlon-training-load/)

### Inferences
- A escolha do Toada (sRPE em todas as modalidades, somada na semana e comparada às 4 anteriores, 8.10; e **não** usar a razão de carga como risco de lesão) é **coerente com a evidência**. Para triatletas, o que falta é: incluir a natação na soma, mostrar a carga **por modalidade** além do total, e ter um "gráfico de forma" (curva de condicionamento e fadiga até a data da prova), que é o que o público de triatlo espera por hábito de mercado.
- O padrão de mercado (conhecimento geral, não conferido aqui): TSS = horas × FI² × 100 (FI = potência normalizada / FTP); rTSS e sTSS para corrida e natação pelo ritmo de limiar; CTL = média exponencial de 42 dias, ATL = de 7 dias, TSB = CTL − ATL (modelo de Banister). Isso pode ser oferecido como "linha de tendência", não como previsão de lesão.

### Gaps
- Não encontrei estudo que valide o CTL/TSB como preditor de desempenho ou de lesão em triatletas amadores.
- Não achei validação da sRPE de Foster especificamente na natação de triatletas (há na natação competitiva, não conferido aqui).

## 5. Zonas e testes de campo: FC, potência (FTP), ritmo de limiar, CSS

### Takeaway
Os triatletas usam três âncoras: **potência (FTP) na bike, ritmo de limiar na corrida e CSS na natação**, mais a FC.
Os testes de campo são práticos e confiáveis, mas os curtos superestimam o limiar. As zonas pela fala e pelo esforço
(o que o Toada usa) servem para controlar a distribuição de intensidade, mas não dão o ritmo nem a potência de prova.

### Cited Findings
- CS na natação: confiável, mas com superestimação nos testes curtos; zonas tiradas de um CS superestimado perdem legitimidade — [PMC10875687](https://pmc.ncbi.nlm.nih.gov/articles/PMC10875687/)
- Revisão de Etxebarria et al.: a relação entre carga externa (potência) e interna (FC) é o sinal de fadiga — FC maior para a mesma potência — [PMC6571715](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571715)
- O polarizado é definido por zonas fisiológicas (LT1/VT1 e LT2/VT2); a distribuição de triatletas é descrita nessas 3 zonas — [PMC12568352](https://pmc.ncbi.nlm.nih.gov/articles/PMC12568352/)

### Inferences
- O Toada já recebe potência e zonas da Polar (7.03, 17.07, 17.11) e já mostra "FC no mesmo ritmo" como tendência (17.11), que é o sinal certo. Falta: um **teste de FTP** (ex.: 20 min × 0,95, prática de mercado não conferida aqui), um **teste de limiar de corrida** (30 min), o **teste de CSS** e zonas por potência/ritmo, além das zonas pela fala.
- O teste de 12 min do Toada (6.07, Cooper) é de condição geral, não de limiar.

### Gaps
- Não conferi nesta rodada a validade do teste de FTP de 20 min nem do teste de 30 min de corrida (busca não feita por limite de chamadas).

## 6. Musculação para triatletas, recuperação e treino guiado pela VFC

### Takeaway
Musculação **pesada (≥ 80% de 1RM)** e **métodos combinados** melhoram a economia de corrida (efeito pequeno a
moderado); a pliometria ajuda em velocidades baixas; cargas leves e isometria não mostraram efeito. Para um app que já
tem musculação com ciclo e deload, é a parte em que o Toada está **à frente** de muitos apps de triatlo — desde que
encaixe a força no calendário da prova (menos volume perto dela). O treino guiado pela VFC é promissor, com evidência
de meta-análises de 2020–2021 (números não lidos nesta rodada).

### Cited Findings
- Meta-análise de 31 estudos, 652 corredores (Llanos-Lagos et al., Sports Med 2024): **alta carga (≥ 80% 1RM)** melhorou a economia (ES −0,266; p = 0,039), mais em velocidades altas e em quem tem VO2máx maior; **métodos combinados** melhoraram mais (ES −0,426; certeza baixa); **pliometria** só até ~12 km/h; carga submáxima e isometria **sem efeito**; programas de 6 a 24 semanas, 1 a 4 sessões por semana, 2–5 séries de 3–10 repetições — [PMC11052887](https://pmc.ncbi.nlm.nih.gov/articles/PMC11052887)
- O estudo é de corredores, não de triatletas — [PMC11052887](https://pmc.ncbi.nlm.nih.gov/articles/PMC11052887)
- Há um estudo específico com triatletas: "Strength Training Improves Exercise Economy in Triathletes During a Simulated Triathlon" (Luckin-Baldwin et al., IJSPP 2021) — [PubMed 33571959](https://pubmed.ncbi.nlm.nih.gov/33571959/) (só o título conferido; o PubMed bloqueou o resumo)
- Revisões clássicas: Rønnestad e Mujika (2014) sobre otimizar a força para corrida e ciclismo — [PubMed 23914932](https://pubmed.ncbi.nlm.nih.gov/23914932/); Beattie et al. (2014) sobre força em atletas de endurance — [PubMed 24532151](https://pubmed.ncbi.nlm.nih.gov/24532151/) (títulos conferidos, resumos não)
- Meta-análises sobre treino guiado pela VFC: "HRV-Based Training for Improving VO2max in Endurance Athletes" (IJERPH 2020) — [PMC7663087](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7663087/); "Heart Rate Variability-Guided Training for Enhancing Cardiac-Vagal Modulation, Aerobic Fitness, and Endurance Performance" (Manresa-Rocamora et al., IJERPH 2021) — [PMC8507742](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8507742/) (títulos conferidos; os números ficaram sem leitura)
- Recomendação de coletar o bem-estar subjetivo diariamente e olhar a variação de cada atleta contra a própria linha de base — [PMC6571715](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571715)

### Inferences
- O Toada já usa VFC e FC de repouso contra a linha de base para o deload (17.16); para triatletas, o mesmo sinal pode ajustar **o dia** (trocar o intervalado por um leve), que é o desenho dos estudos de treino guiado pela VFC.
- A musculação do Toada é pensada para hipertrofia/força geral (séries por músculo, 5.07); para triatletas, o protocolo seria de **força pesada de poucas repetições + pliometria**, 1–3 vezes por semana, menos na fase de pico e no polimento (inferência a partir dos estudos acima).

### Gaps
- Os números das meta-análises de VFC e o resultado do estudo com triatletas (PubMed 33571959) não foram lidos.

## 7. Riscos de lesão e saúde no treino de Ironman

### Takeaway
Os riscos que um app deve vigiar: **morte súbita/parada cardíaca** (sobretudo na natação, homens mais velhos, muitas
vezes com doença coronária não conhecida), **deficiência relativa de energia (REDs)** — que também atinge homens —,
**exaustão, desidratação, hipotermia e calor** em prova, lesões por sobrecarga e a **hiponatremia** (beber demais em
prova longa). O Toada já tem várias travas que servem (energia disponível baixa, padrões de risco do relógio, triagem).

### Cited Findings
- Harris et al. 2017: incidência de **2,4 por 100 mil em homens vs 0,74 em mulheres**; **85% homens**; **18,6 por 100 mil em homens com 60 anos ou mais**; das 61 autópsias, **44% com doença cardiovascular relevante**, sobretudo aterosclerose coronária e cardiomiopatia — [Healio](https://www.healio.com/news/cardiology/20170918/death-cardiac-arrest-not-rare-during-triathlons)
- Ironman Italia 2017–2019 (10.653 largadas, 472 atendimentos): **3,3%** dos que largaram precisaram de atendimento; lesão de 4,09 por 1.000 h no longo vs 1,75 no olímpico/meio; **~68% sistêmicos** (exaustão muscular, hipotermia, desidratação, pressão), só ~10% trauma agudo; mulheres com taxa maior (47 vs 31,3 por 1.000); sem diferença por idade (p = 0,6) — [PMC8851118](https://pmc.ncbi.nlm.nih.gov/articles/PMC8851118)
- Consenso do COI sobre REDs (Mountjoy et al., BJSM 2023): prevalência estimada de **15% a 80%** conforme o esporte; só **20%** dos estudos de 2018–2022 incluíram homens, e o limiar de energia para sintomas nos homens pode ser mais baixo; sinais nos homens: libido baixa e menos ereções matinais; consequências: alterações hormonais, osso fraco e fratura por estresse, imunidade baixa, ferro baixo, alterações do ritmo cardíaco, sono, depressão e transtorno alimentar; desempenho: mais lesão e doença, recuperação lenta, menos força e resistência — [BMJ Group](https://bmjgroup.com/prolonged-mismatch-between-calories-eaten-and-burned-may-be-putting-many-athletes-at-risk-of-reds/); [PubMed 37752011](https://pubmed.ncbi.nlm.nih.gov/37752011/)
- O mesmo consenso: a ferramenta **REDs CAT2** (semáforo verde/amarelo/laranja/vermelho); **excluir baixa energia e baixo carboidrato antes de diagnosticar overtraining**, porque os sintomas se sobrepõem; composição corporal com cuidado e sem menores de 18 — [BMJ Group](https://bmjgroup.com/prolonged-mismatch-between-calories-eaten-and-burned-may-be-putting-many-athletes-at-risk-of-reds/)
- Hiponatremia em ultradistância: estudos clássicos no Ironman (diagnóstico e prevenção) — [PubMed 10378907](https://pubmed.ncbi.nlm.nih.gov/10378907/); [PubMed 10695851](https://pubmed.ncbi.nlm.nih.gov/10695851/) (títulos conferidos; números não)
- Revisão sobre o impacto do treino e da prova de triatlo na saúde geral (2014) — [PubMed 25292108](https://pubmed.ncbi.nlm.nih.gov/25292108/) (título conferido; resumo não)

### Inferences
- O alerta de energia disponível baixa do Toada (2.12) é exatamente a ferramenta certa para o volume de um Ironman (10–20 h por semana); o ponto é que, com volume alto, o gasto do exercício precisa ser bem estimado (a Polar ajuda, 17.09).
- A meta de água do Toada (4.02) com teto é coerente com o risco de hiponatremia (beber pela sede, sem exagerar); a sugestão de sal (4.04) existe só com treino longo ou calor, o que se aplica ao triatlo.
- Para homens 40+ que vão a prova longa, uma triagem cardiológica antes de começar (consulta e, se indicado, teste de esforço) seria a orientação coerente com os dados de Harris; a triagem do Toada (1.06) já manda ao médico quem tem sinal, mas pode precisar de uma regra para "prova de longa distância + idade".

### Gaps
- Não consegui ler números de lesões por sobrecarga em triatletas (local mais comum, incidência por 1.000 h de treino); PubMed bloqueado.
- Incidência de hiponatremia no Ironman: títulos achados, números não lidos.
- Evidência sobre fibrilação atrial em atletas de endurance veteranos não foi buscada nesta rodada.

## 8. Amadores e veteranos (faixas etárias)

### Takeaway
O desempenho de amadores no Ironman fica **estável dos 25 aos 44 anos** e cai a partir dos **45–49**; há aumento
progressivo de participantes nas faixas mais velhas. O app precisa lidar com quem tem trabalho, família e 8–15 h por
semana, com mais risco cardíaco a partir dos 40–60 e recuperação mais lenta.

### Cited Findings
- Puccinelli et al. (Sports Med Health Sci 2023; Ironman Havaí 2003–2019, os 5 mais rápidos de cada faixa): **sem diferença de tempo entre 25–29 e 40–44**; o declínio começa em **45–49** (mais lento que 35–39, nos dois sexos); "a queda pela idade só foi significativa depois dos 45 anos"; aumento progressivo de americanos nas faixas mais velhas — [PMC10918356](https://pmc.ncbi.nlm.nih.gov/articles/PMC10918356)
- Risco de morte/parada cardíaca sobe muito com a idade nos homens (18,6 por 100 mil acima de 60) — [Healio](https://www.healio.com/news/cardiology/20170918/death-cardiac-arrest-not-rare-during-triathlons)

### Inferences
- A afirmação de que "a maioria dos amadores do Ironman tem 35–55 anos" é consenso do meio, mas **não foi confirmada** com fonte nesta rodada.
- Para veteranos, a musculação (já presente no Toada) ganha peso por massa muscular e osso; a recuperação (VFC, sono, 17.12) também.

### Gaps
- Distribuição etária oficial dos participantes do Ironman (não achei dado aberto do próprio Ironman; o estudo acima só analisa os mais rápidos).
- Não busquei estudos de recuperação mais lenta em veteranos de endurance.

## Resumo: elementos que um app de triatlo precisa (para comparar com o Toada)

### Takeaway
Lista densa dos elementos, com o grau de evidência e onde o Toada está. "Sim", "parcial" ou "não" são leitura minha da
lista de funcionalidades.

### Cited Findings
- Prova-alvo com data, plano de trás para frente, polimento de ~2 semanas (−41 a 60% de volume, mesma intensidade e frequência) — evidência boa (meta-análise) — [PubMed 17762369](https://pubmed.ncbi.nlm.nih.gov/17762369/) — Toada: **não** (só deload da musculação)
- Distribuição de intensidade com ~80% em baixa; polarizado ou pirâmide, diferença pequena — evidência boa — [PMC11329428](https://pmc.ncbi.nlm.nih.gov/articles/PMC11329428/) — Toada: **parcial** (zonas pela fala, sem a distribuição semanal por zona)
- Natação: planejar, registrar, CSS, ritmo por 100 m, segurança em águas abertas — risco concentrado na natação — [Healio](https://www.healio.com/news/cardiology/20170918/death-cardiac-arrest-not-rare-during-triathlons); [PMC10875687](https://pmc.ncbi.nlm.nih.gov/articles/PMC10875687/) — Toada: **não**
- Sessão combinada bike → corrida e transições — prática universal, evidência fraca de ganho — [PMC6571801](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571801) — Toada: **não**
- Carga somada das modalidades por um método só, com subjetivo + objetivo — consenso — [PMC6571715](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571715) — Toada: **sim** (sRPE), sem natação e sem visão por modalidade
- Zonas por potência/ritmo/CSS e testes de limiar — prática padrão — [PMC10875687](https://pmc.ncbi.nlm.nih.gov/articles/PMC10875687/) — Toada: **parcial** (potência importada; sem testes de limiar)
- Força pesada + pliometria — evidência moderada (economia) — [PMC11052887](https://pmc.ncbi.nlm.nih.gov/articles/PMC11052887) — Toada: **sim** (a musculação), sem o protocolo de endurance
- VFC e bem-estar diário contra a linha de base — evidência razoável — [PMC6571715](https://pmc.ncbi.nlm.nih.gov/articles/PMC6571715) — Toada: **sim** (17.12, 17.16)
- Energia disponível baixa/REDs, inclusive em homens — consenso COI 2023 — [BMJ Group](https://bmjgroup.com/prolonged-mismatch-between-calories-eaten-and-burned-may-be-putting-many-athletes-at-risk-of-reds/) — Toada: **sim** (2.12)
- Distâncias de prova: Ironman tem maratona (42,2 km) e 180 km de bike; meio Ironman, 21,1 km — Toada: corrida limitada a 21 km fora do Modo profissional (15.12), ou seja, serve até o meio Ironman na corrida, não ao Ironman

### Inferences
- O Toada cobre bem a **parte de saúde, nutrição, força e recuperação**, que é onde os apps de triatlo costumam ser fracos; e cobre mal a **parte específica do esporte**: natação, prova com data/polimento, sessão combinada, testes de limiar e zonas de ritmo/potência, gravação por GPS e integrações além da Polar (Garmin domina o triatlo; conhecimento geral, não conferido aqui).

### Gaps
- Participação de mercado dos relógios entre triatletas (Garmin vs Polar etc.) não pesquisada aqui.
