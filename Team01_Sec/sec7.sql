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

--########################################--
--            Create Role drb6            --
--########################################--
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

-- Create Users u6 and u7 WITHOUT Logins --
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u6')
    CREATE USER u6 WITHOUT LOGIN;

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u7')
    CREATE USER u7 WITHOUT LOGIN;
GO

-- Add Users u6 and u7 to Role drb6 --
ALTER ROLE dbr6 ADD MEMBER u6;
ALTER ROLE dbr6 ADD MEMBER u7;
GO

-- Add Role dbr6 to Built-in Role db_datawriter --
ALTER ROLE db_datawriter ADD MEMBER dbr6;
GO

-- Explicity Restrict Ability for dbr6 Member to Update Machine Cost & Component Price --
-- Already Handled by u2 Permission Assignments; Just Stated Here for Question Auditing --
DENY UPDATE ON dbo.Machines (Cost) TO dbr6;
DENY UPDATE ON dbo.Components (Price) TO dbr6;
GO

--########################################--
--                TESTING                 --
--########################################--
EXECUTE AS USER = 'u6'; -- Test User u6

-- First Test User u3 Permissions: User Can Call Secure View Only --
SELECT TOP 1 * FROM Components; -- [FAIL]
SELECT * FROM dbo.vw_u3MachineAccess; -- [PASS]

REVERT;

-- Add User u2 Permissions: Allow Read All Tables; Still Denied SELECT FROM Engineers/PayRate Tables --
GRANT SELECT ON SCHEMA::dbo TO dbr6;

EXECUTE AS USER = 'u7'; -- Test User u7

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

-- [FAIL] Attempt Machine Cost Update --
BEGIN TRY
    UPDATE Machines SET Cost = 999999 WHERE MID = 'm98';
    PRINT '[FAIL] u6 SHOULD NOT Update Machine Cost';
END TRY
BEGIN CATCH
    PRINT '[PASS] u6 Cannot Update Machine Cost';
END CATCH;

-- [FAIL] Attempt Component Price Update --
BEGIN TRY
    UPDATE Components SET Price = 999 WHERE CID = 'c1';
    PRINT '[FAIL] u6 SHOULD NOT Update Component Price';
END TRY
BEGIN CATCH
    PRINT '[PASS] u6 Cannot Update Component Price';
END CATCH;

REVERT;
GO

-- Verify User Role Memberships --
SELECT 
    USER_NAME(member_principal_id) AS UserName,
    USER_NAME(role_principal_id) AS RoleName
FROM sys.database_role_members
WHERE USER_NAME(member_principal_id) IN ('u6','u7');
GO