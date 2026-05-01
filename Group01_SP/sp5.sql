-- Author: Logan Stearns

--#############################--
-- Drop/Initialize MachineType --
--#############################--
IF OBJECT_ID('sp5', 'P') IS NOT NULL
    DROP PROCEDURE sp5;
GO

IF TYPE_ID('MachineType') IS NOT NULL
    DROP TYPE MachineType;
GO

CREATE TYPE MachineType AS TABLE
(
    MID VARCHAR(10),
    YearInstalled INT,
    Cost DECIMAL(12,2)
);
GO
--#############################--
--     END MachineType Init    --
--#############################--

--#############################--
--          BEGIN sp5          --
--#############################--
CREATE OR ALTER PROC sp5
    @NewMachines MachineType READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Insert New Values Into Machines Table --
        INSERT INTO Machines (MID, YearInstalled, Cost)
        SELECT MID, YearInstalled, Cost
        FROM @NewMachines;

        PRINT 'New machines successfully copied.';
    END TRY

    BEGIN CATCH
        -- Handle Errors When Inserting --
        PRINT 'New machines failed to copy.';
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(10));
        PRINT 'Error Message: ' + ERROR_MESSAGE();
    END CATCH
END;
GO
--#############################--
--           END sp5           --
--#############################--

-- Case 1: Inserting New VALID Machines --
DECLARE @TestMachines MachineType;

INSERT INTO @TestMachines (MID, YearInstalled, Cost)
VALUES 
('M10', 2020, 500000),
('M11', 2021, 750000);

EXEC sp5 @TestMachines;
/* EXPECTED: New machines successfully copied. */

-- Case 2: Inserting Duplicate MID to cause FAILURE --
DECLARE @TestMachines2 MachineType;

INSERT INTO @TestMachines2 (MID, YearInstalled, Cost)
VALUES 
('M1', 2022, 999999);

EXEC sp5 @TestMachines2;
/*  EXPECTED: New machines failed to copy.
    Error Number:
    Error Message:
*/
