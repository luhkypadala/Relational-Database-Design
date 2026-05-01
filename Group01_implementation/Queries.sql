-- 1
SELECT ci.Instructor_ID, i.Instructor_LName, 
ci.Year, ci.Term,
COUNT(DISTINCT cta.TA_ID) as total_ta,
COUNT(DISTINCT ci.Course_ID) as total_courses,
SUM(cta.Work_Hours) as total_TA_hours
FROM Course_Information ci
JOIN Instructors i
	ON ci.Instructor_ID = i.Instructor_ID
LEFT JOIN Class_TA cta
	ON cta.CRN = ci.CRN
GROUP BY ci.Instructor_ID, 
i.Instructor_LName, ci.Year, ci.Term, cta.TA_ID
ORDER BY ci.Year, ci.Term


--2 
USE [BelliniClasses-01]

SELECT m.Building, m.Room, m.Meeting_Days, m.Meeting_Start, 
i.Instructor_FName + ' ' + i.Instructor_MName + ' ' + i.Instructor_LName 'Instructor Name',
c.Course_title
FROM meeting m
JOIN course_information ci 
ON m.Meeting_ID = ci.Meeting_ID
JOIN course c 
ON ci.Course_ID = c.Course_ID
JOIN instructors i 
ON ci.instructor_id = i.instructor_id
WHERE ci.term = 'Spring'
AND ci.year = 2026
ORDER BY m.Building, 
m.Room,  
CASE 
WHEN m.Meeting_Days LIKE '%M%' THEN 1
WHEN m.Meeting_Days LIKE '%T%' THEN 2
WHEN m.Meeting_Days LIKE '%W%' THEN 3
WHEN m.Meeting_Days LIKE '%R%' THEN 4
WHEN m.Meeting_Days LIKE '%F%' THEN 5
END,
m.Meeting_Start




-- 3

USE [BelliniClasses-01]

SELECT 
t.TA_FName,
t.TA_LName,
t.Email,
ct.Year,
ct.Term,
SUM(ct.Work_Hours) AS Hours_Per_Semester,

(SELECT SUM(ct2.Work_Hours)
FROM class_ta ct2
WHERE ct2.TA_ID = t.TA_ID) AS Total_Hours
FROM ta t
JOIN class_ta ct
ON t.TA_ID = ct.TA_ID
WHERE t.TA_ID IN (
SELECT TA_ID
FROM (
SELECT DISTINCT TA_ID, Year, Term FROM class_ta) AS semesters
GROUP BY TA_ID
HAVING COUNT(*) >= 2 )
GROUP BY 
t.TA_ID,
t.TA_FName,
t.TA_LName,
t.Email,
ct.Year,
ct.Term

ORDER BY 
t.TA_LName,
t.TA_FName,
ct.Year,
ct.Term


-- 4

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

-- 5

SELECT
    CONCAT(
        i.Instructor_FName, ' ',
        i.Instructor_MName, ' ',
        i.Instructor_LName) AS Instructor_Name,
    i.Instructor_Email,
    i.Office_Hours,
    CONCAT(
        c.Course_Prefix, ' ', 
        c.Course_Number, ' - ',
        c.Course_Title) AS Course_Name,
    ci.Term,
    ci.Year
FROM (
    SELECT
        ci.Instructor_ID,
        ci.Term,
        ci.Year
    FROM Course_Information AS ci
    JOIN Course AS c
        ON c.Course_ID = ci.Course_ID
    JOIN Meeting AS m
        ON m.CRN  = ci.CRN AND m.Year = ci.Year AND m.Term = ci.Term
    GROUP BY
        ci.Instructor_ID, ci.Term, ci.Year
    HAVING
        COUNT(*) = SUM(
            CASE
                WHEN m.Instructional_Method = 'OFF'
                 AND (
                      c.Course_Level = 'G'
                      OR c.Course_Number LIKE '5%'
                      OR c.Course_Number LIKE '6%'
                 )
                THEN 1 ELSE 0
            END
        )
) AS elig
JOIN Course_Information AS ci
    ON ci.Instructor_ID = elig.Instructor_ID AND ci.Term = elig.Term AND ci.Year = elig.Year
JOIN Course AS c
    ON c.Course_ID = ci.Course_ID
JOIN Meeting AS m
    ON m.CRN  = ci.CRN AND m.Year = ci.Year And m.Term = ci.Term
JOIN Instructors AS i
    ON i.Instructor_ID = ci.Instructor_ID
WHERE
    m.Instructional_Method = 'OFF'
    AND (
        c.Course_Level = 'G'
        OR c.Course_Number LIKE '5%'
        OR c.Course_Number LIKE '6%'
    )
ORDER BY
    i.Instructor_LName, 
    i.Instructor_FName, 
    ci.Year, 
    ci.Term, 
    c.Course_Prefix, 
    c.Course_Number;

-- 6
SELECT 
p.Course_Prefix AS Pre_Subject,
p.Course_Number AS Pre_Number,
p.Course_Title  AS Pre_Title,
c.Course_Prefix AS Course_Subject,
c.Course_Number AS Course_Number,
c.Course_Title  AS Course_Title
FROM course p
JOIN course c 
ON c.Prerequisites LIKE '%' + p.Course_Prefix + ' ' + p.Course_Number + '%'
WHERE p.Course_ID IN (
SELECT p2.Course_ID
FROM course p2
JOIN course c2 
ON c2.Prerequisites LIKE '%' + p2.Course_Prefix + ' ' + p2.Course_Number + '%'
GROUP BY p2.Course_ID
HAVING COUNT(*) >= 2
)
ORDER BY 
p.Course_Prefix,
p.Course_Number,
c.Course_Prefix,
c.Course_Number;



-- 7 
SELECT DISTINCT
ci.CRN,
c.Course_Prefix + ' ' + c.Course_Number + ' ' + c.Course_Title AS Course_Name,
m.Meeting_Days,
m.Meeting_Start,
m.Meeting_End,
m.Building + ' ' + m.Room AS Room,
i.Instructor_FName + ' ' + i.Instructor_LName AS Instructor_Name
FROM course_information ci
JOIN course c ON ci.Course_ID = c.Course_ID
JOIN meeting m ON ci.Meeting_ID = m.Meeting_ID
JOIN instructors i ON ci.Instructor_ID = i.Instructor_ID
JOIN course_requirement cr ON c.Course_ID = cr.Course_ID
JOIN degree_program dp ON cr.Program_ID = dp.Program_ID
WHERE ci.Year = 2026
AND ci.Term = 'Spring'
AND (dp.ProgramName like '%B.S.I.T.%' OR dp.ProgramName like '%B.S.C.Y.S.%')
AND cr.Requirement_Type = 'Core'
ORDER BY Course_Name;



-- 8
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



-- 9
SELECT
  i.Instructor_FName,
   i.Instructor_LName,
  SUM(CASE WHEN ta.[Level] = 'UG' THEN cta.Work_Hours ELSE 0 END) AS UG_Hours,
  SUM(CASE WHEN ta.[Level] = 'G'  THEN cta.Work_Hours ELSE 0 END) AS G_Hours
FROM Course_Information ci
JOIN Instructors i ON ci.Instructor_ID = i.Instructor_ID
JOIN Class_TA cta  ON cta.CRN = ci.CRN AND cta.Year = ci.Year AND cta.Term = ci.Term
JOIN TA ta         ON ta.TA_ID = cta.TA_ID
GROUP BY 
    i.Instructor_LName,
    i.Instructor_FName,
    i.Instructor_MName
HAVING SUM(CASE WHEN ta.[Level] = 'UG' THEN cta.Work_Hours ELSE 0 END)
     > SUM(CASE WHEN ta.[Level] = 'G'  THEN cta.Work_Hours ELSE 0 END);

-- 10 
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
