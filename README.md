# Análise de Vendas da Contoso com SQL Server

> 🇺🇸 **English summary:** SQL Server analysis of the Contoso Retail sample data warehouse (sales, products, customers and stores). It covers joins, aggregations, subqueries, CTEs, views, window functions (moving sums, running totals, MoM/YoY growth), business rules with CASE, and reusable stored procedures and functions.

Projeto de portfólio em que uso **SQL Server (T-SQL)** para responder perguntas de negócio sobre a **Contoso**, uma rede varejista fictícia de eletrônicos. A base usada é o *data warehouse* de exemplo da Microsoft (**ContosoRetailDW**), com tabelas fato (vendas em loja, vendas online, câmbio, planejamento estratégico) e dimensões (produto, cliente, loja, data, canal e promoção).

As consultas foram desenvolvidas durante a formação **SQL Impressionador** (Hashtag Treinamentos) e organizadas aqui como um estudo de caso, com comentários explicando o raciocínio e o que aprendi errando.

---

## 🎯 Perguntas de negócio

| # | Área | Pergunta | Arquivo |
|---|------|----------|---------|
| 1 | Vendas | Por quais canais a empresa vende mais? Como evolui o faturamento mês a mês? O realizado superou o orçado? | [`01_visao_geral_vendas.sql`](sql/01_visao_geral_vendas.sql) |
| 2 | Produtos | Quais cores e categorias vendem mais? Qual a participação de cada marca? | [`02_produtos_e_marcas.sql`](sql/02_produtos_e_marcas.sql) |
| 3 | Clientes | Quem mais compra? Quem tem renda acima da média? Quem participou de uma promoção? Como segmentar para marketing? | [`03_clientes.sql`](sql/03_clientes.sql) |
| 4 | Tempo | Como evoluem a abertura de lojas e a entrada de novos clientes? Qual o crescimento MoM e YoY? | [`04_indicadores_no_tempo.sql`](sql/04_indicadores_no_tempo.sql) |
| 5 | Regras de negócio | Descontos por classe, divisão de carga por rotas, tempo de atividade e porte das lojas | [`05_regras_de_negocio.sql`](sql/05_regras_de_negocio.sql) |
| 6 | Automação | Rotinas reutilizáveis: procedures e functions parametrizadas | [`06_objetos_reutilizaveis.sql`](sql/06_objetos_reutilizaveis.sql) |

## 📊 Principais achados

- **Loja física é o principal canal.** O canal *Store* responde por ~29,1 milhões de unidades, mais que o dobro do *Online* (~12,5 mi). *Reseller* (~7,3 mi) e *Catalog* (~4,5 mi) vêm em seguida.
- **Preto, branco e prata dominam.** *Black* lidera com 13,2 mi de unidades vendidas, seguida de *White* (10,9 mi) e *Silver* (9,7 mi). Só 6 cores passam de 3 milhões de unidades.
- **O realizado superou o planejado.** No planejamento estratégico, o cenário *Actual* (22,41 bi) ficou cerca de **6,5% acima** do *Budget* (21,04 bi).
- **Indicadores de crescimento prontos para dashboard.** Com uma tabela calendário criada do zero, montei a série de novos clientes com soma e média móvel de 3 meses, acumulado, acumulado no ano e crescimento **MoM** e **YoY**.

## 🛠️ Técnicas utilizadas

- **Consultas e filtros:** `SELECT`, `WHERE`, `IN`, `BETWEEN`, `TOP`, `IS NULL`
- **Agregação:** `GROUP BY`, `HAVING`, `SUM`, `COUNT`, `AVG`, `MIN`, `MAX`
- **Relacionamentos:** `INNER JOIN` e `LEFT JOIN` em cadeia (fato → produto → subcategoria → categoria)
- **Subqueries e CTEs:** no `WHERE`, com `IN`, aninhadas e no `FROM`; CTE com `WITH`
- **Funções de janela:** `SUM/AVG OVER`, `PARTITION BY`, `ROWS BETWEEN`, `ROW_NUMBER`, `RANK`, `LAG`
- **Lógica e tratamento de dados:** `CASE`, variáveis (`DECLARE`/`SET`), `WHILE`, `NULLIF`, `CONCAT`, `REPLACE`, `FORMAT`, `DATEDIFF`, `DATEADD`, `DATEFROMPARTS`
- **Objetos de banco:** `VIEW`, `PROCEDURE`, `FUNCTION` (escalar e que retorna tabela), `CREATE/ALTER TABLE`, `UPDATE`

## 💡 O que aprendi errando

Algumas lições que ficaram registradas nos comentários do código:

1. **Ordem dos meses.** Ordenar pelo nome do mês deixa a série em ordem alfabética (April, August...). A solução foi agrupar e ordenar também pela coluna numérica `CalendarMonth`.
2. **Filtro precisa estar no lugar certo.** Para achar clientes com renda acima da média de *pessoas físicas*, o filtro `CustomerType = 'Person'` tem que estar **também dentro da subquery** que calcula a média. Senão, a comparação é feita contra a média geral.
3. **Tabela certa para a pergunta certa.** Compras com cliente identificado estão em `FactOnlineSales`. `FactSales` é por loja e não tem o cliente.
4. **LEFT x INNER JOIN em séries temporais.** Partindo do calendário com `LEFT JOIN`, os meses sem nenhuma loja aberta continuam na série com zero. Com `INNER JOIN` eles sumiriam e distorceriam a soma móvel.
5. **Divisão segura.** `1.0 *` para não perder as casas decimais e `NULLIF(x, 0)` para não quebrar o cálculo de crescimento em meses sem base.

Esse olhar de "o resultado está certo mesmo?" vem da minha experiência com **qualidade de software (QA)** e com organização da informação na **Biblioteconomia**, e é o que me interessa levar para a área de dados.

## 📁 Estrutura

```
sql-analise-vendas-contoso/
├── README.md
├── sql/
│   ├── 01_visao_geral_vendas.sql
│   ├── 02_produtos_e_marcas.sql
│   ├── 03_clientes.sql
│   ├── 04_indicadores_no_tempo.sql
│   ├── 05_regras_de_negocio.sql
│   └── 06_objetos_reutilizaveis.sql
└── docs/
    └── guia-referencia-sql.md   ← meu resumo de comandos SQL com exemplos
```

## ▶️ Como reproduzir

1. Instale o **SQL Server** (Express ou Developer) e o **SQL Server Management Studio (SSMS)**.
2. Baixe e restaure o backup do **ContosoRetailDW**, banco de exemplo gratuito da Microsoft.
3. Abra os arquivos da pasta `sql/` no SSMS e execute as consultas por seção. O arquivo `04` cria um banco auxiliar chamado `Desafio`.

## 🚀 Próximos passos

- [ ] Dashboard em **Power BI** conectado às views criadas aqui (vendas por canal, participação por marca, novos clientes MoM/YoY)
- [ ] Bloco de **checagens de qualidade de dados**: nulos, duplicidades, chaves órfãs entre fato e dimensões, datas fora do intervalo
- [ ] Integração **SQL + Python** para automatizar a extração de indicadores

---

**Aline Girardi** · Analista de Dados & QA · [LinkedIn](https://www.linkedin.com/in/alinegirardi) · [GitHub](https://github.com/alinegirardi)
