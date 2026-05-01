-- Author: Logan Stearns

USE Factory;
GO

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

-- Test function
SELECT * FROM udf2();
/*
e01 has 5 entries in OperatingSchedules (M, W, F, Sa, S). Total Income: $385
e02 has 8 entries in OperatingSchedules (M, M, T, T, W, R, F, S). Total Income: $532
e03 has 7 entries in OperatingSchedules (M, T, W, R, F, Sa, S). Total Income: $502
e04 has 4 entries in OperatingSchedules (W, W, F, F). Total Income: $250
e05 has 0 entries in OperatingSchedules. Total Income: $0
e06 has 7 entries in OperatingSchedules (M, T, W, R, F, Sa, S). Total Income: $502
*/