/* =====================================================================
   04 · INDICADORES AO LONGO DO TEMPO
   Perguntas: quantas lojas foram abertas por mês e qual o acumulado?
   Como evolui a entrada de novos clientes? Qual o crescimento mês a mês
   (MoM) e ano a ano (YoY)?
   Técnicas: tabela calendário criada com WHILE, variáveis, DATEFROMPARTS,
   DATEADD, ALTER/UPDATE, CASE, VIEW, ROW_NUMBER, soma/média móvel
   (ROWS BETWEEN), acumulado, acumulado intra-ano (PARTITION BY), LAG,
   NULLIF
   ===================================================================== */


/* ---------- Parte A · Histórico de abertura de lojas ---------- */

-- 4.1 VIEW com a quantidade de lojas abertas por ano/mês
-- LEFT JOIN a partir do calendário para manter também os meses sem
-- nenhuma abertura (com INNER JOIN esses meses sumiriam da série).
CREATE VIEW vwHistoricoLojas AS
SELECT
    ROW_NUMBER() OVER (ORDER BY d.CalendarMonth) AS ID,  -- ordem cronológica
    d.CalendarYear          AS Ano,
    d.CalendarMonthLabel    AS Mes,
    COUNT(s.OpenDate)       AS Qtd_Lojas
FROM DimDate AS d
LEFT JOIN DimStore AS s
    ON d.DateKey = s.OpenDate
GROUP BY d.CalendarYear, d.CalendarMonthLabel, d.CalendarMonth;
GO

-- 4.2 Soma móvel de 3 meses (mês atual + 2 anteriores)
SELECT
    *,
    SUM(Qtd_Lojas) OVER (ORDER BY ID
                         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS 'Soma móvel 3M'
FROM vwHistoricoLojas;

-- 4.3 Acumulado de lojas abertas ao longo do tempo
SELECT
    *,
    SUM(Qtd_Lojas) OVER (ORDER BY ID
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS 'Acumulado'
FROM vwHistoricoLojas;


/* ---------- Parte B · Novos clientes (banco próprio "Desafio") ---------- */

CREATE DATABASE Desafio;
GO
USE Desafio;
GO

-- 4.4 Tabela calendário: de 1º/jan do ano da primeira compra até 31/dez
--     do ano da compra mais recente
CREATE TABLE Calendario (
    data DATE
);
GO

DECLARE @varAnoInicial INT = YEAR((SELECT MIN(DateFirstPurchase) FROM ContosoRetailDW.dbo.DimCustomer));
DECLARE @varAnoFinal   INT = YEAR((SELECT MAX(DateFirstPurchase) FROM ContosoRetailDW.dbo.DimCustomer));
DECLARE @varDataInicial DATE = DATEFROMPARTS(@varAnoInicial, 1, 1);
DECLARE @varDataFinal   DATE = DATEFROMPARTS(@varAnoFinal, 12, 31);

WHILE @varDataInicial <= @varDataFinal
BEGIN
    INSERT INTO Calendario (data) VALUES (@varDataInicial);
    SET @varDataInicial = DATEADD(DAY, 1, @varDataInicial);   -- +1 dia por volta
END;

-- 4.5 Colunas auxiliares (ano, mês, dia, ano-mês e nome do mês em português)
ALTER TABLE Calendario
ADD Ano INT, Mes INT, Dia INT, AnoMes INT, NomeMes VARCHAR(50);
GO

UPDATE Calendario SET Ano    = YEAR(data);
UPDATE Calendario SET Mes    = MONTH(data);
UPDATE Calendario SET Dia    = DAY(data);
UPDATE Calendario SET AnoMes = CONCAT(YEAR(data), FORMAT(MONTH(data), '00'));
UPDATE Calendario SET NomeMes =
    CASE MONTH(data)
        WHEN 1 THEN 'Janeiro'   WHEN 2 THEN 'Fevereiro' WHEN 3 THEN 'Março'
        WHEN 4 THEN 'Abril'     WHEN 5 THEN 'Maio'      WHEN 6 THEN 'Junho'
        WHEN 7 THEN 'Julho'     WHEN 8 THEN 'Agosto'    WHEN 9 THEN 'Setembro'
        WHEN 10 THEN 'Outubro'  WHEN 11 THEN 'Novembro' WHEN 12 THEN 'Dezembro'
    END;
GO

-- 4.6 VIEW de novos clientes por mês (consultando outro banco: banco.schema.tabela)
CREATE VIEW vwNovosClientes AS
SELECT
    ROW_NUMBER() OVER (ORDER BY AnoMes)     AS ID,
    Ano,
    NomeMes,
    COUNT(c.DateFirstPurchase)              AS Novos_Clientes
FROM Calendario
LEFT JOIN ContosoRetailDW.dbo.DimCustomer AS c
    ON Calendario.data = c.DateFirstPurchase
GROUP BY Ano, NomeMes, AnoMes;
GO

-- 4.7 Soma móvel, média móvel, acumulado e acumulado intra-ano
SELECT
    *,
    SUM(Novos_Clientes) OVER (ORDER BY ID ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
        AS 'Soma móvel 3M',
    AVG(Novos_Clientes) OVER (ORDER BY ID ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
        AS 'Média móvel 3M',
    SUM(Novos_Clientes) OVER (ORDER BY ID ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
        AS 'Acumulado',
    SUM(Novos_Clientes) OVER (PARTITION BY Ano ORDER BY ID
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
        AS 'Acumulado no ano'
FROM vwNovosClientes;

-- 4.8 Crescimento MoM e YoY de novos clientes
-- 1.0 * ... converte a divisão inteira em decimal.
-- NULLIF(x, 0) evita divisão por zero em meses sem novos clientes.
-- Crescimento = atual / anterior - 1
SELECT
    *,
    FORMAT(1.0 * Novos_Clientes / NULLIF(LAG(Novos_Clientes, 1)  OVER (ORDER BY ID), 0) - 1, '0.00%') AS '% MoM',
    FORMAT(1.0 * Novos_Clientes / NULLIF(LAG(Novos_Clientes, 12) OVER (ORDER BY ID), 0) - 1, '0.00%') AS '% YoY'
FROM vwNovosClientes;
