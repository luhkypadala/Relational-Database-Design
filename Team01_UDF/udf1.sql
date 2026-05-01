-- Author: David Robinson

CREATE OR ALTER FUNCTION udf1(@machine VARCHAR(10) = 'm1', @engineer VARCHAR(10) = 'e01')
RETURNS VARCHAR(3) 
AS

BEGIN

DECLARE @Result VARCHAR(3)
		
		IF EXISTS(
		SELECT 1
		FROM OperatingSchedules
		WHERE EID = @engineer
		AND MID = @machine
		AND Day in ('S', 'M', 'T')
		)
		SET @Result = 'NO'
	ELSE
		SET @Result = 'YES'

	RETURN @Result
END
GO	


SELECT dbo.udf1('m1', 'e01');  
SELECT dbo.udf1('m4', 'e02');  
SELECT dbo.udf1(default, default);    
SELECT dbo.udf1('m2', default);