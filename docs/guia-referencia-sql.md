# Guia de referência SQL

Resumo que montei durante a formação SQL Impressionador: cada comando com descrição e um exemplo, para consulta rápida.

| Comando | Descrição | Exemplo |
|---|---|---|
| **SELECT... FROM** | Seleciona dados de uma ou mais colunas de uma tabela. | `SELECT Nome, Preço FROM Produtos` |
| **SELECT * FROM** | Seleciona todas as colunas da tabela | `SELECT * FROM DimProduct` |
| **SELECT TOP * (X) FROM** | Retorna apenas os X primeiros registros da consulta. | `SELECT TOP (10) * FROM DimProduct` |
| **SELECT TOP PERCENT (X) FROM** | Retorna uma porcentagem dos primeiros registros da consulta. | `SELECT TOP (10) PERCENT * FROM DimProduct` |
| **SELECT DISTINCT... FROM** | Retorna apenas valores únicos, eliminando duplicidades. | `SELECT DISTINCT ColorName FROM DimProduct` |
| **--** | Comenta o código | `-- Este é um comentário` |
| **/* ... */** | Comenta um parágrafo de código | `/* Este é um comentário de várias linhas */` |
| **ORDER BY** | Ordena os dados de uma coluna por ordem crescente ou descendente | `SELECT TOP (100) * FROM DimStore ORDER BY EmployeeCount DESC` |
| **WHERE** | Filtra registros de acordo com uma ou mais condições | `SELECT * FROM produtos WHERE preco > 100;` |
| **WHERE + AND** | Mostra as linhas da tabela se todas as condições forem atendidas | `SELECT * FROM DimProduct WHERE BrandName = 'Contoso' AND ColorName = 'Silver'` |
| **WHERE + OR** | Mostra as linhas da tabela se pelo menos uma das condições for atendida | `SELECT * FROM DimProduct WHERE ColorName = 'Blue' OR ColorName = 'Silver'` |
| **WHERE + NOT** | Simplesmente mostra o oposto do que não for considerado no filtro | `SELECT * FROM DimProduct WHERE NOT ColorName = 'Blue'` |
| **WHERE IN** | É utilizado quando se tem múltiplas condições “OR” dentro da mesma tabela | `SELECT * FROM DimProduct WHERE ColorName IN ('Black', 'Silver', 'White')` |
| **WHERE LIKE** | O LIKE é usado dentro do WHERE para buscar padrões de texto, e não valores exatos. É útil quando você não sabe o valor completo, só uma parte dele | `SELECT * FROM dimProduct WHERE ProductName LIKE '%MP3 Player%'` |
| **WHERE BETWEEN** | Usado para filtrar valores que estão dentro de um intervalo, incluindo os valores inicial e final. | `SELECT * FROM dimProduct WHERE UnitPrice BETWEEN 50 AND 100` |
| **SUM** | Retorna a soma dos valores de uma coluna numérica. | `SELECT SUM (SalesQuantity) AS 'Total vendido', SUM (ReturnQuantity) AS 'Total devolvido' FROM FactSales` |
| **COUNT** | Retorna a quantidade de registros ou de valores não nulos em uma coluna. | `SELECT COUNT (ProductName) AS 'Qtde. de produtos' FROM dimProduct` |
| **COUNT DISTINCT** | Permite contar a quantidade de valores distintos em uma determinada coluna da tabela | `SELECT COUNT (DISTINCT ColorName) AS 'Qtde de cores' FROM dimProduct` |
| **MIN e MAX** | Retornam o mínimo e o máximo de uma coluna | `SELECT MAX (UnitCost) AS 'Custo máximo', MIN (UnitCost) AS 'Custo mínimo' FROM DimProduct` |
| **AVG (Average)** | Retorna a média dos valores de uma coluna numérica. | `SELECT AVG (YearlyIncome) AS 'Média anual de salário' FROM DimCustomer` |
| **GROUP BY** | Agrupa registros com valores iguais em uma ou mais colunas |  |
| **GROUP BY + COUNT** |  | `SELECT COUNT (*) FROM dimProduct GROUP BY BrandName` |
| **GROUP BY + SUM** |  | `SELECT StoreType, SUM (EmployeeCount) FROM dimStore GROUP BY StoreType` |
| **GROUP BY + AVG** |  | `SELECT BrandName, AVG (UnitCost) FROM DimProduct GROUP BY BrandName` |
| **GROUP BY + MIN e MAX** |  | `SELECT ClassName, MAX (UnitPrice) AS 'Máximo Preço' FROM dimProduct GROUP BY ClassName` |
| **GROUP BY + ORDER BY** | Agrupa os registros por uma ou mais colunas e, em seguida, ordenar o resultado de forma crescente (ASC) ou decrescente | `SELECT StoreType, SUM (EmployeeCount) FROM dimStore GROUP BY StoreType ORDER BY SUM (EmployeeCount) DESC` |
| **GROUP BY + WHERE** | Permite filtrar os registros antes do agrupamento e, em seguida, agrupar os dados por uma ou mais colunas | `SELECT ColorName AS 'Cor do produto', COUNT (*) AS 'Total de produtos' FROM dimProduct WHERE BrandName = 'Contoso' GROUP BY ColorName` |
| **HAVING** | É utilizado para aplicar condições sobre resultados de funções de agregação, como COUNT, SUM e AVG | `SELECT BrandName AS 'Marca', COUNT (BrandName) AS 'Total por marca' FROM DimProduct GROUP BY BrandName HAVING COUNT (BrandName) >= 200` |
| **LEFT OUTER JOIN** | retorna todos os registros da tabela da esquerda, mesmo que não exista correspondência na tabela da direita |  |
| **RIGHT OUTER JOIN** | Semelhante ao LEFT JOIN, mas prioriza a tabela da direita. |  |
| **INNER JOIN** | Retorna apenas os registros que possuem correspondência nas duas tabelas |  |
| **LEFT ANTI JOIN** | O comando Left Anti Join não existe. É necessário usar alguns comandos para que a gente consiga chegar apenas no resultado dele. Em aula, o professor usou o Left Join + Where |  |
| **RIGHT ANTI JOIN** | É a mesma coisa do LEFT ANTI JOIN, a diferença é qual tabela será a principal, invés da tabela A, será a tabela B. |  |
| **FULL ANTI JOIN** | O Full Anti Join vai trazer apenas os registros que constem nas tabelas A e B, sem os registros em comum |  |
| **CROSS JOIN** | Combina cada registro da primeira tabela com todos os registros da segunda tabela, gerando todas as combinações possíveis entre elas. |  |
| **SQL_VARIANT_PROPERTY** | Identifica o tipo de um dado | `SELECT SQL_VARIANT_PROPERTY(10, 'BaseType')` |
| **CAST** | Especifica o tipo de dado | `SELECT CAST (21.45 AS INT)` |
| **ROUND** | Arredonda um valor numérico para o número de casas decimais informado. | `SELECT ROUND(15.6789, 2); Resultado: 15.68` |
| **ROUND (TRUNCAR)** | Quando utilizado com o parâmetro de truncamento (em alguns bancos, como o SQL Server), remove as casas decimais sem arredondar o valor. | `SELECT ROUND(15.6789, 2, 1); Resultado: 15.67` |
| **FLOOR** | Retorna o maior número inteiro menor ou igual ao valor informado (arredonda para baixo) | `SELECT FLOOR(15.9); Resultado: 15` |
| **CEILING** | Retorna o menor número inteiro maior ou igual ao valor informado (arredonda para cima). | `SELECT CEILING(15.1); Resultado: 16` |
| **DECLARE** | Declara uma variável | `DECLARE @quantidade AS int` |
| **SET** | Atribui valor à variável | `SET @quantidade = 100` |
| **PRINT** | Exibe, na janela de mensagem, a mensagem que foi colocada como parâmetro | `PRINT 'O total de lojas abertas é de ' + CAST(@varLojasOn AS VARCHAR(30))` |
| **LEN** | Retorna a quantidade de caracteres, ignorando os espaços no final. | `SELECT LEN('SQL Hashtag ') AS 'Len'` |
| **DATALENGTH** | Retorna a quantidade de bytes ocupados pelo valor, incluindo os espaços no final. | `SELECT DATALENGTH('SQL Hashtag ') AS 'Datalength'` |
| **CONCAT** | Permite juntar mais de um texto em uma única palavra | `SELECT CONCAT(FirstName, ' ', LastName) AS 'Nome Completo' FROM DimCustomer` |
| **LEFT** | Extrai uma determinada quantidade de caracteres de um texto, da esquerda para a direita | `SELECT LEFT(StyleName, 7) AS 'Cod 1' FROM DimProduct` |
| **RIGHT** | Extrai uma determinada quantidade de caracteres de um texto, da direita para a esquerda | `SELECT RIGHT(StyleName, 7) AS 'Cod 2' FROM DimProduct` |
| **REPLACE** | Substitui um determinado texto por outro texto | `SELECT REPLACE (Gender, 'M', 'Masculino') AS 'Sexo' FROM dimCustomer` |
| **TRANSLATE** | Substitui cada caractere na ordem encontrada no texto | `TRANSLATE(texto, caracteres_origem, caracteres_destino)` |
| **STUFF** | Substitui qualquer texto com uma quantidade de caracteres limitados, por um outro texto | `STUFF(texto, posição_inicial, quantidade, novo_texto)` |
| **UPPER** | Transforma um texto em maiúscula | `SELECT UPPER(FirstName) AS 'NOME' FROM dimCustomer` |
| **LOWER** | Transforma um texto em minúscula | `SELECT LOWER(FirstName) AS 'nome' FROM dimCustomer` |
| **FORMAT (Número)** | Formata um número de acordo com o formato especificado, permitindo definir casas decimais, separadores de milhar, porcentagem etc | `SELECT FORMAT(1234567.89, 'N2') Resultado: 1,234,567.89` |
| **FORMAT (Data)** | Formata uma data ou hora de acordo com o padrão especificado. | `SELECT FORMAT(GETDATE(), 'dd/MM/yyyy') Resultado: 13/08/2026` |
| **FORMAT (Personalizada)** | Permite definir um formato específico para apresentar números, datas ou outros valores. | `SELECT FORMAT(1234567.89, '#,##0.00') Resultado: 1,234,567.89` |
| **CHARINDEX** | Descobre a posição de um determinado caractere dentro de um texto | `SELECT CHARINDEX (texto que quero saber a posição, texto completo)` |
| **SUBSTRING** | Extrai alguns caracteres de dentro de um texto | `SELECT SUBSTRING (texto que será extraído o caracter, posição inicial, quantidade de caracteres)` |
| **TRIM** | Retira espaços adicionais à esquerda e à direita do texto | `SELECT TRIM(' SQL ')` |
| **LTRIM** | Retira espaços adicionais à esquerda do texto | `SELECT LTRIM(' SQL')` |
| **RTRIM** | Retira espaços adicionais à direita do texto | `SELECT RTRIM('SQL ')` |
| **DAY, MONTH, YEAR** |  | `SELECT DAY(GETDATE()), SELECT MONTH(GETDATE()), SELECT YEAR(GETDATE())` |
| **GETDATE** | Retorna a data/hora atual do sistema | `SELECT GETDATE()` |
| **SYSDATETIME** | Retorna a data/hora atual do sistema (mais preciso que a GETDATE) | `SELECT SYSDATETIME()` |
| **DATENAME** | Retorna a parte da data em TEXTO | `SELECT DATENAME(MONTH, GETDATE()) Resultado: Ex: Agosto` |
| **DATEPART** | Retorna a parte da data em NÚMERO | `SELECT DATEPART(MONTH, GETDATE()) Resultado: Ex: 08` |
| **DATEADD** | Adiciona ou subtrai uma determinada quantidade de dias, meses ou anos a uma data | `SELECT DATEADD(MONTH, -1, @varData1)` |
| **DATEDIFF** | Calcula a diferença entre duas datas | `SELECT DATEDIFF(MONTH, @varData2, @varData3)` |
| **CASE... WHEN...ELSE** | Permite criar condições e retornar valores diferentes de acordo com cada condição. | `CASE WHEN condição THEN resultado ELSE resultado END` |
| **CASE/AND** | Utiliza o AND dentro do CASE para exigir que duas ou mais condições sejam verdadeiras. | `CASE WHEN idade >= 18 AND salario > 3000 THEN 'A' ELSE 'B' END` |
| **CASE/OR** | Utiliza o OR dentro do CASE quando pelo menos uma das condições deve ser verdadeira | `CASE WHEN cidade = 'Brasília' OR cidade = 'Goiânia' THEN 'Centro-Oeste' ELSE 'Outros' END` |
| **CASE ANINHADO** | Utiliza um CASE dentro de outro CASE, permitindo criar condições em diferentes níveis. | `CASE WHEN nota >= 7 THEN 'Aprovado' ELSE CASE WHEN nota >= 5 THEN 'Recuperação' ELSE 'Reprovado' END END` |
| **CASE ADITIVO** | Utiliza múltiplos CASE com o operador + para somar valores resultantes de diferentes | `CASE WHEN Categoria = 'TV' THEN 0.10 ELSE 0 END + CASE WHEN Subcategoria = 'Televisão' THEN 0.05 ELSE 0 END` |
| **IIF** | Retorna um valor quando uma condição é verdadeira e outro quando é falsa. É uma forma simplificada de CASE. | `IIF(SalesAmount > 1000, 'Alto', 'Baixo')` |
| **IIF COMPOSTO** | Utiliza IIF dentro de outro IIF para testar mais de uma condição. | `IIF(nota >= 7, 'Aprovado', IIF(nota >= 5, 'Recuperação', 'Reprovado'))` |
| **ISNULL** | Substitui um valor NULL por um valor definido pelo usuário Basicamente: Se for Null, coloque outro valor | `ISNULL(Phone, 'Não informado') Se Phone estiver null, o resultado será 'não informado'` |
| **VIEW** | Transformar o resultado de uma consulta em uma tabela virtual e poder reutilizar sempre que quiser |  |
| **CREATE VIEW** | Cria uma nova view | `CREATE VIEW nomeView AS SELECT nomeDasColunas FROM nomeTabela` |
| **CREATE DATABASE** | Cria um Banco de Dados | `CREATE DATABASE BDImpressionador` |
| **DROP DATABASE** | Deleta um Banco de Dados |  |
| **CREATE TABLE** |  | `CREATE TABLE nomeDaTabela (nomeDaColuna INT)` |
| **UPDATE TABLE** | Atualiza informação no banco de dados | `UPDATE Produtos SET nome_produto = 'Macarrão' WHERE id_produto = 3` |
| **DELETE** | Deleta informação do banco de dados | `DELETE FROM Produtos WHERE id_produto = 3` |
| **DROP TABLE** | Apaga a tabela | `DROP TABLE Produtos` |
| **INSERT INTO** | Insere valores dentro da tabela | `INSERT INTO Produtos (id_produto, nome_produto, data_validade, preco_produto) VALUES (1, 'Arroz', '2021-12-31', 22.50), (2, 'Feijão', '2021-12-31', 8.99)` |
| **ALTER TABLE** | Adiciona uma coluna | `ALTER TABLE Funcionarios ADD cargo varchar(100), bonus decimal(10,2)` |
| **ALTER TABLE** | Altera tipo de dados de uma coluna | `ALTER TABLE Funcionarios ALTER COLUMN salario int` |
| **ALTER TABLE** | Deleta coluna | `ALTER TABLE Funcionarios DROP COLUMN cargo, bônus` |
| **SUBQUERY — WHERE + filtro dinâmico escalar** |  | `SELECT Coluna1, Coluna2 FROM Tabela WHERE Coluna1 = (SELECT)` |
| **SUBQUERY — WHERE + Filtro dinâmico e em lista** |  | `SELECT Coluna1, Coluna2 FROM Tabela WHERE Coluna1 IN (SELECT)` |
| **SUBQUERY — SELECT como coluna** |  | `SELECT Coluna1, Coluna2, (SELECT) FROM Tabela` |
| **SUBQUERY — SELECT como nova tabela** |  | `SELECT Coluna1, Coluna2 FROM (SELECT) AS 'Nome escolhido'` |
| **CTE’s: Common Table Expression** | É uma espécie de tabela temporária que criamos e conseguimos reaproveitar | `WITH nomeDaCte AS ( SELECT FROM )` |
| **WHILE** |  | `WHILE condicao BEGIN …comandos END` |
| **OVER ( )** | Faz cálculo considerando várias linhas sem agrupá-las/eliminá-las GROUP BY → agrupa e reduz linhas OVER() → calcula olhando várias linhas, mas mantém cada linha. | `SELECT nome, salario, SUM(salario) OVER() AS salario_total FROM funcionarios` |
| **PARTITION BY** | divide as linhas em grupos dentro do OVER(), fazendo o cálculo separadamente para cada grupo, sem eliminar as linhas. | `SELECT nome, departamento, salario, SUM(salario) OVER(PARTITION BY departamento) AS total_departamento FROM funcionarios;` |
| **ROW_NUMBER** | Atribui um número sequencial para cada linha, seguindo uma ordem definida. |  |
| **RANK()** | Atribui uma posição de classificação às linhas, dando a mesma posição para valores empatados e pulando posições após o empate |  |
| **DENSE_RANK()** | Atribui uma posição de classificação às linhas, dando a mesma posição para valores empatados, mas sem pular posições após o empate. |  |
| **NTILE** | divide os registros ordenados em um número definido de grupos (faixas), distribuindo as linhas da forma mais equilibrada possível. | `NTILE(n) OVER (ORDER BY coluna)` |
| **Soma móvel** | Calcula a soma acumulada de um conjunto de linhas dentro de uma janela que se desloca conforme os registros avançam | `SUM(Faturamento_MM) OVER(ORDER BY Data_Fechamento ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS 'Soma móvel',` |
| **Soma acumulada** | vai aumentando e considera todo o histórico desde o início | `SUM(Faturamento_MM) OVER(ORDER BY Data_Fechamento ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS 'Fat. Acumulado (em milhões)',` |
| **LAG ( )** | Retorna o valor de uma linha anterior em relação à linha atual, permitindo comparar o valor atual com valores anteriores 💡 LAG = olha para trás. | `LAG(coluna) OVER (ORDER BY coluna)` |
| **LEAD ( )** | Retorna o valor de uma linha posterior em relação à linha atual, permitindo comparar o valor atual com valores futuros. LEAD = olha para frente. | `LEAD(coluna) OVER (ORDER BY coluna)` |
| **MoM (Month over Month)** | Calcula a variação percentual de um mês em relação ao mês anterior, permitindo analisar o crescimento ou a queda das vendas ao longo do tempo. | `(Vendas do mês atual - Vendas do mês anterior) ÷ Vendas do mês anterior × 100` |
| **NULLIF()** | Compara dois valores e retorna NULL quando eles são iguais. Caso sejam diferentes, retorna o primeiro valor. | `NULLIF(valor1, valor2)` |
| **CONSTRAINTS** | Regras aplicadas às colunas de uma tabela para controlar quais dados podem ser inseridos ou alterados, garantindo a integridade e a consistência dos dados. |  |
| **NOT NULL** | Impede que uma coluna receba valores NULL | `Nome VARCHAR (100) NOT NULL` |
| **UNIQUE** | Garante que os valores de uma coluna não se repitam | `Email VARCHAR (100) UNIQUE` |
| **CHECK** | Permite definir uma condição que os valores devem atender | `Idade INT CHECK (Idade >=18)` |
| **DEFAULT** | Define um valor padrão para a coluna quando nenhum valor é informado | `Status VARCHAR (20) DEFAULT 'Ativo'` |
| **IDENTITY** | Gera automaticamente valores numéricos sequenciais, normalmente usado para IDs | `ID INT IDENTITY (1,1)` |
| **PRIMARY KEY** | Identifica unicamente cada registro da tabela. Não permite NULL nem valores duplicados | `ID INT PRIMARY KEY` |
| **FOREIGN KEY** | Cria um relacionamento entre tabelas, garantindo que o valor exista na tabela relacionada | `FOREIGN KEY (IdCliente) REFERENCES Cliente (IdCliente)` |
| **IDENTITY X SEQUENCE** | - IDENTITY: Propriedade de uma coluna que gera automaticamente valores numéricos sequenciais para os novos registros inseridos na tabela. - SEQUENCE: Objeto independente do banco de dados que gera uma sequência numérica, podendo ser utilizada por diferentes tabelas ou até mesmo em comandos diferentes. |  |
| **BEGIN TRANSACTION** | Inicia uma transação no banco |  |
| **ROLLBACK** | Desfaz uma transação no banco |  |
| **COMMIT** | Efetiva/salva uma transação no banco |  |
| **FUNCTION** | Retorna um valor ou tabela a partir de uma lógica reutilizável. | `SELECT dbo.CalcularDesconto(100, 10)` |
| **PROCEDURE** | Executa uma tarefa/processo no banco, podendo realizar várias operações. Procedures são usadas para fazer tarefas repetitivas que não são possíveis em queries do SQL ou que dariam muito trabalho. | `EXECUTE AtualizarPreco 10, 90` |
| **TRIGGER** | gatilho que será disparado automaticamente quando acontecer um evento. |  |
| **ENABLE/DISABLE TRIGGER** | Desabilitando/Habilitando uma Trigger |  |
| **PIVOT** | usado para transformar linhas em colunas, geralmente para facilitar análises e relatórios |  |
| **QUOTENAME** | Essa função coloca os valores entre colchetes. Essa função será muito útil para pegar os valores que estão em linha para transformar em colunas |  |
