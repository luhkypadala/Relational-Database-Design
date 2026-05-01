-- Author: Logan Stearns

USE Factory;
GO

CREATE OR ALTER FUNCTION udf8
(
    @MID1 VARCHAR(3),
    @MID2 VARCHAR(3)
)
RETURNS VARCHAR(3)
AS
BEGIN
    DECLARE @Cost1 DECIMAL(10,2);
    DECLARE @Cost2 DECIMAL(10,2);

    -- Validate machine IDs
    IF NOT EXISTS (SELECT 1 FROM Machines WHERE MID = @MID1)
       OR NOT EXISTS (SELECT 1 FROM Machines WHERE MID = @MID2)
    BEGIN
        RETURN 'xx';
    END

    -- Cost for machine 1
    SELECT @Cost1 = SUM(PR.HourlyRate)
    FROM OperatingSchedules OS
    JOIN PayRate PR ON OS.Day = PR.Day
    WHERE OS.MID = @MID1;

    -- Cost for machine 2
    SELECT @Cost2 = SUM(PR.HourlyRate)
    FROM OperatingSchedules OS
    JOIN PayRate PR ON OS.Day = PR.Day
    WHERE OS.MID = @MID2;

    -- Compare costs
    IF @Cost1 = @Cost2
        RETURN '==';
    ELSE IF @Cost1 > @Cost2
        RETURN @MID1;
    ELSE
        RETURN @MID2;

    RETURN 'xx';
END;
GO

-- Test with two valid machines
SELECT dbo.udf8('m1','m5') AS Result;
/* 
m1 has 7 entries in OperatingSchedules (M, T, W, R, F, Sa, S). Total Cost: $502
m5 has 4 entries in OperatingSchedules (M, W, F, F). Total Cost: $265
*/

-- Second test with two valid machines
SELECT dbo.udf8('m2','m4') AS Result;
/*
m2 has 6 entries in OperatingSchedules (M, W, F, Sa, S, S). Total Cost: $480
m4 has 7 entries in OperatingSchedules (M, T, W, R, F, Sa, S). Total Cost: $502
*/

-- Test with equal cost machines
SELECT dbo.udf8('m1','m4') AS Result;
/*
m1 has 7 entries in OperatingSchedules (M, T, W, R, F, Sa, S). Total Cost: $502
m4 has 7 entries in OperatingSchedules (M, T, W, R, F, Sa, S). Total Cost: $502
*/

-- Test with invalid MID
SELECT dbo.udf8('m1','xyz') AS Result;