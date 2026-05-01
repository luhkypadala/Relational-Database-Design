-- Author: Matthew Carosella

USE Factory;
GO

CREATE OR ALTER PROC sp1
    @machine  VARCHAR(10) = 'm1',
    @engineer VARCHAR(10) = 'e01'
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM OperatingSchedules
        WHERE EID = @engineer
          AND MID = @machine
          AND Day IN ('S', 'M', 'T')
    )
        SELECT 'NO' AS Result;
    ELSE
        SELECT 'YES' AS Result;
END
GO

-- Test script
EXEC sp1 'm1', 'e01';
EXEC sp1 'm4', 'e02';
EXEC sp1 default, default;
EXEC sp1 'm2', default;
GO