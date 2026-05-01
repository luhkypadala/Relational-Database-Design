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
