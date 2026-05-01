-- Author: Logan Stearns

USE Factory;
GO

--###############################--
--   Remove FK to Test Triggers  --
--###############################--
IF OBJECT_ID('FK_KeyComponents_Machines', 'F') IS NOT NULL
BEGIN
    ALTER TABLE dbo.KeyComponents
    DROP CONSTRAINT FK_KeyComponents_Machines;
END
GO

-- Disable All Other Triggers in DB --
DISABLE TRIGGER ALL ON DATABASE;
GO

--###############################--
--          Create trg21         --
--###############################--
CREATE OR ALTER TRIGGER trg21
ON dbo.Machines
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if New/Updated Machine Has Entry in KeyComponents --
    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN dbo.KeyComponents k
            ON i.MID = k.MID
        GROUP BY i.MID
        HAVING COUNT(k.CID) = 0
    )
    BEGIN
        RAISERROR(
            'Operation aborted: Each machine must have at least one component in KeyComponents.',
            16,1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
--###############################--
--           END trg21           --
--###############################--

--###############################--
--          Create trg22         --
--###############################--
CREATE OR ALTER TRIGGER trg22
ON dbo.KeyComponents
AFTER DELETE, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if MID Will Have 0 Components in KeyComponents After Record Deletion --
    IF EXISTS (
        SELECT 1
        FROM deleted d
        LEFT JOIN dbo.KeyComponents k
            ON d.MID = k.MID
        GROUP BY d.MID
        HAVING COUNT(k.CID) = 0
    )
    BEGIN
        RAISERROR(
            'Operation aborted: Cannot remove the last component of a machine in KeyComponents.',
            16,1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
--###############################--
--            END trg22          --
--###############################--

--###############################--
--           TEST trg21          --
--###############################--
-- View Initial Machines Table --
SELECT * FROM Machines;
GO

-- [FAIL] Try to Add New Machine m100; Has No Entries in KeyComponents --
INSERT INTO Machines(MID, YearInstalled, Cost)
VALUES ('m100', 2024, 5000);
GO

-- Add m100 Component --
INSERT INTO KeyComponents(MID, CID, Color, Quantity)
VALUES ('m100','C9','brown',2);
GO

-- [PASS] m100 Can Now Be Inserted Into Machines --
INSERT INTO Machines(MID, YearInstalled, Cost)
VALUES ('m100', 2026, 999999);
GO

-- Verify m100 Record Exists --
SELECT * FROM Machines
WHERE MID = 'm100';
GO
--###############################--
--         END TEST trg21        --
--###############################--

--###############################--
--           TEST trg22          --
--###############################--
-- View Initial KeyComponents Table --
SELECT * FROM KeyComponents
WHERE MID = 'm4';
GO

-- [FAIL] Try to Delete Only Component for m4 --
DELETE FROM KeyComponents
WHERE MID = 'm4' AND CID = 'C3'; -- Should fail
GO

-- Add Second m4 Component --
INSERT INTO KeyComponents(MID, CID, Color, Quantity)
VALUES ('m4','C4','black',5);
GO

-- [PASS] Can Now Delete Original m4 Component --
DELETE FROM KeyComponents
WHERE MID = 'm4' AND CID = 'C3'; 
GO

-- [FAIL] Try to Change Only m4 Component to m5 --
UPDATE KeyComponents
SET MID = 'm5'
WHERE MID = 'm4';
GO

-- Verify Only m4 Entry is Now: m4 | C4 | black | 5 --
SELECT * FROM KeyComponents
WHERE MID = 'm4';
GO
--###############################--
--         END TEST trg22        --
--###############################--