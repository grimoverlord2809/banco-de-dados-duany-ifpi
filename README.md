# Trabalho prático: o banco de dados da cantina da escola

Projeto desenvolvido para a disciplina **Banco de Dados**, com o objetivo de criar e manipular, no PostgreSQL, um banco de dados para controlar os produtos, preços, estoques, categorias e fornecedores de uma cantina escolar.

## Informações do trabalho

- **Disciplina:** Banco de Dados
- **Turma:** 286
- **Professor:** Prof. Me. Duany Dreyton
- **SGBD utilizado:** PostgreSQL 18
- **Interface utilizada:** `psql`
- **Banco criado:** `cantina`
- **Prazo indicado no enunciado:** 12/11/2026

## Integrantes

1. **ANA LEE DE CARVALHO ALVES** — Matrícula: `2026111MTDS0027`
2. **VALDENEY SOUSA AMARAL** — Matrícula: `2026111MTDS0059`

> **Observação:** o relatório registra a execução do trabalho individualmente por Valdeney Sousa Amaral, embora a capa e o arquivo SQL apresentem os dois integrantes acima.

## Sobre o projeto

O trabalho simula a organização de uma cantina que anteriormente controlava produtos, preços e estoque em um caderno. O banco de dados foi desenvolvido para evitar rasuras, perda de informações e inconsistências nos registros.

Durante o desenvolvimento foram praticados:

- conexão ao PostgreSQL pelo terminal;
- criação e seleção de bancos de dados;
- uso do `psql` e de seus metacomandos;
- escolha e teste de tipos de dados;
- criação de tabelas;
- chaves primárias e identidades geradas automaticamente;
- inserção, consulta, atualização e exclusão de registros;
- filtros com `WHERE`, ordenação com `ORDER BY`, `LIKE`, `AND` e `IN`;
- chaves estrangeiras e integridade referencial;
- consultas com `JOIN`;
- transações com `BEGIN` e `ROLLBACK`;
- uso de `RETURNING` com os valores `old` e `new`;
- testes de erros e validação do estado final do banco.

## Arquivos do projeto

| Arquivo | Descrição |
|---|---|
| [`cantina.sql`](cantina.sql) | Script SQL com os comandos executados em ordem, incluindo erros propositalmente comentados e as consultas finais. |
| [`relatorio-cantina.pdf`](relatorio-cantina.pdf) | Relatório do trabalho com as etapas, explicações, resultados, desafios e autoavaliação. |
| [`Trabalho prático_ o banco de dados da cantina da escola.pdf`](Trabalho%20prático_%20o%20banco%20de%20dados%20da%20cantina%20da%20escola.pdf) | Tutorial e enunciado utilizado como referência. |

## Conceitos iniciais

### O que é um SGBD?

Um Sistema de Gerenciamento de Banco de Dados é o software responsável por armazenar, organizar e administrar dados. Ele permite criar tabelas, inserir e consultar registros, alterar informações e aplicar regras para manter a consistência do banco.

Neste trabalho, o PostgreSQL atua como SGBD. Ele verifica regras como `NOT NULL`, tipos de dados, chaves primárias e chaves estrangeiras.

### O que é o `psql`?

O `psql` é o cliente de linha de comando do PostgreSQL. Ele permite conectar-se ao servidor, executar comandos SQL e consultar informações sobre bancos, tabelas e estruturas.

### SQL e metacomandos

Um comando SQL é interpretado pelo servidor PostgreSQL e atua sobre o banco, por exemplo:

```sql
SELECT * FROM produtos;
```

Um metacomando é interpretado pelo próprio `psql`. Ele começa com uma barra invertida e controla ou consulta a sessão, por exemplo:

```text
\dt
```

Metacomandos utilizados no trabalho:

| Metacomando | Função |
|---|---|
| `\l` | Lista os bancos de dados. |
| `\c cantina` | Conecta ao banco `cantina`. |
| `\dt` | Lista as tabelas do banco atual. |
| `\d produtos` | Mostra a estrutura da tabela `produtos`. |
| `\?` | Lista os metacomandos disponíveis. |
| `\h UPDATE` | Mostra a ajuda sobre o comando `UPDATE`. |
| `\q` | Sai do `psql`. |
| `\r` | Limpa um comando que ainda não foi finalizado. |

## Etapas desenvolvidas

### Etapa 1 — Organização

Nesta etapa foram definidos os integrantes, o relatório e o arquivo `cantina.sql`. Também foram revisados os conceitos de SGBD, `psql`, SQL e metacomandos.

O arquivo SQL recebeu um cabeçalho com o título do trabalho, a disciplina, a turma, o professor e os integrantes.

### Etapa 2 — Conexão e criação do banco

Foi utilizada a conexão inicial:

```bash
psql -U postgres
```

Em seguida, o banco foi criado e selecionado:

```sql
CREATE DATABASE cantina;
```

```text
\c cantina
```

Também foram testados os efeitos do ponto e vírgula e a mudança dos prompts:

- `postgres=#`: conectado ao banco `postgres` e pronto para receber um comando;
- `cantina=#`: conectado ao banco `cantina`;
- `cantina-#`: comando ainda não finalizado, normalmente por falta do ponto e vírgula;
- `cantina=*#`: existe uma transação aberta com alterações pendentes.

A opção `-d` indica o banco de destino. Portanto, o comando abaixo já abre o `psql` conectado ao banco correto:

```bash
psql -U postgres -d cantina
```

Ao final desta etapa, o banco `cantina` ainda não possuía tabelas.

### Etapa 3 — Planejamento e teste dos tipos de dados

Foi criada a tabela temporária `teste_cantina` para testar tipos, limites e valores inválidos:

| Coluna | Tipo utilizado | Finalidade |
|---|---|---|
| `id` | `INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY` | Identificador automático e único. |
| `nome` | `VARCHAR(20) NOT NULL` | Nome do produto com limite de caracteres. |
| `preco` | `NUMERIC(5, 2)` | Valor decimal com precisão e duas casas decimais. |
| `estoque` | `SMALLINT` | Quantidade inteira dentro de uma faixa limitada. |
| `a_venda` | `BOOLEAN DEFAULT TRUE` | Indica se o produto está à venda. |
| `validade` | `DATE` | Armazena somente a data. |
| `reabastecido_em` | `TIME` | Armazena somente o horário. |

Foram inseridos dois produtos válidos: Coxinha e Suco de laranja. Depois foram testados três erros:

1. **Nome maior que 20 caracteres:** o valor foi recusado por ultrapassar `VARCHAR(20)`.
2. **Estoque igual a 40000:** o valor foi recusado porque está fora da faixa do `SMALLINT`.
3. **Preço igual a 1000.00:** o valor foi recusado porque não cabe em `NUMERIC(5,2)`. Nesse tipo, dois dos cinco dígitos ficam reservados para as casas decimais.

Também foi comparada a soma de um tipo aproximado com a de um tipo exato:

```text
0.1::DOUBLE PRECISION + 0.2::DOUBLE PRECISION = 0.30000000000000004
0.1::NUMERIC + 0.2::NUMERIC                     = 0.3
```

Por isso, `NUMERIC` é mais adequado para preços: representa valores decimais com precisão, enquanto `REAL` e `DOUBLE PRECISION` podem apresentar pequenas diferenças de arredondamento.

Ao final, a tabela de teste foi removida com:

```sql
DROP TABLE teste_cantina;
```

### Etapa 4 — Tabela `produtos` e chave primária

Foi criada a tabela principal do projeto:

```sql
CREATE TABLE produtos (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(80) NOT NULL,
    preco NUMERIC(6, 2) NOT NULL,
    estoque INTEGER NOT NULL DEFAULT 0
);
```

Características da tabela:

- `id` é a chave primária;
- o `id` é gerado automaticamente pelo PostgreSQL;
- `nome`, `preco` e `estoque` são obrigatórios;
- o estoque recebe `0` por padrão quando não informado;
- o preço é armazenado com duas casas decimais.

Foi testada uma inserção informando manualmente o `id`. O PostgreSQL recusou a operação porque a coluna foi definida como `GENERATED ALWAYS AS IDENTITY`. A chave primária não pode ser repetida nem nula, pois precisa identificar cada produto sem ambiguidade.

### Etapa 5 — Inserção, consulta e remoção de produtos

Foram inseridos inicialmente dez produtos:

| ID | Produto | Preço inicial | Estoque |
|---:|---|---:|---:|
| 1 | Suco de laranja | 5,00 | 20 |
| 2 | Água mineral | 2,50 | 30 |
| 3 | Refrigerante lata | 4,50 | 24 |
| 4 | Coxinha | 6,00 | 15 |
| 5 | Pão de queijo | 3,50 | 40 |
| 6 | Esfirra de carne | 5,50 | 12 |
| 7 | Brigadeiro | 2,00 | 25 |
| 8 | Bolo de chocolate | 4,00 | 10 |
| 9 | Paçoca | 1,50 | 50 |
| 10 | Salada de frutas | 7,00 | 8 |

Foram realizadas seis consultas:

| Consulta | Filtro ou ordenação | Resultado |
|---:|---|---|
| 1 | Nome exatamente igual a `Coxinha` | 1 produto |
| 2 | Preço maior que `5.00` | Coxinha, Esfirra de carne e Salada de frutas |
| 3 | Estoque menor que `15` | Esfirra de carne, Bolo de chocolate e Salada de frutas |
| 4 | Preço menor que `5.00` e estoque maior que `20` | Água mineral, Refrigerante lata, Pão de queijo, Brigadeiro e Paçoca |
| 5 | Nome iniciado por `B` usando `LIKE 'B%'` | Brigadeiro e Bolo de chocolate |
| 6 | Preço decrescente e nome crescente em caso de empate | 10 produtos ordenados |

Antes da exclusão, foi conferido o produto de `id = 3`. Em seguida, o Refrigerante lata foi removido:

```sql
DELETE FROM produtos WHERE id = 3;
```

O comando respondeu `DELETE 1`, deixando nove produtos. O próximo identificador não reutiliza o número 3. Além disso, uma tentativa de inserção com categoria inválida consumiu o número 11; por isso, a Tapioca recebeu o `id` 12 na Etapa 8.

### Etapa 6 — Categorias e chave estrangeira

Foi criada a tabela `categorias`:

```sql
CREATE TABLE categorias (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(50) NOT NULL
);
```

Categorias cadastradas:

| ID | Categoria |
|---:|---|
| 1 | Bebidas |
| 2 | Salgados |
| 3 | Doces |
| 4 | Frutas |

Depois, a tabela `produtos` recebeu a chave estrangeira:

```sql
ALTER TABLE produtos
ADD COLUMN categoria_id INTEGER REFERENCES categorias (id);
```

A relação criada foi:

```text
produtos.categoria_id  ───────►  categorias.id
       chave estrangeira           chave primária
```

Como a coluna foi adicionada depois que os produtos já existiam e não recebeu valor padrão, todos os registros antigos começaram com `categoria_id = NULL`. Esses valores foram preenchidos na etapa seguinte com `UPDATE`.

Também foi testado o uso da categoria `99`, que não existe. O PostgreSQL recusou o registro por violação da restrição `produtos_categoria_id_fkey`, protegendo a integridade referencial.

### Etapa 7 — Atualizações com `UPDATE`

Os produtos foram associados às categorias:

| Produtos | Categoria | Resposta esperada |
|---|---|---:|
| IDs 1 e 2 | Bebidas (`1`) | `UPDATE 2` |
| IDs 4, 5 e 6 | Salgados (`2`) | `UPDATE 3` |
| IDs 7, 8 e 9 | Doces (`3`) | `UPDATE 3` |
| ID 10 | Frutas (`4`) | `UPDATE 1` |
| ID 3, já removido | Nenhuma alteração | `UPDATE 0` |

O preço dos salgados foi reajustado em R$ 0,50:

```sql
UPDATE produtos
SET preco = preco + 0.50
WHERE categoria_id = 2;
```

A Salada de frutas teve o estoque aumentado em 20 unidades e o preço alterado para R$ 7,50. O `RETURNING` mostrou:

| Produto | Estoque antes | Estoque depois | Preço antes | Preço depois |
|---|---:|---:|---:|---:|
| Salada de frutas | 8 | 28 | 7,00 | 7,50 |

Também foi testado um `UPDATE` sem `WHERE`, que dobraria o preço de todos os nove produtos. A operação foi executada dentro de uma transação e desfeita com `ROLLBACK`:

```sql
BEGIN;
UPDATE produtos SET preco = preco * 2;
ROLLBACK;
```

O teste demonstrou que `WHERE` define quais linhas serão alteradas e `SET` define os novos valores. `BEGIN` e `ROLLBACK` permitem testar operações arriscadas sem manter alterações indesejadas.

Por fim, foram testadas duas violações de chave estrangeira:

- apontar um produto para a categoria inexistente `99`;
- apagar a categoria `1` enquanto ela ainda era referenciada por produtos.

As duas operações foram recusadas pelo PostgreSQL.

O resultado foi conferido com `JOIN`, exibindo o nome do produto e o nome da categoria correspondente.

### Etapa 8 — Desafios

#### Desafio 1 — Produto sem categoria

Foi inserida a Tapioca com preço de R$ 6,00 e estoque 10, sem categoria. Como o `JOIN` utilizado é interno, a Tapioca não apareceu enquanto seu `categoria_id` era `NULL`.

Depois foi criada a categoria `Lanches naturais`, com `id = 5`, e a Tapioca foi associada a ela usando:

```sql
UPDATE produtos
SET categoria_id = 5
WHERE categoria_id IS NULL;
```

O `UPDATE` afetou uma linha. A Tapioca recebeu o `id = 12`, pois o número 11 havia sido consumido por uma tentativa de inserção recusada. O `JOIN` passou a exibir os dez produtos.

#### Desafio 2 — Remoção segura de uma categoria

Foi testada a remoção da categoria Frutas (`id = 4`) dentro de uma transação. Primeiro, a referência da Salada de frutas foi removida; depois, a categoria foi apagada; por fim, tudo foi desfeito:

```sql
BEGIN;
UPDATE produtos SET categoria_id = NULL WHERE categoria_id = 4;
DELETE FROM categorias WHERE id = 4;
ROLLBACK;
```

Foi necessário retirar a referência antes da exclusão porque uma categoria referenciada não pode ser apagada. O `ROLLBACK` restaurou a categoria e a ligação da Salada de frutas.

#### Desafio 3 — Aumento de 10% nos doces

Os preços dos doces foram reajustados em 10% com um único comando:

```sql
UPDATE produtos
SET preco = preco * 1.10
WHERE categoria_id = 3
RETURNING nome,
          old.preco AS preco_antes,
          new.preco AS preco_depois;
```

| Produto | Preço antes | Preço depois |
|---|---:|---:|
| Brigadeiro | 2,00 | 2,20 |
| Bolo de chocolate | 4,00 | 4,40 |
| Paçoca | 1,50 | 1,65 |

O resultado foi `UPDATE 3` e o reajuste permaneceu gravado.

#### Desafio 4 — Fornecedores (opcional)

Como atividade opcional, foi criada a tabela `fornecedores` com dois registros:

| ID | Fornecedor |
|---:|---|
| 1 | Distribuidora Central |
| 2 | Padaria Sabor |

A tabela `produtos` recebeu a coluna `fornecedor_id` como chave estrangeira. Em seguida, todos os dez produtos foram associados a um fornecedor e a relação foi conferida com `JOIN`.

## Estado final do banco

Ao final do trabalho, o banco deve apresentar:

- **10 produtos**;
- **5 categorias**;
- **0 produtos sem categoria**;
- **2 fornecedores**, caso o desafio opcional tenha sido executado;
- produtos com IDs `1`, `2`, `4` a `10` e `12`.

### Produtos finais

| ID | Produto | Preço final | Estoque | Categoria |
|---:|---|---:|---:|---|
| 1 | Suco de laranja | 5,00 | 20 | Bebidas |
| 2 | Água mineral | 2,50 | 30 | Bebidas |
| 4 | Coxinha | 6,50 | 15 | Salgados |
| 5 | Pão de queijo | 4,00 | 40 | Salgados |
| 6 | Esfirra de carne | 6,00 | 12 | Salgados |
| 7 | Brigadeiro | 2,20 | 25 | Doces |
| 8 | Bolo de chocolate | 4,40 | 10 | Doces |
| 9 | Paçoca | 1,65 | 50 | Doces |
| 10 | Salada de frutas | 7,50 | 28 | Frutas |
| 12 | Tapioca | 6,00 | 10 | Lanches naturais |

### Consultas de conferência

As consultas finais utilizadas foram:

```sql
SELECT count(*) FROM produtos;
-- Resultado esperado: 10

SELECT count(*) FROM categorias;
-- Resultado esperado: 5

SELECT count(*)
FROM produtos
WHERE categoria_id IS NULL;
-- Resultado esperado: 0

SELECT produtos.id,
       produtos.nome,
       produtos.preco,
       produtos.estoque,
       categorias.nome AS categoria
FROM produtos
JOIN categorias ON produtos.categoria_id = categorias.id
ORDER BY produtos.id;
```

## Como executar

### Pré-requisitos

- PostgreSQL 18 instalado e em execução;
- usuário `postgres` configurado;
- acesso ao terminal ou ao SQL Shell (`psql`).

### Execução recomendada

1. Abra o terminal.
2. Conecte-se ao PostgreSQL:

   ```bash
   psql -U postgres
   ```

3. Crie o banco, caso ele ainda não exista:

   ```sql
   CREATE DATABASE cantina;
   ```

4. Saia ou conecte-se ao banco `cantina`:

   ```text
   \c cantina
   ```

5. Execute o script `cantina.sql` na ordem em que os comandos aparecem. No `psql`, é possível executar o arquivo com:

   ```text
   \i caminho/para/cantina.sql
   ```

   No Windows, um exemplo é:

   ```text
   \i 'C:/caminho/para/cantina.sql'
   ```

> O script contém comandos de teste e comandos que provocariam erros propositalmente. Esses comandos estão comentados com `--` para documentar os testes sem interromper a execução do caminho principal.

## Principais comandos SQL utilizados

| Comando | Uso no projeto |
|---|---|
| `CREATE DATABASE` | Criar o banco `cantina`. |
| `CREATE TABLE` | Criar as tabelas do projeto. |
| `ALTER TABLE` | Adicionar as colunas de relacionamento. |
| `INSERT INTO` | Cadastrar produtos, categorias e fornecedores. |
| `SELECT` | Consultar registros. |
| `WHERE` | Filtrar registros. |
| `ORDER BY` | Ordenar resultados. |
| `LIKE` | Procurar padrões em textos. |
| `IN` | Filtrar por uma lista de valores. |
| `IS NULL` | Encontrar valores ainda não preenchidos. |
| `UPDATE` | Alterar registros existentes. |
| `RETURNING` | Mostrar os registros alterados e valores antes/depois. |
| `DELETE` | Remover registros. |
| `JOIN` | Consultar dados relacionados em tabelas diferentes. |
| `BEGIN` | Iniciar uma transação. |
| `ROLLBACK` | Desfazer alterações da transação. |
| `DROP TABLE` | Remover a tabela temporária de testes. |

## Conclusão

O projeto demonstrou como um banco de dados relacional pode substituir o controle manual da cantina por uma estrutura organizada e protegida. As chaves primárias identificam os registros, as chaves estrangeiras preservam as relações entre tabelas e as restrições evitam dados inválidos.

Também foi possível verificar a importância de conferir o `WHERE` antes de executar um `UPDATE` ou `DELETE`, além de utilizar transações quando uma operação pode afetar muitos registros. Ao final, o banco ficou com os produtos classificados, preços atualizados, estoques conferidos e relacionamentos consistentes.
