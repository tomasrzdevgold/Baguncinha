-- ============================================================
-- BAGUNCINHA - CONSULTAS SQL
-- Organizadas por tela do sistema.
-- ============================================================

-- ============================================================
-- TELA: CADASTRO
-- ============================================================

-- Criar uma conta nova
INSERT INTO users (name, document, email, birth_date, password)
VALUES ('Fernanda Costa', '55566677788', 'fernanda@email.com', '2002-09-15', 'hash_senha_fernanda');


-- ============================================================
-- TELA: LOGIN
-- Nao tem tabela propria: so confere email + senha em users.
-- Se devolver uma linha, o login esta certo; se nao, esta errado.
-- (No sistema real a aplicacao compara o hash da senha.)
-- ============================================================
SELECT id, name
FROM users
WHERE email = 'tomas@email.com'
  AND password = 'hash_senha_tomas';


-- ============================================================
-- TELA: HOME
-- ============================================================

-- Nome do usuario logado ("Bem-vindo a Baguncinha, <nome>")
SELECT name
FROM users
WHERE id = 1;

-- Eventos que o usuario CRIOU e ainda vao acontecer
SELECT id, name, event_date, event_time, city
FROM events
WHERE organizer_id = 1
  AND event_date >= CURRENT_DATE
ORDER BY event_date;

-- Eventos para os quais o usuario FOI CONVIDADO e ainda vao acontecer
-- JOIN = junta duas tabelas usando a chave estrangeira
SELECT e.id, e.name, e.event_date, e.event_time, i.response
FROM invites i
JOIN events e ON e.id = i.event_id
WHERE i.guest_id  = 1
  AND i.is_active = TRUE
  AND e.event_date >= CURRENT_DATE
ORDER BY e.event_date;

-- "Eventos ja realizados" (que o usuario criou ou foi convidado)
SELECT name, event_date, city
FROM events
WHERE event_date < CURRENT_DATE
  AND (organizer_id = 1
       OR id IN (SELECT event_id FROM invites WHERE guest_id = 1))
ORDER BY event_date DESC;


-- ============================================================
-- TELA: EVENTOS NA SUA REGIAO (recomendacao - B.2)
-- ============================================================
SELECT name, event_date, event_time, address
FROM events
WHERE city  = 'Sao Paulo'
  AND state = 'SP'
  AND event_date >= CURRENT_DATE
ORDER BY event_date;

-- Com barra de pesquisa: LIKE busca um pedaco do nome
-- (o % significa "qualquer coisa antes/depois")
SELECT name, event_date, city
FROM events
WHERE name LIKE '%Churrasco%'
  AND event_date >= CURRENT_DATE;


-- ============================================================
-- TELA: CRIAR EVENTO
-- ============================================================

-- Criar o evento (organizer_id = quem esta logado)
INSERT INTO events (organizer_id, name, event_date, event_time, address, city, state,description, image, people_limit)
VALUES (1, 'Festa de Formatura', '2027-02-10', '20:00',
        'Rua Augusta, 500 - Consolacao', 'Sao Paulo', 'SP',
        'Comemoracao da turma', 'img/formatura.png', 40);

-- C.5 - Conferir se a data digitada NAO esta no passado.
-- CASE funciona como um "se / senao". Troque a data pela digitada.
SELECT CASE
         WHEN DATE '2026-12-20' >= CURRENT_DATE THEN 'VALID DATE'
         ELSE 'INVALID DATE - event in the past'
       END AS result;


-- ============================================================
-- TELA: EVENTO (dados do evento)
-- ============================================================
SELECT e.name,
       e.event_date,
       e.event_time,
       e.description,
       e.image,
       e.address,
       e.people_limit,
       u.name AS organizer
FROM events e
JOIN users u ON u.id = e.organizer_id
WHERE e.id = 1;


-- ============================================================
-- TELA: CONVITE (quem recebe o link)
-- ============================================================

-- C.10 / C.13 - Abrir o convite pelo token do link.
-- Se nao devolver nenhuma linha, o link e invalido (ou o convite foi removido porque o evento foi apagado).
SELECT i.id AS invite_id,
       i.response,
       i.is_active,
       e.name AS event_name,
       e.event_date,
       e.event_time,
       e.address,
       u.name AS organizer
FROM invites i
JOIN events e ON e.id = i.event_id
JOIN users  u ON u.id = e.organizer_id
WHERE i.token = 'tk-churras-ana-001';

-- C.11 - Convidado responde (YES, NO ou MAYBE).
-- Para mudar a resposta depois e o mesmo comando.
UPDATE invites
SET response     = 'YES',
    responded_at = CURRENT_TIMESTAMP
WHERE token = 'tk-aniver-carla-007';

-- Criar um convite novo (o token e gerado pela aplicacao)
INSERT INTO invites (event_id, guest_id, token)
VALUES (3, 4, 'tk-jogos-carla-012');


-- ============================================================
-- TELA: RELATORIO DE PRESENCA (A.8)
-- ============================================================

-- Lista completa de convidados do evento e o que cada um respondeu
SELECT u.name,
       i.response,
       i.responded_at
FROM invites i
JOIN users u ON u.id = i.guest_id
WHERE i.event_id  = 1
  AND i.is_active = TRUE
ORDER BY i.response, u.name;

-- So quem CONFIRMOU presenca
SELECT u.name, i.responded_at
FROM invites i
JOIN users u ON u.id = i.guest_id
WHERE i.event_id  = 1
  AND i.response  = 'YES'
  AND i.is_active = TRUE
ORDER BY u.name;

-- Quem ainda NAO respondeu
-- (IS NULL e a forma de testar "vazio"; "= NULL" nao funciona)
SELECT u.name
FROM invites i
JOIN users u ON u.id = i.guest_id
WHERE i.event_id  = 1
  AND i.response IS NULL
  AND i.is_active = TRUE;

-- Resumo: quantas pessoas responderam cada opcao
-- GROUP BY agrupa as linhas iguais; COUNT conta quantas sao.
SELECT response,
       COUNT(*) AS total
FROM invites
WHERE event_id  = 1
  AND is_active = TRUE
GROUP BY response;

-- A.7 - Vagas: limite do evento x confirmados.
-- (Duas consultas simples; a aplicacao compara os dois numeros.)
SELECT people_limit FROM events WHERE id = 1;

SELECT COUNT(*) AS confirmed
FROM invites
WHERE event_id  = 1
  AND response  = 'YES'
  AND is_active = TRUE;


-- ============================================================
-- ORGANIZADOR: REGRAS DE ALTERACAO
-- ============================================================

-- C.12 - Remover um convidado (nao apaga a linha, so desativa)
UPDATE invites
SET is_active = FALSE
WHERE event_id = 1
  AND guest_id = 4;

-- C.7 - Alterar data e horario do evento.
-- O WHERE garante duas regras de uma vez:
--   1) so o organizador (organizer_id) consegue alterar
--   2) so se faltarem mais de 7 dias
-- No PostgreSQL, "data - data" devolve a quantidade de dias.
-- Se a regra nao for atendida, o UPDATE nao altera nenhuma linha.
UPDATE events
SET event_date = '2026-12-21',
    event_time = '19:00'
WHERE id = 1
  AND organizer_id = 1
  AND (event_date - CURRENT_DATE) > 7;

-- C.7 - Consultar se o evento ainda pode ser alterado
SELECT name,
       event_date,
       (event_date - CURRENT_DATE) AS days_left,
       CASE
         WHEN (event_date - CURRENT_DATE) > 7  THEN 'CAN CHANGE'
         WHEN (event_date - CURRENT_DATE) >= 1 THEN 'CAN CHANGE UNTIL 24H BEFORE'
         ELSE 'CHANGE BLOCKED'
       END AS situation
FROM events
WHERE id = 1;

-- Editar outros dados do evento (descricao, limite...)
UPDATE events
SET description  = 'Churrasco com piscina! Traga toalha.',
    people_limit = 25
WHERE id = 1
  AND organizer_id = 1;


-- ============================================================
-- EXCLUSAO (C.8 e C.9)
-- ============================================================

-- Somente o organizador exclui o evento (organizer_id no WHERE).
-- Por causa do ON DELETE CASCADE, os convites do evento sao
-- apagados junto, e os links deles param de funcionar.
DELETE FROM events
WHERE id = 4
  AND organizer_id = 1;

-- Conferindo: os convites do evento 4 sumiram
SELECT * FROM invites WHERE event_id = 4;

-- Conferindo: o link do convite apagado nao devolve mais nada
SELECT * FROM invites WHERE token = 'tk-karaoke-ana-010';