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