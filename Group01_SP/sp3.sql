-- Author: Logan Stearns

--##############--
--   udf4.sql   --
--##############--
CREATE OR ALTER FUNCTION dbo.udf4(@MID VARCHAR(10))
RETURNS TABLE
AS
RETURN
(
    WITH ComponentCosts AS
    (
        SELECT 
            KC.MID,
            KC.CID,
            KC.Quantity,
            (C.Price * KC.Quantity) AS TotalComponentCost
        FROM KeyComponents KC
        JOIN Components C 
            ON KC.CID = C.CID 
           AND KC.Color = C.Color
        WHERE KC.MID = @MID
    )
    
    SELECT 
        M.MID,

        -- Total Cost
        M.Cost + ISNULL(SUM(CC.TotalComponentCost), 0) AS TotalCost,
        
        -- Avg Component Cost
        CASE 
            WHEN SUM(CC.Quantity) = 0 THEN 0
            ELSE CAST(ROUND(SUM(CC.TotalComponentCost) * 1.0 / SUM(CC.Quantity), 2) AS DECIMAL(10, 2))
        END AS AvgComponentCost,
        
        -- Most Expensive Component
        (
            SELECT TOP 1 CID
            FROM ComponentCosts
            ORDER BY TotalComponentCost DESC
        ) AS MostExpensiveCID
        
    FROM Machines M
    LEFT JOIN ComponentCosts CC
        ON M.MID = CC.MID
    WHERE M.MID = @MID
    GROUP BY M.MID, M.Cost
);
GO
--##############--
-- END udf4.sql --
--##############--

--##############--
--   BEGIN sp3  --
--##############--
CREATE OR ALTER PROC sp3
    @MentorEID VARCHAR(10) OUTPUT,
    @MentorName VARCHAR(100) OUTPUT,
    @MentorHireDate DATE OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TargetMID VARCHAR(10);
    DECLARE @TargetEID VARCHAR(10);

    -- Find Machine with Highest Avg Cost --
    SELECT TOP 1 @TargetMID = M.MID
    FROM Machines M
    CROSS APPLY dbo.udf4(M.MID) U
    ORDER BY U.AvgComponentCost DESC;

    -- Find Engineer Who Operates Machine --
    SELECT TOP 1 @TargetEID = OS.EID
    FROM OperatingSchedules OS
    WHERE OS.MID = @TargetMID;

    -- Get Mentor Info of Identified Engineer --
    SELECT 
        @MentorEID = E2.EID,
        @MentorName = E2.Ename,
        @MentorHireDate = E2.DateHired
    FROM Engineers E1
    LEFT JOIN Engineers E2
        ON E1.MentorID = E2.EID
    WHERE E1.EID = @TargetEID;

    -- Handle No Mentor Found --
    IF @MentorEID IS NULL
    BEGIN
        SET @MentorEID = 'n/a';
        SET @MentorName = 'n/a';
        SET @MentorHireDate = NULL; -- Later Changed to 'n/a'
    END
END;
GO
--##############--
--    END sp3   --
--##############--

-- Case 1: Engineer Has a Mentor --
DECLARE @EID VARCHAR(10), @Name VARCHAR(100), @Hire DATE;

EXEC sp3 @EID OUTPUT, @Name OUTPUT, @Hire OUTPUT;

SELECT 
    @EID AS MentorEID,
    @Name AS MentorName,
    ISNULL(CONVERT(VARCHAR(20), @Hire, 23), 'n/a') AS MentorHireDate; -- Convert MentorHireDate to VARCHAR to display 'n/a'
/* EXPECTED: e01 | KP | 2021-03-18 */

-- Case 2: Force No Mentor; Use udf4 to Set MentorID to NULL --
UPDATE Engineers
SET MentorID = NULL
WHERE EID = (
    SELECT TOP 1 OS.EID
    FROM OperatingSchedules OS
    WHERE OS.MID = (
        SELECT TOP 1 M.MID
        FROM Machines M
        CROSS APPLY dbo.udf4(M.MID) U
        ORDER BY U.AvgComponentCost DESC
    )
);

-- Run sp3 Again with NULL MentorID --
EXEC sp3 @EID OUTPUT, @Name OUTPUT, @Hire OUTPUT;

SELECT 
    @EID AS MentorEID,
    @Name AS MentorName,
    ISNULL(CONVERT(VARCHAR(20), @Hire, 23), 'n/a') AS MentorHireDate; -- Convert MentorHireDate to VARCHAR to display 'n/a'
/* EXPECTED: n/a | n/a | n/a */