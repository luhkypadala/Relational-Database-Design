SELECT
    TA_Name = CONCAT(t.TA_FName, ' ', t.TA_LName),
    t.Email,
    t.Level,
    c.Course_Prefix  AS Subject,
    c.Course_Number,
    Times_TA_for_Course = COUNT(*)
FROM dbo.Class_TA AS ct
JOIN dbo.TA AS t
    ON t.TA_ID = ct.TA_ID
JOIN dbo.Course_Information AS ci
    ON ci.CRN = ct.CRN AND ci.Year = ct.Year AND ci.Term = ct.Term
JOIN dbo.Course AS c
    ON c.Course_ID = ci.Course_ID
GROUP BY
    t.TA_FName, t.TA_LName, t.Email, t.Level,
    c.Course_Prefix, c.Course_Number, ci.Course_ID
HAVING COUNT(*) > 1
ORDER BY
    t.TA_LName, t.TA_FName;