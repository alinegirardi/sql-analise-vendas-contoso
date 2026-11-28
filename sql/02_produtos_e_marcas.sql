/* =====================================================================
   02 · PRODUTOS, CATEGORIAS E MARCAS
   Perguntas: quais cores e categorias vendem mais? Qual a participação
   de cada marca nas vendas? Como classificar as marcas pelo tamanho do
   portfólio?
   Técnicas: múltiplos JOINs, HAVING, subquery no FROM, CTE, VIEW,
   funções de janela (SUM OVER, PARTITION BY, RANK), CASE
   ===================================================================== */


-- 2.1 Cores mais vendidas
SELECT
    p.ColorName             AS 'Cor',
    SUM(fs.SalesQuantity)   AS 'Total vendido'
FROM FactSales AS fs
INNER JOIN DimProduct AS p
    ON fs.ProductKey = p.ProductKey
GROUP BY p.ColorName
ORDER BY SUM(fs.SalesQuantity) DESC;
-- Resultado: Black lidera (13,2 mi), seguida de White (10,9 mi) e Silver (9,7 mi)


-- 2.2 Cores com mais de 3 milhões de unidades vendidas
-- HAVING porque o filtro é sobre o resultado de uma agregação (SUM)
SELECT
    p.ColorName             AS 'Cor',
    SUM(fs.SalesQuantity)   AS 'Total vendido'
FROM FactSales AS fs
INNER JOIN DimProduct AS p
    ON fs.ProductKey = p.ProductKey
GROUP BY p.ColorName
HAVING SUM(fs.SalesQuantity) > 3000000
ORDER BY SUM(fs.SalesQuantity) DESC;
-- Resultado: 6 cores (Black, White, Silver, Grey, Red e Blue)


-- 2.3 Quantidade vendida por categoria
-- A relação FactSales → DimProductCategory não é direta: passa por
-- DimProduct e DimProductSubcategory (3 JOINs)
SELECT
    c.ProductCategoryName   AS 'Categoria',
    SUM(fs.SalesQuantity)   AS 'Total vendido'
FROM FactSales AS fs
INNER JOIN DimProduct AS p
    ON fs.ProductKey = p.ProductKey
INNER JOIN DimProductSubcategory AS s
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
INNER JOIN DimProductCategory AS c
    ON s.ProductCategoryKey = c.ProductCategoryKey
GROUP BY c.ProductCategoryName
ORDER BY SUM(fs.SalesQuantity) DESC;


-- 2.4 Portfólio por marca e subcategoria
SELECT
    p.BrandName                 AS 'Marca',
    s.ProductSubcategoryName    AS 'Subcategoria',
    COUNT(*)                    AS 'Qtde de produtos'
FROM DimProduct AS p
INNER JOIN DimProductSubcategory AS s
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
GROUP BY p.BrandName, s.ProductSubcategoryName
ORDER BY p.BrandName;


-- 2.5 Classificação das marcas pelo tamanho do portfólio (CASE)
-- A: mais de 500 produtos | B: entre 100 e 500 | C: menos de 100
SELECT
    BrandName               AS 'Marca',
    COUNT(*)                AS 'Qtde de produtos',
    CASE
        WHEN COUNT(*) > 500  THEN 'Categoria A'
        WHEN COUNT(*) >= 100 THEN 'Categoria B'
        ELSE 'Categoria C'
    END                     AS 'Categoria'
FROM DimProduct
GROUP BY BrandName;


-- 2.6 Máximo, mínimo e média de produtos por marca (subquery no FROM)
-- Toda subquery usada no FROM precisa de um apelido (aqui, T)
SELECT
    MAX(Quantidade)         AS 'Máximo',
    MIN(Quantidade)         AS 'Mínimo',
    AVG(Quantidade)         AS 'Média'
FROM (
    SELECT BrandName, COUNT(*) AS Quantidade
    FROM DimProduct
    GROUP BY BrandName
) AS T;


-- 2.7 Mesma lógica com CTE: maior quantidade de produtos de uma marca
WITH CTE_QtdeProdutosPorMarca AS (
    SELECT BrandName, COUNT(*) AS Quantidade
    FROM DimProduct
    GROUP BY BrandName
)
SELECT MAX(Quantidade) AS 'Máx. de produtos em uma marca'
FROM CTE_QtdeProdutosPorMarca;
GO


-- 2.8 VIEW base: quantidade e receita por marca/cor
CREATE VIEW vwProdutos AS
SELECT
    p.BrandName                 AS Marca,
    p.ColorName                 AS Cor,
    COUNT(*)                    AS Quantidade_Vendida,
    ROUND(SUM(fs.SalesAmount), 2) AS Receita_Total
FROM DimProduct AS p
INNER JOIN FactSales AS fs
    ON p.ProductKey = fs.ProductKey
GROUP BY p.BrandName, p.ColorName;
GO


-- 2.9 Participação (%) de cada marca no total vendido (funções de janela)
-- Ex.: A. Datum = 199.041 de 3.406.089 vendas = 5,84%
SELECT
    *,
    SUM(Quantidade_Vendida) OVER ()                     AS 'Qtde total vendida',
    SUM(Quantidade_Vendida) OVER (PARTITION BY Marca)   AS 'Total da marca',
    FORMAT(
        1.0 * SUM(Quantidade_Vendida) OVER (PARTITION BY Marca)
            / SUM(Quantidade_Vendida) OVER (),
        '0.00%')                                        AS '% Participação'
FROM vwProdutos
ORDER BY Marca;


-- 2.10 Ranking das combinações marca/cor da marca Contoso
SELECT
    Marca,
    Cor,
    Quantidade_Vendida,
    RANK() OVER (ORDER BY Quantidade_Vendida DESC) AS 'Rank'
FROM vwProdutos
WHERE Marca = 'Contoso';
