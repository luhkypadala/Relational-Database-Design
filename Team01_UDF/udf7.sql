-- Author: Matthew Carosella
USE Factory;
GO

DROP FUNCTION IF EXISTS dbo.udf7;
GO

CREATE OR ALTER FUNCTION dbo.udf7()
RETURNS TABLE
AS
RETURN
(
    SELECT
        E.EID AS EngineerEID,
        M.EID AS MentorEID,
        MM.EID AS MentorsMentorEID
    FROM Engineers E
    JOIN Engineers M
        ON E.MentorID = M.EID
    JOIN Engineers MM
        ON M.MentorID = MM.EID
);
GO

-- Test Function
SELECT *
FROM dbo.udf7();
GO