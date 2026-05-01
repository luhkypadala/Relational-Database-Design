-- Author: Matthew Carosella

USE master;
GO

IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'g9')
BEGIN
    ALTER LOGIN g9 WITH PASSWORD = 'g9';
END
ELSE
BEGIN
    CREATE LOGIN g9 WITH PASSWORD = 'g9', CHECK_POLICY = OFF;
END
GO

USE Factory;
GO

IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'u9')
BEGIN
    DROP USER u9;
END
GO

CREATE USER u9 FOR LOGIN g9;
GO

IF OBJECT_ID('dbo.v_u9_OperatingSchedules_MTW', 'V') IS NOT NULL
BEGIN
    DROP VIEW dbo.v_u9_OperatingSchedules_MTW;
END
GO

CREATE VIEW dbo.v_u9_OperatingSchedules_MTW
AS
SELECT
    EID,
    MID,
    Day
FROM dbo.OperatingSchedules
WHERE Day IN ('M', 'T', 'W');
GO

DENY SELECT, INSERT, UPDATE, DELETE ON dbo.OperatingSchedules TO u9;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.Engineers TO u9;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.Machines TO u9;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.PayRate TO u9;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.Components TO u9;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.KeyComponents TO u9;
GO

GRANT SELECT ON dbo.v_u9_OperatingSchedules_MTW TO u9;
GO

-- Test 1: u9 can read only monday/tuesday/wednesday schedules through the view
EXECUTE AS USER = 'u9';
SELECT * 
FROM dbo.v_u9_OperatingSchedules_MTW
ORDER BY Day, MID, EID;
REVERT;
GO

-- Test 2: u9 cant read the base OperatingSchedules table directly
BEGIN TRY
    EXECUTE AS USER = 'u9';
    SELECT * FROM dbo.OperatingSchedules;
    REVERT;
END TRY
BEGIN CATCH
    REVERT;
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 3: verify no rows outside monday, tuesday, wednesday are visible through the authorized object
EXECUTE AS USER = 'u9';
SELECT *
FROM dbo.v_u9_OperatingSchedules_MTW
WHERE Day NOT IN ('M', 'T', 'W');
REVERT;
GO

-- Test 4: u9 cant modify OperatingSchedules
BEGIN TRY
    EXECUTE AS USER = 'u9';
    INSERT INTO dbo.OperatingSchedules(EID, MID, Day)
    VALUES ('e01', 'm1', 'M');
    REVERT;
END TRY
BEGIN CATCH
    REVERT;
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 5: u9 cannot read other tables
BEGIN TRY
    EXECUTE AS USER = 'u9';
    SELECT * FROM dbo.Engineers;
    REVERT;
END TRY
BEGIN CATCH
    REVERT;
    PRINT ERROR_MESSAGE();
END CATCH;
GO