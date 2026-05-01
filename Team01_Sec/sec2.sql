-- Author: Logan Stearns

USE Factory;
GO

--##############--
-- Include udf2 --
--##############--
CREATE OR ALTER FUNCTION udf2()
RETURNS TABLE
AS
RETURN
(
    SELECT 
        E.EID,
        E.Ename,
        ISNULL(SUM(PR.HourlyRate), 0) AS WeeklyIncome
    FROM Engineers E
    LEFT JOIN OperatingSchedules OS 
        ON E.EID = OS.EID
    LEFT JOIN PayRate PR 
        ON OS.Day = PR.Day
    GROUP BY E.EID, E.Ename
);
GO

--##############--
-- Include udf3 --
--##############--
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

-- Create Login g2 --
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g2')
BEGIN
    CREATE LOGIN g2
    WITH PASSWORD = 'g2';
END
GO

-- Create User u2 Using g2 Login --
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u2')
BEGIN
    CREATE USER u2
    FOR LOGIN g2;
END
GO

-- Allow u2 to Read All Tables --
GRANT SELECT ON SCHEMA::dbo TO u2;
GO

-- Explicity Deny Read Access to Engineers & PayRate Tables --
DENY SELECT ON dbo.Engineers TO u2;
DENY SELECT ON dbo.PayRate TO u2;
GO

-- Deny Use of INSERT/UPDATE/DELETE --
DENY INSERT, UPDATE, DELETE ON SCHEMA::dbo TO u2;
GO

-- Allow Access to udf2/udf3 Functions --
GRANT SELECT ON dbo.udf2 TO u2;
GRANT SELECT ON dbo.udf3 TO u2;
GO

--##################--
-- Test Permissions --
--##################--
EXECUTE AS LOGIN = 'g2';

-- [PASS] SELECT From All Allowed Tables --
SELECT TOP 1 * FROM Components;
SELECT TOP 1 * FROM KeyComponents;
SELECT TOP 1 * FROM Machines;
SELECT TOP 1 * FROM OperatingSchedules;

-- [FAIL] Attempt SELECT From Engineers/PayRate Tables --
SELECT TOP 1 * FROM Engineers;
SELECT TOP 1 * FROM PayRate;

-- [PASS] Access Engineer/PayRate Tables Through udfs --
SELECT * FROM dbo.udf2();
SELECT * FROM dbo.udf3(1);

-- [FAIL] Attempt Data Manipulation --
INSERT INTO Machines VALUES ('m99', 2026, 500000);
UPDATE MACHINES SET MID = 'm50' WHERE MID = 'm1';
DELETE FROM Machines WHERE MID = 'm2';

REVERT;