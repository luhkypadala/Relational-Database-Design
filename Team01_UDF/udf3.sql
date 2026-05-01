-- David Robinson

CREATE OR ALTER FUNCTION dbo.udf3(@rank INT = 1)
RETURNS @result TABLE
(
    EID VARCHAR(10),
    Ename VARCHAR(100),
    WeeklyIncome MONEY
)

AS
BEGIN
    INSERT INTO @result
    SELECT EID, Ename, WeeklyIncome
    FROM 
    (
    SELECT E.EID, E.Ename, WeeklyIncome, DENSE_RANK()
    OVER 
    (ORDER BY WeeklyIncome DESC) AS RN
    FROM dbo.udf2() AS E     
    )
    AS Ranked
    WHERE RN = @rank;


    RETURN;
END;
GO



SELECT * FROM udf3(default)
SELECT * FROM udf3(1)
SELECT * FROM udf3(2)
SELECT * FROM udf3(3)  --This one returns empty set when using rank() for some reason. I haven't figured out why. 
SELECT * FROM udf3(4)
SELECT * FROM udf3(5)

/* Expected Output:
Rank 1 (default): JB - 532.00
Rank 2: JB - 502.00 AND DN - 502.00
Rank 3: KP - 385.00
Rank 4: YH - 250.00
Rank 5: KP - 0.00
*/