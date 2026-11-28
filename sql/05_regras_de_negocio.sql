/* =====================================================================
   05 · REGRAS DE NEGÓCIO
   Perguntas: como aplicar descontos por classe de produto de forma fácil
   de manter? Como dividir uma carga entre rotas pelo peso? Quais lojas
   estão há mais tempo em operação? Como categorizar lojas por porte?
   Técnicas: variáveis (DECLARE/SET), CASE, JOIN + GROUP BY, AVG,
   DATEDIFF, GETDATE, tratamento de NULL
   ===================================================================== */


-- 5.1 Desconto por classe de produto, com percentuais em variáveis
--     (para o time comercial alterar sem mexer na lógica)
DECLARE @varDescEco FLOAT = 0.05,   -- Economy
        @varDescReg FLOAT = 0.07,   -- Regular
        @varDescDel FLOAT = 0.09;   -- Deluxe

SELECT
    ProductKey              AS 'ID do produto',
    ProductName             AS 'Produto',
    ClassName               AS 'Classe',
    UnitPrice               AS 'Preço',
    CASE
        WHEN ClassName = 'Economy' THEN (1 - @varDescEco) * UnitPrice
        WHEN ClassName = 'Regular' THEN (1 - @varDescReg) * UnitPrice
        ELSE                            (1 - @varDescDel) * UnitPrice
    END                     AS 'Preço com desconto'
FROM DimProduct;


-- 5.2 Logística: divisão das subcategorias entre duas rotas
-- Cenário: 100 unidades de cada subcategoria no depósito. Peso total
-- estimado = peso médio da subcategoria x 100.
-- Rota 1: < 1.000 kg | Rota 2: >= 1.000 kg
SELECT
    s.ProductSubcategoryName        AS 'Subcategoria',
    ROUND(AVG(p.Weight) * 100, 2)   AS 'Peso total estimado',
    CASE
        WHEN ROUND(AVG(p.Weight) * 100, 2) >= 1000 THEN 'Rota 2'
        ELSE 'Rota 1'
    END                             AS 'Rota'
FROM DimProduct AS p
INNER JOIN DimProductSubcategory AS s
    ON p.ProductSubcategoryKey = s.ProductSubcategoryKey
GROUP BY s.ProductSubcategoryName;


-- 5.3 Tempo de atividade das lojas (em dias)
-- Atenção: lojas fechadas têm CloseDate; lojas abertas têm CloseDate nulo
SELECT
    StoreName,
    OpenDate,
    CloseDate,
    CASE
        WHEN CloseDate IS NULL THEN DATEDIFF(DAY, OpenDate, GETDATE())
        ELSE DATEDIFF(DAY, OpenDate, CloseDate)
    END                     AS 'Dias de atividade'
FROM DimStore
ORDER BY 'Dias de atividade' DESC;


-- 5.4 Porte das lojas pela quantidade de funcionários
SELECT
    StoreName               AS 'Loja',
    EmployeeCount           AS 'Funcionários',
    CASE
        WHEN EmployeeCount >= 50 THEN 'Acima de 50 funcionários'
        WHEN EmployeeCount >= 40 THEN 'Entre 40 e 50 funcionários'
        WHEN EmployeeCount >= 30 THEN 'Entre 30 e 40 funcionários'
        WHEN EmployeeCount >= 20 THEN 'Entre 20 e 30 funcionários'
        WHEN EmployeeCount >= 10 THEN 'Entre 10 e 20 funcionários'
        ELSE 'Abaixo de 10 funcionários'
    END                     AS 'Porte'
FROM DimStore;


-- 5.5 Programa "Todos por 1": todos os funcionários do departamento do
--     funcionário destaque (Miguel Severino) recebem a bonificação
SELECT *
FROM DimEmployee
WHERE DepartmentName = (
    SELECT DepartmentName
    FROM DimEmployee
    WHERE FirstName = 'Miguel' AND LastName = 'Severino'
);
