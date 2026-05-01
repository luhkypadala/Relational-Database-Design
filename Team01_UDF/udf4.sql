-- Author: David Robinson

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

-- TEST FUNCTIONS --
SELECT * FROM udf4('M1');
/*
M1 Total Cost: 400000 + ([C1 Grey] is 2 * 142.50) + ([C2 Grey] is 5 * 88.29) = 400726.45
M1 Avg Component Cost: 726.45 / 7 = 103.78
M1 Most Expensive CID: C2 at 441.45
*/

SELECT * FROM udf4('M2');
/*
M2 Total Cost: 12050000 + ([C1 Grey] is 1 * 142.50) + ([C3 Blue] is 7 * 271.33) = 1207041.81
M2 Avg Component Cost: 2041.81 / 8 = 255.23
M2 Most Expensive CID: C3 at 1899.31
*/

SELECT * FROM udf4('M3');
/*
M3 Total Cost: 400000 + ([C1 Black] is 10 * 128) + ([C2 Grey] is 5 * 88.29) + ([C3 Blue] is 1 * 271.33) = 401992.78
M3 Avg Component Cost: 1992.78 / 16 = 124.55
M3 Most Expensive CID: C1 at 1280.00
*/

SELECT * FROM udf4('M4');
/*
M4 Total Cost: 760000 + ([C3 Blue] is 2 * 271.33) = 760542.66
M4 Avg Component Cost: 542.66 / 2 = 271.33
M4 Most Expensive CID: C3 at 542.66
*/

SELECT * FROM udf4('M5');
/*
M5 Total Cost: 1009500 + ([C10 Brown] is 13 * 56) + ([C4 Green] is 3 * 409) = 1011455.00
M5 Avg Component Cost: 1955 / 16 = 122.19
M5 Most Expensive CID: C4 at 1227.00
*/

GO