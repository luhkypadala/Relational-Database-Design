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