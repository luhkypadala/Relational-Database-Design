-- Author: Matthew Carosella

USE Factory;
GO

CREATE OR ALTER PROC sp2
    @MID     NVARCHAR(50),
    @NewCost MONEY
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CostBefore MONEY;

    IF OBJECT_ID('dbo.MachineCostLog', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.MachineCostLog
        (
            LogNo INT IDENTITY(1000,1) PRIMARY KEY,
            MID NVARCHAR(50) NULL,
            CostBeforeChange MONEY NULL,
            CostAfterChange MONEY NULL,
            CostDifferenceChanged AS CONVERT(MONEY, CostBeforeChange - CostAfterChange),
            WhenChanged DATETIME NULL,
            ChangeByWhichLogin NVARCHAR(20) NULL,
            ChangeByWhichUser NVARCHAR(20) NULL
        );
    END;

    SELECT @CostBefore = Cost
    FROM Machines
    WHERE MID = @MID;

    INSERT INTO dbo.MachineCostLog
    (
        MID,
        CostBeforeChange,
        CostAfterChange,
        WhenChanged,
        ChangeByWhichLogin,
        ChangeByWhichUser
    )
    VALUES
    (
        @MID,
        @CostBefore,
        @NewCost,
        GETDATE(),
        CONVERT(NVARCHAR(20), ORIGINAL_LOGIN()),
        CONVERT(NVARCHAR(20), USER_NAME())
    );

    IF @CostBefore IS NULL
    BEGIN
        RETURN -1;
    END;

    IF ABS(@NewCost - @CostBefore) > (@CostBefore * 0.10)
    BEGIN
        RETURN -1;
    END;

    UPDATE Machines
    SET Cost = @NewCost
    WHERE MID = @MID;

    RETURN 1;
END
GO


-- Test script

-- 1. View machine cost before testing
SELECT *
FROM Machines;
GO

--Successful update attempt
DECLARE @Result1 INT;
EXEC @Result1 = sp2 @MID = 'm1', @NewCost = 1050;
SELECT ReturnValue_For_Test1 = @Result1;
GO

-- Check machine table after successful update
SELECT *
FROM Machines
WHERE MID = 'm1';
GO

-- Check log table after successful update
SELECT *
FROM dbo.MachineCostLog
WHERE MID = 'm1';
GO


-- 3. Failed update attempt (more than 10%)
DECLARE @Result2 INT;
EXEC @Result2 = sp2 @MID = 'm1', @NewCost = 2000;
SELECT ReturnValue_For_Test2 = @Result2;
GO

-- Confirm machine cost did not change
SELECT *
FROM Machines
WHERE MID = 'm1';
GO

-- Confirm failed attempt was still logged
SELECT *
FROM dbo.MachineCostLog
WHERE MID = 'm1';
GO


-- 4. Another successful decrease within 10%
DECLARE @Result3 INT;
EXEC @Result3 = sp2 @MID = 'm2', @NewCost = 900;
SELECT ReturnValue_For_Test3 = @Result3;
GO

SELECT *
FROM Machines
WHERE MID = 'm2';
GO

SELECT *
FROM dbo.MachineCostLog
WHERE MID = 'm2';
GO


-- 5. Invalid MID test
DECLARE @Result4 INT;
EXEC @Result4 = sp2 @MID = 'm999', @NewCost = 500;
SELECT ReturnValue_For_Test4 = @Result4;
GO

-- The invalid attempt is still logged
SELECT *
FROM dbo.MachineCostLog
WHERE MID = 'm999';
GO