SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[CompareViewsColumns] (
	 @pFirstViewName VARCHAR(100),
	 @pSecondViewName VARCHAR(100)
)
/*
　　Compare which fields in the two views are missing
	EXEC [test].[CompareViewsColumns] 'testmdRpt.vwAgentBalRollingDay_MD','testvipRpt.vwAgentBalRollingDay_VIP'
	EXEC [test].[CompareViewsColumns] 'testmdRpt.vwAgentBalRollingDay_MDV2','testvipRpt.vwAgentBalRollingDay_VIP'
*/
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE @sRtnLst AS TABLE(
		wViewName VARCHAR(100),
		wMissColumn VARCHAR(100),
		wSystem_type_id INT,
		wUser_type_id INT,
		wMax_length INT
	)
	;WITH cteFirstViewColumns AS (
		SELECT [name],[system_type_id],	[user_type_id],	[max_length] 
		FROM sys.columns 
		WHERE object_id = OBJECT_ID(''+@pFirstViewName+'')
	),
	cteSecondViewColumns AS (
		SELECT [name],[system_type_id],	[user_type_id],	[max_length] 
		FROM sys.columns 
		WHERE object_id = OBJECT_ID(''+@pSecondViewName+'')
	),
   cteColumns AS (
		SELECT * FROM cteFirstViewColumns
		UNION
		SELECT * FROM cteSecondViewColumns
	)
	INSERT INTO @sRtnLst
	   SELECT @pFirstViewName,[name],[system_type_id],[user_type_id],[max_length]　
	   FROM cteColumns 
	   WHERE [name] NOT IN (SELECT [name]　FROM cteFirstViewColumns)
	   UNION ALL
	   SELECT @pSecondViewName,[name],[system_type_id],[user_type_id],[max_length]　
	   FROM cteColumns 
	   WHERE [name] NOT IN (SELECT [name]　FROM cteSecondViewColumns)
    --Get columns datatype name-------------------------------------
	
	SELECT  
		RT.wViewName,
		RT.wMissColumn,
		TY.[name] AS wDataType,
		RT.wMax_length
	FROM  @sRtnLst RT
	INNER JOIN  sys.types TY
	ON
		RT.wSystem_type_id=TY.system_type_id
	AND
		RT.wUser_type_id=TY.user_type_id
END
GO
