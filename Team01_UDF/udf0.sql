/*
Logan Stearns: From the lecture of UDF in Week 8, I learned that it was possible to return a table data type from a 
function instead of only being able to return basic data types like int, varchar, etc. This information 
was very helpful in creating udf2.sql, which required a summary of Engineer weekly incomes. Instead of 
creating a complex array or trying to return multiple decimal values for the incomes, I was able to simply return a 
table with this information. By using a table return value, I could easily show which engineers had which 
weekly incomes without needing to return multiple individual varchar or decimal data types and try to correlate them.
*/

/*
David Robinson
I learned how to declare functions, including how to declare a default value and how to call the function using the default
value. That information was helpful in creating UDF1, as there needed to be a default value in that function. I also learned 
how to create inline TVF's, and how the functions generally operate as a whole. This was useful for UDF3, where I created a
TVF and then inserted data into that table using a select statement, then returning that table. 
*/

/*
Matthew Carosella
The most important thing that I learned through the lecture was creating functions and how they function. This was essential
as the files that I worked on all required it. As a part of this I learned how to return a table in a function, which was needed
for UDF6 and UDF7. This was very useful as it allowed me to return and show data easily without the need of multiple statements.
*/