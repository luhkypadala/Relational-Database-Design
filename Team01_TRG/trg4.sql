-- Author: David Robinson

USE Factory;
GO

-- Disable All Other Triggers in DB --
DISABLE TRIGGER ALL ON DATABASE;
GO

--###############################--
--          Create trg4          --
--###############################--
CREATE OR ALTER TRIGGER trg4
ON OperatingSchedules
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT o.EID, o.Day
        FROM OperatingSchedules o
        JOIN inserted i
            ON o.EID = i.EID
           AND o.Day = i.Day
        GROUP BY o.EID, o.Day
        HAVING COUNT(*) > 2
    )
    BEGIN
        RAISERROR('Scheduling Aborted: An engineer cannot operate more than two machines on the same day.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
--###############################--
--           END trg4            --
--###############################--

--###############################--
--          TEST trg4            --
--###############################--
-- View Initial Schedules --
SELECT * FROM OperatingSchedules
ORDER BY EID, Day;
GO

-- [PASS] Engineer e02 Operates No Machines on Saturday --
INSERT INTO OperatingSchedules
VALUES ('e02', 'm1', 'Sa');
GO

-- [FAIL] Engineer e02 Already Operates 2 Machines on Monday --
INSERT INTO OperatingSchedules(EID, MID, Day)
VALUES ('e02', 'm3', 'M');
GO

SELECT * FROM OperatingSchedules
ORDER BY EID, Day;
GO