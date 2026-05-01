-- Author: Logan Stearns

USE Factory;
GO

--#################################################--
-- INCLUDE sec3 Login/User/Permissions/Secure View --
--#################################################--
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g3')
BEGIN
    CREATE LOGIN g3
    WITH PASSWORD = 'g3';
END
GO

-- Create User g3 Using g3 Login --
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u3')
BEGIN
    CREATE USER u3
    FOR LOGIN g3;
END
GO

-- Deny Direct Table Access --
DENY INSERT, UPDATE, DELETE ON SCHEMA::dbo TO u3;
GO

-- Create Secure View to Only Allow Access Based on Component Cost Criteria --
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

-- Only Allow Access to Secure View --
GRANT SELECT ON dbo.vw_u3MachineAccess TO u3;
GO
--#################################################--
--   END sec3 Login/User/Permissions/Secure View   --
--#################################################--

-- Create Login g4 --
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g4')
BEGIN
    CREATE LOGIN g4
    WITH PASSWORD = 'g4';
END
GO

-- Change User u3 to Login g4 --
ALTER USER u3 WITH LOGIN = g4;
GO

-- Disable Login g3 --
ALTER LOGIN g3 DISABLE;
GO

-- Rename User u3 to u4 --
ALTER USER u3 WITH NAME = u4;
GO

-- Change User u4 Password --
ALTER LOGIN g4 WITH PASSWORD = 'g4-for-u3';
GO

--###############################--
--          Test Section         --
--###############################--

-- [FAIL] Attempt to Login With g3 --
BEGIN TRY
    EXECUTE AS LOGIN = 'g3';
    PRINT '[FAIL] g3 SHOULD NOT BE ABLE TO LOGIN';
    REVERT;
END TRY
BEGIN CATCH
    PRINT '[PASS] g3 LOGIN IS DISABLED'; -- Should print this
END CATCH;
GO

-- [PASS] Attempt to Login With g4 --
EXECUTE AS LOGIN = 'g4';
EXECUTE AS USER = 'u4';

-- [FAIL] Verify u4 Inherited u3 Permissions --
SELECT * FROM Machines;
SELECT * FROM KeyComponents;
SELECT * FROM Components;

-- [PASS] User Can Call Secure View Only --
SELECT * FROM dbo.vw_u3MachineAccess;

-- Revert Impersonation; Return to dbo Login --
REVERT;
REVERT;
GO

-- Verfiy That u3 Is Removed From Database --
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u3')
    PRINT '[PASS] u3 NO LONGER EXISTS IN DB'; -- Should print this
ELSE
    PRINT '[FAIL] u3 STILL EXISTS';
GO

/* 
Test Physical Connection:
    - Disconnect from SQLEXPRESS
    - Click "Connect Object Explorer"
    - Change Authentication to "SQL Server Authentication"
    - [FAIL] Attempt Login as User u3 (g3/u3)
    - [FAIL] Attempt Login as User u4 Using Password u4 (g4/g4)
    - [PASS] Attempt Login as User u4 Using Password g4-for-u3 (g4/g4-for-u3)
*/