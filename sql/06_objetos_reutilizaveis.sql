/* =====================================================================
   06 · OBJETOS REUTILIZÁVEIS (PROCEDURES E FUNCTIONS)
   Objetivo: transformar análises frequentes em rotinas que outras pessoas
   do time podem executar só informando um parâmetro.
   Técnicas: CREATE OR ALTER PROCEDURE/FUNCTION, parâmetros, TOP (@n),
   funções escalares e funções que retornam tabela, IF/ELSE
   ===================================================================== */


-- 6.1 Procedure: total de produtos por categoria para a marca informada
CREATE OR ALTER PROCEDURE analisa_produtos (@marca VARCHAR(100))
AS
BEGIN
    SELECT
        c.ProductCategoryName   AS Categoria,
        COUNT(*)                AS Qtde_Produtos
    FROM DimProduct AS p
    INNER JOIN DimProductSubcategory AS s
        ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
    INNER JOIN DimProductCategory AS c
        ON s.ProductCategoryKey = c.ProductCategoryKey
    WHERE p.BrandName = @marca
    GROUP BY c.ProductCategoryName;
END;
GO
EXECUTE analisa_produtos 'Contoso';
GO


-- 6.2 Procedure: top N clientes mais antigos (pela data da primeira compra)
CREATE OR ALTER PROCEDURE lista_top_clientes (@topn INT)
AS
BEGIN
    SELECT TOP (@topn)
        FirstName,
        EmailAddress,
        DateFirstPurchase
    FROM DimCustomer
    WHERE CustomerType = 'Person'
    ORDER BY DateFirstPurchase;
END;
GO
EXECUTE lista_top_clientes 100;
GO


-- 6.3 Procedure: funcionários contratados em um mês/ano
CREATE OR ALTER PROCEDURE lista_funcionarios (@mes INT, @ano INT)
AS
BEGIN
    SELECT *
    FROM DimEmployee
    WHERE MONTH(HireDate) = @mes
      AND YEAR(HireDate)  = @ano
    ORDER BY HireDate;
END;
GO
EXECUTE lista_funcionarios 1, 2000;
GO


-- 6.4 Function: tempo de casa em anos completos
-- Se a data final não for informada (NULL), usa a data atual.
-- DATEDIFF(YEAR) só conta viradas de ano; por isso subtraio 1 quando o
-- "aniversário" de contratação ainda não chegou na data final.
CREATE OR ALTER FUNCTION CalculaDiferencaDatas (@data_inicial DATE, @data_final DATE)
RETURNS INT
AS
BEGIN
    IF @data_final IS NULL SET @data_final = GETDATE();
    RETURN DATEDIFF(YEAR, @data_inicial, @data_final)
         - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, @data_inicial, @data_final), @data_inicial) > @data_final
                THEN 1 ELSE 0 END;
END;
GO
SELECT
    FirstName,
    HireDate,
    EndDate,
    dbo.CalculaDiferencaDatas(HireDate, EndDate) AS 'Anos de casa'
FROM DimEmployee;
GO


-- 6.5 Function: bônus só para funcionários ativos (Status = 'Current')
CREATE OR ALTER FUNCTION CalculaBonus (@salario FLOAT, @status VARCHAR(100), @percentual FLOAT)
RETURNS FLOAT
AS
BEGIN
    DECLARE @bonus FLOAT;
    IF @status = 'Current'
        SET @bonus = @salario * @percentual;
    ELSE
        SET @bonus = 0;
    RETURN @bonus;
END;
GO
SELECT
    FirstName,
    BaseRate,
    Status,
    dbo.CalculaBonus(BaseRate, Status, 0.05) AS 'Bônus (5%)'
FROM DimEmployee;
GO


-- 6.6 Function que retorna tabela: total de produtos por cor de uma marca
CREATE OR ALTER FUNCTION analisa_cores (@marca VARCHAR(100))
RETURNS TABLE
AS
RETURN (
    SELECT ColorName, COUNT(*) AS Total
    FROM DimProduct
    WHERE BrandName = @marca
    GROUP BY ColorName
);
GO
SELECT * FROM dbo.analisa_cores('Litware');
