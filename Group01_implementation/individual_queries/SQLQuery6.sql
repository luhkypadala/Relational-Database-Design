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