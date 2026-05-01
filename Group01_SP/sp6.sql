-- Author: Logan Stearns

--#############################--
--     Initialize udf2.sql     --
--#############################--

CREATE OR ALTER FUNCTION udf2()
RETURNS TABLE
AS
RETURN
(
    SELECT 
        E.EID,
        E.Ename,
        ISNULL(SUM(PR.HourlyRate), 0) AS WeeklyIncome
    FROM Engineers E
    LEFT JOIN OperatingSchedules OS 
        ON E.EID = OS.EID
    LEFT JOIN PayRate PR 
        ON OS.Day = PR.Day
    GROUP BY E.EID, E.Ename
);
GO

--#############################--
--         END udf2.sql        --
--#############################--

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
--        INITIALIZE sp5       --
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

--#############################--
--           BEGIN sp6         --
--#############################--
CREATE OR ALTER PROC sp6
AS
BEGIN
    SET NOCOUNT ON;

        -- Insert New Machine Using sp5 --
        DECLARE @NewMachines AS MachineType;
        INSERT INTO @NewMachines (MID, YearInstalled, Cost)
        VALUES ('M99', 2023, 1205000);

        EXEC sp5 @NewMachines;

        -- Insert New Component Into Components Table --
        INSERT INTO Components (CID, Color, AmountInStock, Price)
        VALUES ('C7', 'yellow', 110, 142.50);

        -- Insert New Key Components for M99 --
        INSERT INTO KeyComponents (MID, CID, Color, Quantity)
        VALUES 
            ('M99', 'C10', 'brown', 5),
            ('M99', 'C10', 'blue', 12),
            ('M99', 'C7', 'yellow', 1);

        -- Identify Engineer With Second Lowest Weekly Income --
        DECLARE @EIDSecondLowest VARCHAR(10);
        SELECT TOP 1 @EIDSecondLowest = EID
        FROM
        (
            SELECT E.EID, U.WeeklyIncome,
                   ROW_NUMBER() OVER (ORDER BY U.WeeklyIncome ASC) AS rn
            FROM Engineers E
            JOIN dbo.udf2() U
                ON E.EID = U.EID
        ) T
        WHERE rn = 2;

        -- Insert New Operating Schedule for M99 --
        INSERT INTO OperatingSchedules (EID, MID, Day)
        VALUES 
            (@EIDSecondLowest, 'M99', 'W'),
            (@EIDSecondLowest, 'M99', 'R');
END;
GO
--#############################--
--            END sp6          --
--#############################--

--#############################--
--    EPHEMERAL TEST OF sp6    --
--#############################--

BEGIN TRANSACTION;
    EXEC sp6;

-- Verify Tables Were Updated --
SELECT * FROM Components
    WHERE CID = 'C7' AND Color = 'yellow';

SELECT * FROM Machines
    WHERE MID = 'M99';

SELECT * FROM KeyComponents
    WHERE MID = 'M99';

SELECT * FROM OperatingSchedules
    WHERE MID = 'M99';

ROLLBACK TRANSACTION; -- RESET CHANGES

--#############################--
--      END EPHEMERAL TEST     --
--#############################--

-- Actually Run sp6 to Commit Changes to DB --
EXEC sp6;