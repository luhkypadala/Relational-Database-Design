-- Author: David Robinson

USE Factory;
GO

CREATE OR ALTER PROCEDURE sp4
AS
BEGIN
    -- Create CONSTRAINTS in Engineers Table --
    BEGIN TRY
        ALTER TABLE Engineers
        ADD 
            CONSTRAINT CHK_MentorID CHECK (MentorID IS NULL OR MentorID <> EID),
            CONSTRAINT CHK_MentorEndDate
                CHECK (
                    MentorEndDate IS NULL 
                    OR MentorEndDate = 'current' 
                    OR TRY_CAST(MentorEndDate AS DATE) >= DATEADD(DAY, 60, MentorStartDate)
                );

        PRINT 'ALTER TABLE Engineers successful.';
    END TRY

    BEGIN CATCH
        PRINT 'ALTER TABLE Engineers failed.';
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
        PRINT 'Error Message: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Execute sp4 --
-- FIRST RUN: Should see 'ALTER TABLE Engineers Successful.' --
-- SECOND RUN: Should see 'ALTER TABLE Engineers failed.' With Two More Error Lines --
EXEC sp4;
GO

-- [FAIL] CHECK Constraint CHK_MentorID --
UPDATE Engineers
SET MentorID = 'e01' WHERE EID = 'e01'

-- [PASS] CHECK Constraint CHK_MentorID --
INSERT INTO Engineers
VALUES ('e10', 'AB', '2021-01-02', 'e04', '2026-01-10', '2026-03-15');

-- [FAIL] CHECK Constraint CHK_MentorEndDate --
-- MentorStartDate is 2021-04-01 --
UPDATE Engineers
SET MentorEndDate = '2021-04-05' WHERE EID = 'e01';

-- [PASS] CHECK Constraint CHK_MentorEndDate --
INSERT INTO Engineers
VALUES ('e20', 'CD', '2026-01-03', 'e03', '2024-06-15', '2025-07-10')