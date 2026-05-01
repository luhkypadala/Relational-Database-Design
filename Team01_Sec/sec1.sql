-- Author: Matthew Carosella

USE master;
GO

-- Step 1: Create or reset login g1
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'g1')
BEGIN
    ALTER LOGIN g1 WITH PASSWORD = 'g1';
END
ELSE
BEGIN
    CREATE LOGIN g1 WITH PASSWORD = 'g1', CHECK_POLICY = OFF;
END
GO

USE Factory;
GO

-- Step 2: Drop user if exists
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'u1')
BEGIN
    DROP USER u1;
END
GO

-- Step 3: Create user
CREATE USER u1 FOR LOGIN g1;
GO

-- Step 4: Add to db_owner role (co-owner)
ALTER ROLE db_owner ADD MEMBER u1;
GO

-- Test 1: Create table
PRINT 'Test 1: u1 can create a table';
BEGIN TRANSACTION;
BEGIN TRY
    EXECUTE AS USER = 'u1';

    CREATE TABLE dbo.TestTable_u1 (
        ID INT PRIMARY KEY,
        Name NVARCHAR(50)
    );

    PRINT 'Table created successfully by u1';

    REVERT;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    REVERT;
    ROLLBACK TRANSACTION;
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 2: Drop table
PRINT 'Test 2: u1 can drop a table';
BEGIN TRANSACTION;
BEGIN TRY
    EXECUTE AS USER = 'u1';

    CREATE TABLE dbo.TestTable_u1_drop (ID INT);

    DROP TABLE dbo.TestTable_u1_drop;

    PRINT 'Table dropped successfully by u1';

    REVERT;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    REVERT;
    ROLLBACK TRANSACTION;
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 3: Create stored procedure (FIXED)
PRINT 'Test 3: u1 can create a stored procedure';
BEGIN TRANSACTION;
BEGIN TRY
    EXECUTE AS USER = 'u1';

    EXEC('
        CREATE PROCEDURE dbo.TestProc_u1
        AS
        SELECT ''Hello from u1'' AS Message;
    ');

    PRINT 'Stored procedure created successfully';

    REVERT;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    REVERT;
    ROLLBACK TRANSACTION;
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 4: Drop stored procedure (FIXED)
PRINT 'Test 4: u1 can drop a stored procedure';
BEGIN TRANSACTION;
BEGIN TRY
    EXECUTE AS USER = 'u1';

    EXEC('
        CREATE PROCEDURE dbo.TestProc_u1_drop
        AS
        SELECT 1;
    ');

    DROP PROCEDURE dbo.TestProc_u1_drop;

    PRINT 'Stored procedure dropped successfully';

    REVERT;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    REVERT;
    ROLLBACK TRANSACTION;
    PRINT ERROR_MESSAGE();
END CATCH;
GO

-- Test 5: Create another user (proves co-owner)
PRINT 'Test 5: u1 can create another user';
BEGIN TRANSACTION;
BEGIN TRY
    EXECUTE AS USER = 'u1';

    CREATE USER tempUser WITHOUT LOGIN;

    PRINT 'User created successfully by u1';

    REVERT;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    REVERT;
    ROLLBACK TRANSACTION;
    PRINT ERROR_MESSAGE();
END CATCH;
GO