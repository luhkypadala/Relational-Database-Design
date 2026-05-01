-- Author: Logan Stearns

USE Factory;
GO

-- Disable All Other Triggers in DB --
DISABLE TRIGGER ALL ON DATABASE;
GO

--###############################--
--          Create trg6          --
--###############################--
CREATE OR ALTER TRIGGER trg6
ON dbo.Engineers
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    -- Check #1: See if Mentor is New/Has Mentored Before --
    IF EXISTS (
        SELECT 1
        FROM inserted i
        WHERE EXISTS (
            SELECT 1
            FROM dbo.Engineers e
            WHERE e.MentorID = i.MentorID
              AND e.EID <> i.EID
        )
    )
    BEGIN
        RAISERROR(
            'Operation Aborted: Mentor must be new and cannot have mentored other engineers before',
            16,1
        );
        ROLLBACK TRANSACTION;
        RETURN;
    END
    -- Check #2: See if Mentor is Currently Being Mentored --
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.Engineers e
            ON i.MentorID = e.EID
        WHERE e.MentorEndDate = 'current'
    )
    BEGIN
        RAISERROR(
            'Operation Aborted: Mentor is currently being mentored and cannot mentor others',
            16,1
        );
        ROLLBACK TRANSACTION;
        RETURN;
    END
    -- Check #3: See if Mentorship is Longer Than 56 Days --
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE 
            MentorEndDate <> 'current' -- Ignore ongoing mentorships
            AND DATEDIFF(DAY, MentorStartDate, MentorEndDate) > 56
    )
    BEGIN
        RAISERROR(
            'Operation Aborted: Mentorship duration cannot exceed 56 days (8 weeks)',
            16,1
        );
        ROLLBACK TRANSACTION;
        RETURN;
    END

END;
GO
--###############################--
--           END trg6            --
--###############################--

--###############################--
--          TEST trg6            --
--###############################--
-- [PASS] Engineer e06 Has Never Mentored, Not Currently Being Mentored, and the Mentorship is 30 Days --
INSERT INTO Engineers
VALUES ('e10', 'AA', '2022-01-01', 'e06', '2026-01-01', '2026-01-30');
GO

-- [FAIL] Engineer e01 Has Already Mentored Engineers e03 and e06 --
INSERT INTO Engineers
VALUES ('e11', 'BB', '2022-02-02', 'e01', '2026-02-01', '2026-03-01');
GO

-- [FAIL] Engineer e03 is Currently Being Mentored --
INSERT INTO Engineers
VALUES ('e12', 'CC', '2022-03-03', 'e03', '2026-01-01', '2026-02-01');
GO

DELETE FROM Engineers WHERE EID = 'e10'; -- Clear record to test Final FAIL Case

-- [FAIL] Engineer e06 is a Valid Mentor, But the Mentorship is Longer than 56 Days --
INSERT INTO Engineers
VALUES ('e13', 'DD', '2022-04-04', 'e06', '2026-01-01', '2026-04-15');
GO