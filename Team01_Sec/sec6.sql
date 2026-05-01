-- Author: Logan Stearns

USE Factory;
GO

--######################################--
--             Include udf2             --
--######################################--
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

--######################################--
--             Include udf3             --
--######################################--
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

--########################################--
-- Include Secure View vw_u3MachineAccess --
--########################################--
CREATE OR ALTER VIEW dbo.vw_u3MachineAccess
AS
SELECT
    M.MID,
    M.Cost AS MachineCost,
    SUM(C.Price * KC.Quantity) AS TotalComponentCost
FROM dbo.Machines M
JOIN dbo.KeyComponents KC
    ON M.MID = KC.MID
JOIN dbo.Components C
    ON KC.CID = C.CID
   AND KC.Color = C.Color
GROUP BY M.MID, M.Cost
HAVING SUM(C.Price * KC.Quantity) BETWEEN (0.001 * M.Cost) AND (0.002 * M.Cost);
GO
/*
[PASS] m1 Key Component Cost: $726.45; BETWEEN $400 - $800
[PASS] m2 Key Component Cost: $2041.81; BETWEEN $1,205 - $2,410
[FAIL] m3 Key Component Cost: $1,992.78; NOT BETWEEN $400 - $800
[FAIL] m4 Key Component Cost: $542.66; NOT BETWEEN $760 - $1,520
[PASS] m5 Key Component Cost: $1,955.00; BETWEEN $1,009.50 - $2,019
*/

-- Create Role drb6 --
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'dbr6')
BEGIN
    CREATE ROLE dbr6;
END
GO

--########################################--
-- Add User u2/3 Permissions to Role dbr6 --
--########################################--

-- Explicity Deny Read Access to Engineers & PayRate Tables --
DENY SELECT ON dbo.Engineers TO dbr6;
DENY SELECT ON dbo.PayRate TO dbr6;

-- Deny Use of INSERT/UPDATE/DELETE --
DENY INSERT, UPDATE, DELETE ON SCHEMA::dbo TO dbr6;

-- Allow Access to udf2/udf3 Functions --
GRANT SELECT ON dbo.udf2 TO dbr6;
GRANT SELECT ON dbo.udf3 TO dbr6;

-- Only Allow Access to Secure View --
GRANT SELECT ON dbo.vw_u3MachineAccess TO dbr6;
GO

--########################################--
--  Create User u6 & Assign to Role dbr6  --
--########################################--
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g6')
BEGIN
    CREATE LOGIN g6 WITH PASSWORD = 'g6';
END
GO

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u6')
BEGIN
    CREATE USER u6 FOR LOGIN g6;
END
GO

-- Assign User6 to Role dbr6 --
EXEC sp_addrolemember 'dbr6', 'u6';
GO

-- Verify User u6 Was Assigned Role dbr6 --
DECLARE @isMember INT;
SET @isMember = IS_ROLEMEMBER('dbr6', 'u6');

IF @isMember = 1
    PRINT '[PASS] USER u6 IS ASSIGNED ROLE dbr6';
ELSE IF @isMember = 0
    PRINT '[FAIL] USER u6 EXISTS, BUT NOT ASSIGNED ROLE dbr6';
ELSE IF @isMember IS NULL
    PRINT '[FAIL] USER u6 OR ROLE drb6 DOES NOT EXIST';

--########################################--
--      Test Permissions for User u6      --
--########################################--
EXECUTE AS USER = 'u6';

-- First Test User u3 Permissions: User Can Call Secure View Only --
SELECT TOP 1 * FROM Components; -- [FAIL]
SELECT * FROM dbo.vw_u3MachineAccess; -- [PASS]

REVERT;

-- Add User u2 Permissions: Allow Read All Tables; Still Denied SELECT FROM Engineers/PayRate Tables --
GRANT SELECT ON SCHEMA::dbo TO dbr6;

EXECUTE AS USER = 'u6';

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
GO