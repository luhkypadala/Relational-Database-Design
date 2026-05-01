-- Author: Matthew Carosella

USE Factory;
GO

CREATE OR ALTER FUNCTION udf6(@EID varchar(20))
RETURNS TABLE
AS
RETURN
(
    SELECT
        M.EID AS MentorEID,
        M.Ename AS MentorName,
        DATEDIFF(DAY, M.DateHired, E.DateHired) AS DaysBetweenHireAndMentoringStart,
        COUNT(DISTINCT OS.MID) AS TotalMachinesPerWeek,
        COUNT(DISTINCT OS.Day) AS TotalDaysPerWeek,
        U.WeeklyIncome
    FROM Engineers E
    JOIN Engineers M
        ON E.MentorID = M.EID
    LEFT JOIN OperatingSchedules OS
        ON M.EID = OS.EID
    JOIN dbo.udf2() U
        ON M.EID = U.EID
    WHERE E.EID = @EID
    GROUP BY
        M.EID,
        M.Ename,
        M.DateHired,
        E.DateHired,
        U.WeeklyIncome
);
GO

-- Test Function
SELECT * FROM dbo.udf6('E01'); -- Has Mentor
SELECT * FROM dbo.udf6('E05'); -- No Mentor
GO