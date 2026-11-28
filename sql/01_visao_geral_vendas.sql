/* =====================================================================
   01 · VISÃO GERAL DE VENDAS
   Base: ContosoRetailDW (SQL Server)
   Perguntas: por quais canais a empresa vende mais? Como as vendas e
   devoluções se distribuem por loja? Como o faturamento evolui mês a mês?
   O resultado real ficou acima do orçamento?
   Técnicas: INNER JOIN, GROUP BY, SUM, ORDER BY, HAVING
   ===================================================================== */


-- 1.1 Quantidade vendida por canal de vendas (do maior para o menor)
SELECT
    ch.ChannelName          AS 'Canal de venda',
    SUM(fs.SalesQuantity)   AS 'Total vendido'
FROM FactSales AS fs
INNER JOIN DimChannel AS ch
    ON fs.ChannelKey = ch.ChannelKey
GROUP BY ch.ChannelName
ORDER BY SUM(fs.SalesQuantity) DESC;
-- Resultado: Store 29,1 mi | Online 12,5 mi | Reseller 7,3 mi | Catalog 4,5 mi unidades


-- 1.2 Quantidade vendida x quantidade devolvida por loja
SELECT
    st.StoreName            AS 'Loja',
    SUM(fs.SalesQuantity)   AS 'Qtde vendida',
    SUM(fs.ReturnQuantity)  AS 'Qtde devolvida'
FROM FactSales AS fs
INNER JOIN DimStore AS st
    ON fs.StoreKey = st.StoreKey
GROUP BY st.StoreName;


-- 1.3 Faturamento por ano e mês, em ordem cronológica
-- Aprendizado: ordenar só por CalendarMonthLabel deixa os meses em ordem
-- alfabética (April, August...). Incluí a coluna CalendarMonth (ano+mês
-- numérico) no GROUP BY e no ORDER BY para manter a ordem do calendário.
SELECT
    d.CalendarYear          AS 'Ano',
    d.CalendarMonthLabel    AS 'Mês',
    SUM(fs.SalesAmount)     AS 'Valor vendido'
FROM FactSales AS fs
INNER JOIN DimDate AS d
    ON fs.DateKey = d.DateKey
GROUP BY
    d.CalendarYear,
    d.CalendarMonthLabel,
    d.CalendarMonth
ORDER BY
    d.CalendarYear,
    d.CalendarMonth;


-- 1.4 Planejamento estratégico: realizado (Actual) x orçado (Budget)
SELECT
    sc.ScenarioName         AS 'Cenário',
    SUM(sp.Amount)          AS 'Total'
FROM FactStrategyPlan AS sp
INNER JOIN DimScenario AS sc
    ON sp.ScenarioKey = sc.ScenarioKey
GROUP BY sc.ScenarioName
HAVING sc.ScenarioName <> 'Forecast';
-- Resultado: Actual 22,41 bi x Budget 21,04 bi → realizado ~6,5% acima do orçado


-- 1.5 Planejamento estratégico por ano
SELECT
    d.CalendarYear          AS 'Ano',
    SUM(sp.Amount)          AS 'Total'
FROM FactStrategyPlan AS sp
INNER JOIN DimDate AS d
    ON sp.DateKey = d.DateKey
GROUP BY d.CalendarYear
ORDER BY d.CalendarYear;


-- 1.6 Taxa de câmbio média por moeda (apenas taxas entre 10 e 100)
SELECT
    cu.CurrencyDescription  AS 'Moeda',
    AVG(er.AverageRate)     AS 'Taxa média'
FROM FactExchangeRate AS er
INNER JOIN DimCurrency AS cu
    ON er.CurrencyKey = cu.CurrencyKey
GROUP BY cu.CurrencyDescription
HAVING AVG(er.AverageRate) BETWEEN 10 AND 100;
