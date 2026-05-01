-- Author: Logan Stearns

USE Factory;
GO

-- Create All g5 Logins --
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g5')
    CREATE LOGIN g5 WITH PASSWORD = 'g5';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g5a')
    CREATE LOGIN g5a WITH PASSWORD = 'g5a';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g5b')
    CREATE LOGIN g5b WITH PASSWORD = 'g5b';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g5c')
    CREATE LOGIN g5c WITH PASSWORD = 'g5c';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g5d')
    CREATE LOGIN g5d WITH PASSWORD = 'g5d';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'g5e')
    CREATE LOGIN g5e WITH PASSWORD = 'g5e';
GO

-- Create User u5 --
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u5')
    CREATE USER u5 FOR LOGIN g5;
GO

-- Allow User u5 to Create New Users AND Allow Subusers to Create New Users --
GRANT ALTER ANY USER TO u5 WITH GRANT OPTION;
GO

-- Verify User u5 Can Create New User u5a --
EXECUTE AS USER = 'u5';
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u5a')
BEGIN
    CREATE USER u5a FOR LOGIN g5a;
    GRANT ALTER ANY USER TO u5a WITH GRANT OPTION; -- Grant Permission to Create New Users to User u5a
    PRINT '[PASS] u5 created u5a';
END
REVERT;
GO

-- Verify User u5a Can Create New User u5b --
EXECUTE AS USER = 'u5a';
BEGIN TRY
    IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u5b')
    BEGIN
        CREATE USER u5b FOR LOGIN g5b;
        GRANT ALTER ANY USER TO u5b WITH GRANT OPTION; -- Still Allow Subusers to Create New Users
        PRINT '[PASS] USER u5a CAN CREATE USER u5b';
    END
END TRY
BEGIN CATCH
    PRINT '[FAIL] USER u5a CANNOT CREATE USER u5b';
END CATCH;

REVERT;
GO

-- Remove Ability for Subusers to Create New Users; Still Allow Permission to User u5 --
DENY ALTER ANY USER TO u5a;
DENY ALTER ANY USER TO u5b;
GO

-- Verify Subuser u5a Cannot Create New Users --
EXECUTE AS USER = 'u5a';
BEGIN TRY
    CREATE USER u5c FOR LOGIN g5c;
    PRINT '[FAIL] USER u5a SHOULD NOT BE ABLE TO CREATE NEW USERS';
END TRY
BEGIN CATCH
    PRINT '[PASS] USER u5a CANNOT CREATE NEW USERS';
END CATCH;

REVERT;
GO

-- Verify Subuser u5b Cannot Create New Users --
EXECUTE AS USER = 'u5b';
BEGIN TRY
    CREATE USER u5d FOR LOGIN g5d;
    PRINT '[FAIL] USER u5b SHOULD NOT BE ABLE TO CREATE NEW USERS';
END TRY
BEGIN CATCH
    PRINT '[PASS] USER u5b CANNOT CREATE NEW USERS';
END CATCH;

REVERT;
GO

-- Remove Ability for User u5 to Create New Users --
REVOKE ALTER ANY USER FROM u5 CASCADE;
GO

-- Verify User u5 Cannot Create New Users --
EXECUTE AS USER = 'u5';

BEGIN TRY
    CREATE USER u5e FOR LOGIN g5e;
    PRINT '[FAIL] USER u5 SHOULD NOT BE ABLE TO CREATE NEW USERS';
END TRY
BEGIN CATCH
    PRINT '[PASS] USER u5 CANNOT CREATE NEW USERS';
END CATCH;

REVERT;
GO