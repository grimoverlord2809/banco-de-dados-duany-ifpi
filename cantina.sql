-- Trabalho prático: o banco de dados da cantina da escola
-- Disciplina: Banco de Dados - Turma 286
-- Professor: Prof. Me. Duany Dreyton
-- Integrantes:
-- VALDENEY SOUSA AMARAL - Matrícula: 2026111MTDS0059
-- ANA LEE DE CARVALHO ALVES - Matrícula: 2026111MTDS0027

-- Etapa 1
-- Esta etapa não tem comandos SQL.

-- Etapa 2
CREATE DATABASE cantina;

-- Etapa 3
CREATE TABLE teste_cantina (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(20) NOT NULL,
    preco NUMERIC(5, 2),
    estoque SMALLINT,
    a_venda BOOLEAN DEFAULT TRUE,
    validade DATE,
    reabastecido_em TIME
);

INSERT INTO teste_cantina (nome, preco, estoque, validade, reabastecido_em)
VALUES ('Coxinha', 6.00, 15, '2026-11-20', '08:00:00'),
       ('Suco de laranja', 5.00, 20, '2026-11-22', '08:15:00');

SELECT * FROM teste_cantina;

-- Erro proposital: nome com mais de 20 caracteres
-- INSERT INTO teste_cantina (nome)
-- VALUES ('Sanduíche natural de frango');

-- Erro proposital: SMALLINT fora da faixa
-- INSERT INTO teste_cantina (nome, estoque)
-- VALUES ('Estoque grande', 40000);

-- Erro proposital: NUMERIC(5,2) com dígitos demais
-- INSERT INTO teste_cantina (nome, preco)
-- VALUES ('Produto caro', 1000.00);

SELECT * FROM teste_cantina;

SELECT 0.1::DOUBLE PRECISION + 0.2::DOUBLE PRECISION AS aproximado,
       0.1::NUMERIC + 0.2::NUMERIC AS exato;

DROP TABLE teste_cantina;

-- Etapa 4
CREATE TABLE produtos (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(80) NOT NULL,
    preco NUMERIC(6, 2) NOT NULL,
    estoque INTEGER NOT NULL DEFAULT 0
);

-- Erro proposital: tentativa de informar manualmente uma coluna identity
-- INSERT INTO produtos (id, nome, preco, estoque)
-- VALUES (1, 'Suco de laranja', 5.00, 20);

SELECT * FROM produtos;

-- Etapa 5
INSERT INTO produtos (nome, preco, estoque)
VALUES ('Suco de laranja', 5.00, 20),
       ('Água mineral', 2.50, 30),
       ('Refrigerante lata', 4.50, 24),
       ('Coxinha', 6.00, 15),
       ('Pão de queijo', 3.50, 40),
       ('Esfirra de carne', 5.50, 12),
       ('Brigadeiro', 2.00, 25),
       ('Bolo de chocolate', 4.00, 10),
       ('Paçoca', 1.50, 50),
       ('Salada de frutas', 7.00, 8);

SELECT * FROM produtos ORDER BY id;

-- Consulta 1: nome exatamente igual a Coxinha
SELECT id, nome, preco FROM produtos
WHERE nome = 'Coxinha' ORDER BY id;

-- Consulta 2: preço maior que 5.00
SELECT id, nome, preco FROM produtos
WHERE preco > 5.00 ORDER BY id;

-- Consulta 3: estoque menor que 15
SELECT id, nome, estoque FROM produtos
WHERE estoque < 15 ORDER BY id;

-- Consulta 4: preço menor que 5.00 e estoque maior que 20
SELECT id, nome, preco, estoque FROM produtos
WHERE preco < 5.00 AND estoque > 20 ORDER BY id;

-- Consulta 5: nome iniciado pela letra B
SELECT id, nome FROM produtos
WHERE nome LIKE 'B%' ORDER BY id;

-- Consulta 6: preço decrescente e nome alfabético em caso de empate
SELECT id, nome, preco FROM produtos
ORDER BY preco DESC, nome ASC;

SELECT * FROM produtos WHERE id = 3;

DELETE FROM produtos WHERE id = 3;

SELECT * FROM produtos ORDER BY id;

-- Etapa 6
CREATE TABLE categorias (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(50) NOT NULL
);

INSERT INTO categorias (nome) VALUES
    ('Bebidas'),
    ('Salgados'),
    ('Doces'),
    ('Frutas');

SELECT * FROM categorias ORDER BY id;

ALTER TABLE produtos ADD COLUMN categoria_id INTEGER REFERENCES categorias (id);

SELECT id, nome, categoria_id FROM produtos ORDER BY id;

-- Erro proposital: categoria 99 não existe
-- INSERT INTO produtos (nome, preco, estoque, categoria_id)
-- VALUES ('Produto de teste', 1.00, 1, 99);

SELECT id, nome, categoria_id FROM produtos ORDER BY id;

-- Etapa 7
SELECT id, nome, categoria_id FROM produtos
WHERE id IN (1, 2) ORDER BY id;

UPDATE produtos
SET categoria_id = 1
WHERE id IN (1, 2);

SELECT id, nome, categoria_id FROM produtos
WHERE id IN (4, 5, 6) ORDER BY id;

UPDATE produtos
SET categoria_id = 2
WHERE id IN (4, 5, 6);

SELECT id, nome, categoria_id FROM produtos
WHERE id IN (7, 8, 9) ORDER BY id;

UPDATE produtos
SET categoria_id = 3
WHERE id IN (7, 8, 9);

SELECT id, nome, categoria_id FROM produtos
WHERE id = 10 ORDER BY id;

UPDATE produtos
SET categoria_id = 4
WHERE id = 10;

-- UPDATE 0 esperado: o produto de id 3 foi removido
SELECT id, nome, categoria_id FROM produtos
WHERE id = 3 ORDER BY id;

UPDATE produtos SET categoria_id = 1 WHERE id = 3;

SELECT id, nome, categoria_id FROM produtos ORDER BY id;

SELECT id, nome, preco FROM produtos
WHERE categoria_id = 2 ORDER BY id;

UPDATE produtos
SET preco = preco + 0.50
WHERE categoria_id = 2;

SELECT id, nome, preco FROM produtos
WHERE categoria_id = 2 ORDER BY id;

SELECT id, nome, preco, estoque FROM produtos
WHERE id = 10 ORDER BY id;

UPDATE produtos
SET estoque = estoque + 20,
    preco = 7.50
WHERE id = 10
RETURNING nome,
          old.estoque AS estoque_antes,
          new.estoque AS estoque_depois,
          old.preco AS preco_antes,
          new.preco AS preco_depois;

-- Teste de UPDATE sem WHERE, desfeito com ROLLBACK
-- BEGIN;
-- UPDATE produtos SET preco = preco * 2;
-- SELECT id, nome, preco FROM produtos ORDER BY id;
-- ROLLBACK;

SELECT id, nome, preco FROM produtos ORDER BY id;

-- Erro proposital: chave estrangeira 99 não existe
-- UPDATE produtos
-- SET categoria_id = 99
-- WHERE id = 1;

SELECT id, nome, categoria_id FROM produtos
WHERE categoria_id = 1 ORDER BY id;

-- Erro proposital: categoria 1 ainda é referenciada por produtos
-- DELETE FROM categorias WHERE id = 1;

SELECT produtos.nome AS produto,
       categorias.nome AS categoria
FROM produtos
JOIN categorias ON produtos.categoria_id = categorias.id
ORDER BY produtos.id;

-- Etapa 8
-- Desafio 1
INSERT INTO produtos (nome, preco, estoque)
VALUES ('Tapioca', 6.00, 10)
RETURNING id;

SELECT produtos.nome AS produto,
       categorias.nome AS categoria
FROM produtos
JOIN categorias ON produtos.categoria_id = categorias.id
ORDER BY produtos.id;

INSERT INTO categorias (nome) VALUES ('Lanches naturais');

UPDATE produtos
SET categoria_id = 5
WHERE categoria_id IS NULL;

SELECT produtos.nome AS produto,
       categorias.nome AS categoria
FROM produtos
JOIN categorias ON produtos.categoria_id = categorias.id
ORDER BY produtos.id;

-- Desafio 2: transação de teste, totalmente desfeita
-- BEGIN;
-- UPDATE produtos SET categoria_id = NULL WHERE categoria_id = 4;
-- DELETE FROM categorias WHERE id = 4;
-- SELECT * FROM categorias ORDER BY id;
-- SELECT id, nome, categoria_id FROM produtos ORDER BY id;
-- ROLLBACK;

-- Desafio 3
UPDATE produtos
SET preco = preco * 1.10
WHERE categoria_id = 3
RETURNING nome,
          old.preco AS preco_antes,
          new.preco AS preco_depois;

-- Desafio 4 (opcional): fornecedores
CREATE TABLE fornecedores (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(80) NOT NULL
);

INSERT INTO fornecedores (nome) VALUES
    ('Distribuidora Central'),
    ('Padaria Sabor');

ALTER TABLE produtos
ADD COLUMN fornecedor_id INTEGER REFERENCES fornecedores (id);

UPDATE produtos
SET fornecedor_id = 1
WHERE id IN (1, 2, 10);

UPDATE produtos
SET fornecedor_id = 2
WHERE id IN (4, 5, 6, 7, 8, 9, 12);

SELECT produtos.nome AS produto,
       fornecedores.nome AS fornecedor
FROM produtos
JOIN fornecedores ON produtos.fornecedor_id = fornecedores.id
ORDER BY produtos.id;

-- Etapa 9
SELECT count(*) FROM produtos;

SELECT count(*) FROM categorias;

SELECT count(*) FROM produtos WHERE categoria_id IS NULL;

SELECT produtos.id,
       produtos.nome,
       produtos.preco,
       produtos.estoque,
       categorias.nome AS categoria
FROM produtos
JOIN categorias ON produtos.categoria_id = categorias.id
ORDER BY produtos.id;
