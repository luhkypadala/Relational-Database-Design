-- Author: Logan Stearns

CREATE OR ALTER FUNCTION dbo.udf5()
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
    )
    
    SELECT 
        M.MID,
        -- Total Cost
        M.Cost + ISNULL(SUM(CC.TotalComponentCost), 0) AS TotalCost,
        -- Avg Component Cost
        CASE 
            WHEN SUM(CC.Quantity) = 0 THEN 0
            ELSE CAST(
                ROUND(SUM(CC.TotalComponentCost) * 1.0 / SUM(CC.Quantity), 2)
                AS DECIMAL(10, 2)
            )
        END AS AvgComponentCost,
        -- Most Expensive CID
        (
            SELECT TOP 1 CC2.CID
            FROM ComponentCosts CC2
            WHERE CC2.MID = M.MID
            ORDER BY CC2.TotalComponentCost DESC
        ) AS MostExpensiveCID
        
    FROM Machines M
    LEFT JOIN ComponentCosts CC
        ON M.MID = CC.MID
    GROUP BY M.MID, M.Cost
);
GO

-- TEST FUNCTION --
SELECT * FROM udf5();
GO