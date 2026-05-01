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