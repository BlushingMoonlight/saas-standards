-- Kit da Central (ADR 0022): a emergência do dono (sem chave de acesso e sem nenhum código de recuperação).
-- O que é: chama central_entrada.reiniciar_dono, que apaga as chaves de acesso, os códigos de recuperação, as sessões e
--   os aparelhos lembrados do dono. O e-mail sozinho nunca faz isso: só este SQL, num PR do -sistema da empresa
--   (o GitHub do dono vira o último fator, ADR 0022, questão Q4).
-- Quem usa: o dono, só na emergência; depois ele entra de novo: e-mail, código e o Face ID.
-- Pode rodar de novo: sim, mas cada vez apaga de novo as chaves e os códigos do dono. Rode só quando precisar.
-- Na empresa: copie com o próximo número livre do sql/, no PR que pede o reinício.
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

SELECT central_entrada.reiniciar_dono();
