-- Courses that have both MW and TR sections in the same term/year,
-- then list each MW/TR section with TA and meeting details.
SELECT
    CONCAT(t.TA_FName, ' ', + t.TA_LName) AS TA_Name,
    CONCAT (
        c.Course_Prefix, ' ', 
        c.Course_Number, ' - ', 
        c.Course_Title
    ) AS Class_Name,
    ci.Section_Num,
    CONCAT (
        m.Meeting_Days, ' ',
        FORMAT(CAST(m.Meeting_Start AS datetime2), 'h:mm tt'), ' - ',
        FORMAT(CAST(m.Meeting_END AS datetime2), 'h:mm tt'), ' @ ',
        m.Building, ' ',
        m.Room
    ) AS Meeting_Info,
    ci.Term,
    ci.Year
FROM dbo.Course_Information AS ci
JOIN dbo.Course AS c
    ON c.Course_ID = ci.Course_ID
JOIN dbo.Meeting AS m
    ON m.CRN = ci.CRN AND m.Year = ci.Year AND m.Term = ci.Term
JOIN dbo.Class_TA AS ct
    ON ct.CRN = ci.CRN AND ct.Year = ci.Year AND ct.Term = ci.Term
JOIN dbo.TA AS t
    ON t.TA_ID = ct.TA_ID
WHERE
    EXISTS (
        SELECT 1
        FROM dbo.Course_Information AS ci2
        JOIN dbo.Meeting AS m2
            ON m2.CRN = ci2.CRN AND m2.Year = ci2.Year AND m2.Term = ci2.Term
        WHERE 
            ci2.Course_ID = ci.Course_ID
            AND ci2.Term      = ci.Term
            AND ci2.[Year]    = ci.[Year]
        GROUP BY 
            ci2.Course_ID, 
            ci2.Term, 
            ci2.Year
        HAVING
            SUM(CASE WHEN m2.Meeting_Days LIKE '%MW%' THEN 1 ELSE 0 END) > 0
        AND SUM(CASE WHEN m2.Meeting_Days LIKE '%TR%' THEN 1 ELSE 0 END) > 0
    )
    AND (m.Meeting_Days LIKE '%MW%' OR m.Meeting_Days LIKE '%TR%')
ORDER BY
    c.Course_Prefix,
    c.Course_Number,
    ci.Year, ci.Term,
    ci.Section_Num,
    t.TA_LName, t.TA_FName;