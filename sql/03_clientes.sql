/* =====================================================================
   03 · CLIENTES
   Perguntas: quem é o cliente que mais compra online e o que ele compra?
   Quais clientes têm renda acima da média? Quem comprou numa promoção
   específica? Quais empresas entram no programa de fidelidade? Como
   segmentar clientes para uma ação de marketing?
   Técnicas: JOIN, subqueries (no WHERE, com IN, aninhadas), CASE, VIEW,
   CONCAT, REPLACE, FORMAT
   ===================================================================== */


-- 3.1 Cliente (pessoa física) que mais comprou online
SELECT
    c.CustomerKey           AS 'ID',
    c.FirstName             AS 'Primeiro nome',
    c.LastName              AS 'Sobrenome',
    SUM(o.SalesQuantity)    AS 'Total comprado'
FROM FactOnlineSales AS o
INNER JOIN DimCustomer AS c
    ON o.CustomerKey = c.CustomerKey
WHERE c.CustomerType = 'Person'
GROUP BY c.CustomerKey, c.FirstName, c.LastName
ORDER BY SUM(o.SalesQuantity) DESC;


-- 3.2 Top 10 produtos comprados por esse cliente (ID 7665, encontrado em 3.1)
SELECT TOP (10)
    p.ProductName           AS 'Produto',
    SUM(o.SalesQuantity)    AS 'Qtde comprada'
FROM FactOnlineSales AS o
INNER JOIN DimProduct AS p
    ON o.ProductKey = p.ProductKey
WHERE o.CustomerKey = 7665
GROUP BY p.ProductName
ORDER BY SUM(o.SalesQuantity) DESC;


-- 3.3 Quantidade comprada por sexo
SELECT
    c.Gender                AS 'Sexo',
    SUM(o.SalesQuantity)    AS 'Qtde comprada'
FROM FactOnlineSales AS o
INNER JOIN DimCustomer AS c
    ON o.CustomerKey = c.CustomerKey
WHERE c.Gender IS NOT NULL
GROUP BY c.Gender;


-- 3.4 Clientes pessoa física com renda anual acima da média
-- Aprendizado: na primeira tentativa filtrei 'Person' só na consulta
-- externa. Mas a média de pessoas físicas é diferente da média geral, então
-- o filtro também precisa estar dentro da subquery que calcula a média.
SELECT
    CustomerKey,
    FirstName,
    LastName,
    EmailAddress,
    YearlyIncome
FROM DimCustomer
WHERE CustomerType = 'Person'
  AND YearlyIncome > (
        SELECT AVG(YearlyIncome)
        FROM DimCustomer
        WHERE CustomerType = 'Person'   -- média: 57.305,78
      );


-- 3.5 Perfil de quem comprou na 'Asian Holiday Promotion' (subqueries aninhadas)
-- Aprendizado: as compras com cliente identificado estão em FactOnlineSales,
-- não em FactSales (que é por loja).
SELECT *
FROM DimCustomer
WHERE CustomerKey IN (
    SELECT CustomerKey
    FROM FactOnlineSales
    WHERE PromotionKey IN (
        SELECT PromotionKey
        FROM DimPromotion
        WHERE PromotionName = 'Asian Holiday Promotion'
    )
);


-- 3.6 Programa de fidelidade: empresas que compraram mais de 3.000
--     unidades de um mesmo produto
SELECT
    CustomerKey,
    CompanyName
FROM DimCustomer
WHERE CustomerKey IN (
    SELECT CustomerKey
    FROM FactOnlineSales
    GROUP BY CustomerKey, ProductKey
    HAVING SUM(SalesQuantity) > 3000
);


-- 3.7 Segmentação para ação de marketing (CASE com duas condições)
SELECT
    FirstName               AS 'Nome',
    Gender                  AS 'Sexo',
    TotalChildren           AS 'Qtde filhos',
    EmailAddress            AS 'E-mail',
    CASE
        WHEN Gender = 'F' AND TotalChildren >= 1 THEN 'Sorteio Mãe do Ano'
        WHEN Gender = 'M' AND TotalChildren >= 1 THEN 'Sorteio Pai do Ano'
        ELSE 'Caminhão de Prêmios'
    END                     AS 'Ação de marketing'
FROM DimCustomer;
GO


-- 3.8 VIEW de clientes pronta para consumo (nome completo, gênero por
--     extenso e renda formatada)
CREATE VIEW vwClientes AS
SELECT
    CONCAT(FirstName, ' ', LastName)                        AS 'Nome completo',
    REPLACE(REPLACE(Gender, 'M', 'Masculino'), 'F', 'Feminino') AS 'Gênero',
    EmailAddress                                            AS 'E-mail',
    FORMAT(YearlyIncome, 'C')                               AS 'Renda anual'
FROM DimCustomer;
GO
