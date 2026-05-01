/*
Logan Stearns: From the Lecture in Week 9 about Stored Procedures, I learned how to use transactions to either rollback
or commit changes. This was very helpful when creating sp6, which required the use of a rollback transaction to
create a more efficient testing script. I learned that you need to first initialize the transaction block using BEGIN 
TRANSACTION, with the block ending by using either a ROLLBACK TRANSACTION or COMMIT TRANSACTION, depending if the changes
should persist or not.
*/

/*
David Robinson:
I learned about triggers, which execute a script given a conditon. They are used to enforce rules, log changes, and roll back transactions.  
Whenever an UPDATE, INSERT, or DELETE query happens, the trigger compares the new data to the old data using temporary tables. This approach
is unique because parameters are not used. 
*/

/*
Matthew Carosella:
Something that I learned about from the previous lecture was procedures. I had never heard of these when learning SQL in the past, but 
they were very important for this week. They were a little tricky to figure out, but I was able to do them completely for sp1 and sp2. 
*/