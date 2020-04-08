SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [test].[pResultsPrint]
(
	@pTitle varchar(100),
	@pResultTable  ResultPrintType READONLY
)
AS
BEGIN
	DECLARE @rIndex INT,
			@rCount INT,
			@colValue VARCHAR(100)
  
	DECLARE @resultTalbe AS TABLE(
		wID INT IDENTITY(1,1),
		wName VARCHAR(100)
	)
	INSERT INTO @resultTalbe
	SELECT * FROM @pResultTable
	PRINT '--------------------------------------------------------------------------------------------'
	PRINT @pTitle
    	SET @rCount=(SELECT COUNT(*) FROM @resultTalbe)
		SET @rIndex=1
		WHILE @rIndex<=@rCount
		BEGIN
		  SET @colValue=(SELECT wName  FROM  @resultTalbe WHERE wID=@rIndex)
		  PRINT @colValue
		  SET @rIndex=@rIndex+1
		END
   PRINT '--------------------------------------------------------------------------------------------'
END
GO
