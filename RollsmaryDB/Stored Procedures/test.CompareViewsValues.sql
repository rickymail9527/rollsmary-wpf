SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [test].[CompareViewsValues]
(
	@pFirstView NVARCHAR(100)
	,@pSecondView NVARCHAR(100)
	,@pAgentCodeIn XML
	,@pPrimaryKeys NVARCHAR(150)
)
AS

/* 

EXEC [test].[CompareViewsValues] 
'[testmdRpt].[vwAgentLevel_MD]'
,'[testvipRpt].[vwAgentLevel_VIP]'
,'<agentCodeIn>1000010016</agentCodeIn><agentCodeIn>1000010053</agentCodeIn>'
,'WagentCodeIn'

	EXEC [test].[CompareViewsValues] 
	'testmdRpt.vwAgentCreditBal_MD',
	'testvipRpt.vwAgentCreditBal_VIP',
	'<agentCodeIn>1000010180</agentCodeIn><agentCodeIn>1000010181</agentCodeIn>',
	'WagentCodeIn'

　EXEC [test].[CompareViewsValues] 
'testmdRpt.vwAgentBalRollingDay_MDV2'
,'testvipRpt.vwAgentBalRollingDay_VIP'
,'<agentCodeIn>1000028174</agentCodeIn><agentCodeIn>1000010180</agentCodeIn>'
,'wCompNo,WagentCodeIn'

EXEC [test].[CompareViewsValues] 
	'testmdRpt.vwAgentBalRollingDay_MD',
	'testvipRpt.vwAgentBalRollingDay_VIP',
	'<agentCodeIn>1000010180</agentCodeIn><agentCodeIn>1000010181</agentCodeIn>',
	'WagentCodeIn,wCompNo,wCurrCode'
*/
BEGIN
	SET NOCOUNT ON;
	DECLARE @i INT
	    ,@rCount INT
		,@rFCount INT
		,@rSCount INT
		,@currRID INT
		,@colIndex INT
		,@colCount INT
		,@currColName VARCHAR(50)
		,@currFColValue VARCHAR(50)
		,@msgTitle VARCHAR(100)
		,@sqlStr VARCHAR(3000)
		,@sqlCondition NVARCHAR(200)
		,@vColumnsName VARCHAR(2000)
		,@AgentCodeStr VARCHAR(500)
	　　,@SQLString NVARCHAR(500);
	--DECLARE @LocationTVP AS ResultPrintType
	DECLARE @notMatcheID AS TABLE(
	wID INT IDENTITY(1,1),
	wRID INT 
	)
	DECLARE @viewColumns AS TABLE(
	wID INT IDENTITY(1,1),
	wColName VARCHAR(50),
	wMatch int
	)
	DECLARE @fColumnValue AS TABLE(
		wColValue VARCHAR(100)
	)
	DECLARE @sColumnValue AS TABLE(
		wColValue VARCHAR(100)
	)
	CREATE TABLE #tResultsTable (
		wViewName VARCHAR(100)
		,wColumnName VARCHAR(100)
		,wRowNo INT
		,wRemarks　VARCHAR(100)
	)

	DECLARE @tAgentCode AS TABLE(
		agentCode VARCHAR(50)
	)
	DECLARE @tReturnMessage AS TABLE(
		wViewName VARCHAR(200)
		,wRemarks　VARCHAR(300)
	)		
  --  INSERT INTO @viewColumns
		--SELECT [name],0
		--FROM sys.columns 
		--WHERE object_id = OBJECT_ID(''+@pFirstView+'')
　 --------------------------------------------------------------
　　;WITH cteFirstViewColumns AS (
		SELECT [name]
		FROM sys.columns 
		WHERE object_id = OBJECT_ID(''+@pFirstView+'')
	),
	cteSecondViewColumns AS (
		SELECT [name] 
		FROM sys.columns 
		WHERE object_id = OBJECT_ID(''+@pSecondView+'')
	),
   cteColumns AS (
		SELECT cteF.[name],0　AS wMatch FROM cteFirstViewColumns　cteF
		INNER JOIN
		cteSecondViewColumns　cteS
		ON cteF.[name]=cteS.[name]
	)
	INSERT INTO @viewColumns
		SELECT *　FROM cteColumns　--兩個view都有的columns
　　SELECT @vColumnsName = COALESCE(@vColumnsName + ',', '') + wColName FROM @viewColumns 

	INSERT INTO @tAgentCode
		SELECT b.value('(./text())[1]','VARCHAR(50)') AS AgentCodeIn 
		FROM @pAgentCodeIn.nodes('/agentCodeIn') AS a(b)
	SELECT @AgentCodeStr = COALESCE(@AgentCodeStr + ''',''', '') + agentCode FROM @tAgentCode 
	
	SET @sqlCondition=N''
	IF (EXISTS (SELECT  [name] FROM sys.columns WHERE object_id = OBJECT_ID(@pFirstView) AND [name]='wAgentCodeIn')
	    AND (@AgentCodeStr IS NOT NULL))
	BEGIN
		SET @sqlCondition=N' WHERE wAgentCodeIn IN('''+@AgentCodeStr+''')'
    END
   --------------------------------------------------------------
	IF OBJECT_ID(N'tempdb..##tempFirstView') IS NOT NULL
		DROP TABLE ##tempFirstView
	IF OBJECT_ID(N'tempdb..##tempSecondView') IS NOT NULL
		DROP TABLE ##tempSecondView
    SET @sqlStr=N'SELECT IDENTITY(INT,1,1) AS wRowNo,'+@vColumnsName+' INTO ##tempFirstView FROM '+@pFirstView + @sqlCondition +' order by '+@pPrimaryKeys
    EXEC (@sqlStr)
	SET @sqlStr=N'SELECT IDENTITY(INT,1,1) AS wRowNo,'+@vColumnsName+' INTO ##tempSecondView FROM '+@pSecondView + @sqlCondition +' order by '+@pPrimaryKeys
	EXEC (@sqlStr)
	IF((SELECT COUNT(*) FROM ##tempFirstView)=0)
	BEGIN
		INSERT INTO @tReturnMessage VALUES(@pFirstView+' , '+@pSecondView,'No data to match.')
		SELECT *　FROM @tReturnMessage
		RETURN
	END
	
	;WITH cteRecords AS(
		SELECT *  FROM  ##tempFirstView
		EXCEPT
	SELECT *  FROM  ##tempSecondView
	)
	INSERT INTO @notMatcheID
		SELECT wRowNo  FROM  cteRecords
    --------------------------------------------------------
	SET @rFCount=(SELECT COUNT(*) FROM ##tempFirstView)
	SET @rSCount=(SELECT COUNT(*) FROM ##tempSecondView)
	IF(@rFCount !=@rSCount)
	BEGIN
		INSERT INTO @tReturnMessage 
		VALUES(@pFirstView+':'+CONVERT(varchar(10),@rFCount)+' , '+@pSecondView+':'+CONVERT(varchar(10),@rSCount),
			'The number of records in the two views is different.');
	END
	ELSE
	BEGIN
		INSERT INTO @tReturnMessage 
		VALUES(@pFirstView+':'+CONVERT(varchar(10),@rFCount)+' , '+@pSecondView+':'+CONVERT(varchar(10),@rSCount),
			'The number of records in the two views is the same.');
	END
	---------------------------------------------------------
	SET @i=1
	SET @rCount=(SELECT COUNT(*) FROM @notMatcheID)
	WHILE @i<=@rCount
	BEGIN
		SET @currRID=(SELECT wRID  FROM  @notMatcheID WHERE wID=@i)
		 ----------------------------------------------------------------
		SET @colCount=(SELECT COUNT(*) FROM @viewColumns)
		SET @colIndex=1
		WHILE @colIndex<=@colCount
		BEGIN
			SET @currColName=(SELECT wColName  FROM  @viewColumns WHERE wID=@colIndex)
			INSERT INTO @fColumnValue
				EXEC('SELECT '+@currColName+' FROM  ##tempFirstView WHERE wRowNo='+@currRID)
            INSERT INTO @sColumnValue
				EXEC('SELECT '+@currColName+' FROM  ##tempSecondView WHERE wRowNo='+@currRID)
			IF ((SELECT *  FROM @fColumnValue)!=(SELECT *  FROM @sColumnValue))
				INSERT INTO #tResultsTable VALUES(@pSecondView,@currColName,@currRID,'This value does not match')
			DELETE @fColumnValue
			DELETE @sColumnValue
			SET @colIndex=@colIndex+1
		END
            
	  ----------------------------------------------------------------
	   SET @i=@i+1
	END
	----------------------------------------------------------------
	
	IF((SELECT COUNT(*) FROM #tResultsTable)=0)
	BEGIN
			INSERT INTO @tReturnMessage 
			VALUES(@pFirstView+' , '+@pSecondView,'The data in these two views is the same.')
	END
	ELSE	
	BEGIN
		SELECT * FROM #tResultsTable
		;WITH cteCompare AS(
		SELECT *,@pFirstView AS ViewName FROM ##tempFirstView WHERE wRowNo IN(SELECT wRowNo FROM #tResultsTable)
		UNION ALL
		SELECT *,@pSecondView AS ViewName FROM ##tempSecondView WHERE wRowNo IN(SELECT wRowNo FROM #tResultsTable)
		) SELECT * FROM cteCompare ORDER BY wRowNo,ViewName ASC 
		
    END 
		
　　SELECT * FROM @tReturnMessage
	
	IF OBJECT_ID(N'tempdb..##tempFirstView') IS NOT NULL
    DROP TABLE ##tempFirstView
	IF OBJECT_ID(N'tempdb..##tempSecondView') IS NOT NULL
    DROP TABLE ##tempSecondView
END
GO
