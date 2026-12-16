-- Kit da Central (ADR 0022): grava (ou troca) o dono da Central. Vai num PR do repositório -sistema da empresa, com
--   "dono" no título; nunca num segredo do GitHub nem numa variável do n8n (fluxo, seção 6).
-- O que é: chama central_entrada.dono_definir. Se já havia outro dono, ele sai: as sessões, os aparelhos lembrados, as
--   chaves de acesso e os códigos de recuperação dele (o registro guarda a troca).
-- Quem usa: o dono, uma vez; depois ele entra pela Central: Entrar → Código → Ativar o Face ID → Códigos de recuperação.
-- Pode rodar de novo sem problema: com o mesmo e-mail, não muda nada (só o nome, se vier).
-- Na empresa: copie com o próximo número livre do sql/ e troque o e-mail e o nome de exemplo pelos do dono.
--   O repositório é público em várias empresas: se o -sistema for público, confira com o Jean antes de pôr o e-mail real.
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '60s';

SELECT central_entrada.dono_definir('ana@exemplo.com.br', 'Ana');   -- TROQUE: o e-mail e o primeiro nome do dono
