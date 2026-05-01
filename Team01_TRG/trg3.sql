-- Author: Logan Stearns

USE Factory;
GO

-- Disable All Other Triggers in DB --
DISABLE TRIGGER ALL ON DATABASE;
GO

--###############################--
--          Create trg3          --
--###############################--
CREATE OR ALTER TRIGGER trg3
ON dbo.Engineers
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Check For Invalid Engineer Names - Can Only Be 2 Uppercase Letters --
    IF EXISTS (
        SELECT 1
        FROM inserted
        -- Needed to Use Latin1_General_CS_AS; The [A-Z][A-Z] Comparison Still Allowed Case-Insensitivity --
        -- CS = Case Sensitive; AS = Accent Sensitive --
        WHERE inserted.Ename COLLATE Latin1_General_CS_AS <> UPPER(inserted.Ename)
           OR inserted.Ename NOT LIKE '[A-Z][A-Z]'
    )
    BEGIN
        DECLARE @InvalidNames NVARCHAR(MAX);

        -- Conact All Invalid Names Into Single String For Output --
        SELECT @InvalidNames = STRING_AGG(Ename, ', ')
        FROM inserted
        WHERE inserted.Ename COLLATE Latin1_General_CS_AS <> UPPER(inserted.Ename)
           OR inserted.Ename NOT LIKE '[A-Z][A-Z]';

        -- Display Error and Associated Name(s) --
        RAISERROR(
            'Operation aborted: Engineer name(s) not valid (must be 2 uppercase letters): %s',
            16, 1, @InvalidNames
        );

        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
--###############################--
--           END trg3           --
--###############################--

-- View Initial Table --
SELECT * FROM Engineers;
GO

-- [PASS] Insert Name AB --
INSERT INTO Engineers(EID, Ename, DateHired)
VALUES ('e101', 'AB', '2026-04-07');
GO

-- [FAIL] Insert Name jR; Lowercase Detected --
INSERT INTO Engineers(EID, Ename, DateHired)
VALUES ('e102', 'jR', '2025-01-01');
GO

-- [FAIL] Insert Names H3 & L#; Number & Symbol Detected --
INSERT INTO Engineers(EID, Ename, DateHired)
VALUES ('e103', 'H3', '2020-06-20'), ('E104', 'L#', '2021-11-10');
GO

-- View Final Table --
-- Should Only See 1 New Record: e101 | AB | 2026-04-07 | NULL | NULL | NULL --
SELECT * FROM Engineers;
GO