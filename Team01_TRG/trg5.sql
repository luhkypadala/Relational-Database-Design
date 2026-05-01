-- Author: Matthew Carosella

USE Factory;
GO

IF USER_ID('managerJames') IS NULL
    CREATE USER managerJames WITHOUT LOGIN;
GO

IF USER_ID('trg5Tester') IS NULL
    CREATE USER trg5Tester WITHOUT LOGIN;
GO

GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.PayRate TO managerJames;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.PayRate TO trg5Tester;
GO

CREATE OR ALTER TRIGGER trg5
ON dbo.PayRate
FOR INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted)
       AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        RAISERROR('Action aborted: no additional hourly rate row can be added to PayRate while trg5 is active.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM deleted)
       AND NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        RAISERROR('Action aborted: no existing hourly rate row can be deleted from PayRate while trg5 is active.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    IF UPDATE(Day)
    BEGIN
        RAISERROR('Action aborted: changing the Day value of any existing PayRate row is not permitted while trg5 is active.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    IF UPDATE(HourlyRate)
    BEGIN
        DECLARE @currentUser SYSNAME = USER_NAME();
        DECLARE @currentLogin SYSNAME = SUSER_SNAME();
        DECLARE @authorised BIT = 0;

        IF @currentUser = 'dbo' SET @authorised = 1;
        IF @currentUser = 'managerJames' SET @authorised = 1;
        IF IS_SRVROLEMEMBER('securityadmin', @currentLogin) = 1 SET @authorised = 1;
        IF IS_SRVROLEMEMBER('serveradmin', @currentLogin) = 1 SET @authorised = 1;
        IF IS_SRVROLEMEMBER('sysadmin', @currentLogin) = 1 SET @authorised = 1;

        IF @authorised = 0
        BEGIN
            RAISERROR('Action aborted: only dbo, managerJames, or a login in securityadmin, serveradmin, or sysadmin may change HourlyRate values in PayRate.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END
    END
END;
GO

ALTER TABLE dbo.OperatingSchedules
NOCHECK CONSTRAINT FK_OperatingSchedules_PayRate;
GO

DISABLE TRIGGER ALL ON dbo.PayRate;
GO
ENABLE TRIGGER trg5 ON dbo.PayRate;
GO

PRINT 'Initial PayRate data';
SELECT * 
FROM dbo.PayRate;
GO

-- Test 1: authorized HourlyRate change by managerJames -> should succeed 
BEGIN TRANSACTION;
    EXECUTE AS USER = 'managerJames';
        UPDATE dbo.PayRate
        SET HourlyRate = HourlyRate + 1
        WHERE Day = 'M';
    REVERT;

    SELECT * 
    FROM dbo.PayRate
    WHERE Day = 'M';
ROLLBACK TRANSACTION;
GO

-- Test 2: unauthorized HourlyRate change by trg5Tester -> should fail
BEGIN TRANSACTION;
    EXECUTE AS USER = 'trg5Tester';
        UPDATE dbo.PayRate
        SET HourlyRate = HourlyRate + 1
        WHERE Day = 'T';
    REVERT;

    SELECT * 
    FROM dbo.PayRate
    WHERE Day = 'T';
ROLLBACK TRANSACTION;
GO

-- Test 3: INSERT into PayRate -> should fail
BEGIN TRANSACTION;
    INSERT INTO dbo.PayRate(Day, HourlyRate)
    VALUES('X', 99.99);

    SELECT * 
    FROM dbo.PayRate;
ROLLBACK TRANSACTION;
GO

-- Test 4: DELETE from PayRate -> should fail
BEGIN TRANSACTION;
    DELETE FROM dbo.PayRate
    WHERE Day = 'W';

    SELECT * 
    FROM dbo.PayRate;
ROLLBACK TRANSACTION;
GO

-- 'Test 5: UPDATE Day value -> should fail';
BEGIN TRANSACTION;
    UPDATE dbo.PayRate
    SET Day = 'Z'
    WHERE Day = 'F';

    SELECT * 
    FROM dbo.PayRate;
ROLLBACK TRANSACTION;
GO