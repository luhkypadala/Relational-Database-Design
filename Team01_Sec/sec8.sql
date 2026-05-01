-- Author: Logan Stearns

USE Factory;
GO

--########################################--
--               Create sp1               --
--########################################--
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
--########################################--
--                 End sp1                --
--########################################--

--########################################--
--              Create udf4               --
--########################################--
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
--########################################--
--                End udf4                --
--########################################--

--########################################--
--               Create sp3               --
--########################################--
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
--########################################--
--                End sp1                 --
--########################################--

-- Create User u8 WITHOUT Login --
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'u8')
BEGIN
    CREATE USER u8 WITHOUT LOGIN;
END
GO

-- Grant MINIMUM Permissions; Only Has Access to sp1 & sp3 --
GRANT EXECUTE ON dbo.sp1 TO u8;
GRANT EXECUTE ON dbo.sp3 TO u8;
GO

--########################################--
--                 TESTING                --
--########################################--
EXECUTE AS USER = 'u8';

-- [PASS] Execute sp1 --
BEGIN TRY
    EXEC dbo.sp1;
    PRINT '[PASS] u8 Can Execute sp1';
END TRY
BEGIN CATCH
    PRINT '[FAIL] u8 Cannot Execute sp1';
END CATCH;

-- [PASS] Execute sp3 --
DECLARE @EID VARCHAR(10), @Name VARCHAR(100), @Hire DATE;

BEGIN TRY
    EXEC sp3 @EID OUTPUT, @Name OUTPUT, @Hire OUTPUT;
        SELECT 
        @EID AS MentorEID,
        @Name AS MentorName,
        ISNULL(CONVERT(VARCHAR(20), @Hire, 23), 'n/a') AS MentorHireDate; -- Convert MentorHireDate to VARCHAR to display 'n/a'
        /* EXPECTED: e01 | KP | 2021-03-18 */
    PRINT '[PASS] u8 Can Execute sp3';
END TRY
BEGIN CATCH
    PRINT '[FAIL] u8 Cannot Execute sp3';
END CATCH;

-- [FAIL] Should NOT Accesst Tables Directly (Minimum Privilege Check) --
BEGIN TRY
    SELECT * FROM Engineers;
    PRINT '[FAIL] u8 SHOULD NOT Have Direct Table Access';
END TRY
BEGIN CATCH
    PRINT '[PASS] u8 Has Minimal Permissions';
END CATCH;

REVERT;
GO