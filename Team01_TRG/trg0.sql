/*
Logan Stearns: From the lecture about Triggers in Weeks 11 and 12, I learned the difference between an AFTER Trigger
and an INSTEAD OF Trigger. The AFTER Trigger executes upon successful completion of the INSERT/UPDATE Statement and the
INSTEAD OF Trigger executes in place of the INSERT/UPDATE statement. For simplicity in my Trigger Scripts, I decided to
use the AFTER Trigger exclusively, combined with a ROLLBACK TRANSACTION to undo any cases where the Trigger executed. This
allowed me to ensure all of the test INSERT/UPDATE statements executed, keeping those that passed the Trigger case and
rolling back those that failed the Trigger case.
*/

/*
David Robinson: I learned that the INSERT function creates its own table called inserted. I used this fact to create a join 
for trg4 that would pair the inserted data with the already existing data. Then, it would count the rows to
ensure that there would not be more than 3 rows.
*/

/*
Matthew Carosella: In weeks 11 and 12 lecture and personal review, I learned about three different types of triggers: AFTER, BEFORE, 
and INSTEAD OF. BEFORE runs prior to the action of the trigger. AFTER runs after the action is completed. 
INSTEAD OF runs in place of the action.
*/

/*
Luhky Padala
I learned about different types triggers from the website sql.org and that it Creates a trigger associated with a table and automatically responds to an event that occurs in the table.