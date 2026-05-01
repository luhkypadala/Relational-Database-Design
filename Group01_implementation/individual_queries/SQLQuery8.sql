SELECT
    TA_Name = CONCAT(t.TA_FName, ' ', t.TA_LName),
    t.Email,
    Course_Name = CONCAT(c.Course_Prefix, ' ', c.Course_Number, ' - ', c.Course_Title)
FROM dbo.Class_TA AS ct
JOIN dbo.TA AS t
    ON t.TA_ID = ct.TA_ID
JOIN dbo.Course_Information AS ci
    ON ci.CRN = ct.CRN AND ci.[Year] = ct.[Year] AND ci.Term = ct.Term
JOIN dbo.Course AS c
    ON c.Course_ID = ci.Course_ID
JOIN dbo.Course_Requirement AS cr
    ON cr.Course_ID = c.Course_ID
JOIN dbo.Degree_Program AS dp
    ON dp.Program_ID = cr.Program_ID
WHERE
    ct.Term = 'Fall' 
    AND ct.Year = 2025 
    AND ct.Work_Hours = 20 
    AND dp.ProgramName = 'Computer Engineering (B.S.C.P.)'
    AND cr.Requirement_Type = 'Core'
GROUP BY
    t.TA_FName, t.TA_LName, t.Email,
    c.Course_Prefix, c.Course_Number, c.Course_Title
ORDER BY
    t.TA_LName, t.TA_FName, c.Course_Number, c.Course_Prefix, c.Course_Title;