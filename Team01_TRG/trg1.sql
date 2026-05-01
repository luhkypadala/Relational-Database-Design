-- Author: Logan Stearns

USE Factory;
GO

--###############################--
-- Remove PK/FK to Test Triggers --
--###############################--
IF OBJECT_ID('FK_KeyComponents_Components', 'F') IS NOT NULL
BEGIN
    ALTER TABLE dbo.KeyComponents
    DROP CONSTRAINT FK_KeyComponents_Components;
END
GO

IF OBJECT_ID('PK_Components', 'PK') IS NOT NULL
BEGIN
    ALTER TABLE dbo.Components
    DROP CONSTRAINT PK_Components;
END
GO

-- Disable All Other Triggers in DB --
DISABLE TRIGGER ALL ON DATABASE;
GO

--###############################--
--          Create trg1          --
--###############################--
CREATE OR ALTER TRIGGER trg1
ON dbo.Components
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Enforce Rule #1: No Duplicate CID/Colors --
    IF EXISTS
    (
        SELECT 1
        FROM dbo.Components c
        JOIN inserted i
        ON c.CID = i.CID
        AND c.Color = i.Color
        GROUP BY c.CID, c.Color
        HAVING COUNT(*) > 1
    )
    BEGIN
        RAISERROR(
        'Operation aborted: A component cannot have duplicate colors for the same CID.',
        16,1);

        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Enforce Rule #2: Only Allow New Colors Pink, White, and Yellow -- 
    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE Color NOT IN ('pink','white','yellow')
    )
    BEGIN
        RAISERROR(
        'Operation aborted: Only colors pink, white, and yellow are allowed.',
        16,1);

        ROLLBACK TRANSACTION;
        RETURN;
    END

END;
GO
--###############################--
--            END trg1           --
--###############################--

-- View Initial Table --
SELECT * FROM Components;
GO

-- [VALID] INSERT --
INSERT INTO Components
VALUES ('C100','pink',50,10);
GO

-- [INVALID] INSERT | New Color Not Pink, White, or Yellow --
INSERT INTO Components
VALUES ('C101','blue',40,20);
GO

-- [INVALID] UPDATE | Duplicate CID/Color --
INSERT INTO Components
VALUES ('C100', 'pink', 999, 100);
GO

-- View Final Table --
-- Should Only See 1 New Record: C100 | pink | 50 | 10 --
SELECT * FROM Components;
GO