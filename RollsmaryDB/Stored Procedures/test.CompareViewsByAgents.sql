SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE  [test].[CompareViewsByAgents] (
	@pFirstView varchar(100)
	,@pSecondView varchar(100)
	,@pAgentCodeIn XML
	,@pPrimaryKeys varchar(100)
)
/*
	1.Compare which fields in the two views are missing　
	2.Compare the data of the two views with the same column

	　EXEC [test].[CompareViewsByAgents] 
	'[testvipRpt].[vwAgentCreditBal_VIP]'
	,'[testmdRpt].[vwAgentCreditBal_MD]'
	,'<agentCodeIn>1000010016</agentCodeIn><agentCodeIn>1000010053</agentCodeIn>'
	,'WagentCodeIn'

	　EXEC [test].[CompareViewsByAgents] 
	'[testvipRpt].[vwAgentLevel_VIP]'
	,'[testmdRpt].[vwAgentLevel_MD]'
	,'<agentCodeIn>1000010016</agentCodeIn><agentCodeIn>1000010053</agentCodeIn>'
	,'WagentCodeIn'

	EXEC [test].[CompareViewsByAgents] 
	'mdRpt.vwAgentBalRollingDay_MD',
	'testmdRpt.vwAgentBalRollingDay_MD',
	'<agentCodeIn>1000010180</agentCodeIn>',
	'WagentCodeIn'

	EXEC [test].[CompareViewsByAgents] 
	'testmdRpt.vwAgentBalRollingDay_MD',
	'testvipRpt.vwAgentBalRollingDay_VIP',
	'<agentCodeIn>1000010180</agentCodeIn>',
	'WagentCodeIn,wCompNo,wDate'
*/
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @existsView INT
			,@isColsSame INT
		　　, @vsql nvarchar(1000)
	DECLARE @tNotExistViews AS TABLE(
		wName VARCHAR(100)
		,wRemarks　VARCHAR(150)
	)
	DECLARE @tViewMissColumns AS TABLE(
		[wViewName] varchar(100), 
		[wMissColumn] varchar(100), 
		[wDataType] nvarchar(128), 
		[wMax_length] int 
	)
	DECLARE @tReturnMessage AS TABLE(
		wViewName VARCHAR(100)
		,wRemarks　VARCHAR(150)
	)		
	CREATE　TABLE #tCompareViewsData(
		wViewName VARCHAR(100)
		,wColumnName VARCHAR(100)
		,wRowNo INT
		,wRemarks　VARCHAR(150)
	)
	
	--check if views exists------------------------------------------------------------------------------------
	SET @existsView=1;
	IF NOT EXISTS (SELECT * FROM sys.views WHERE object_id = OBJECT_ID(@pFirstView))
	BEGIN
		INSERT INTO @tNotExistViews VALUES(@pFirstView,'This view dose not exists');
		SET @existsView=0;
	END
	IF NOT EXISTS (SELECT * FROM sys.views WHERE object_id = OBJECT_ID(@pSecondView))
	BEGIN
		INSERT INTO @tNotExistViews VALUES(@pSecondView,'This view dose not exists');
		SET @existsView=0;
	END
	IF @existsView=0 
	BEGIN
		SELECT * FROM @tNotExistViews
		RETURN;
	END
	--Compare two views columns　to　match---------------------------------------------------------------------
	INSERT INTO @tViewMissColumns　
		EXEC [test].[CompareViewsColumns] @pFirstView,@pSecondView
    IF NOT EXISTS (SELECT TOP 1 wViewName FROM @tViewMissColumns)
	BEGIN
		INSERT INTO @tReturnMessage VALUES(@pSecondView+','+ @pSecondView,'These views columns are same.');
	END
	ELSE
	BEGIN
		SELECT * FROM @tViewMissColumns
		INSERT INTO @tReturnMessage VALUES(@pSecondView+','+ @pSecondView,'These columns in the views does not match');
	END
	SELECT * FROM @tReturnMessage
    --Check if the data of views are the same----------------------------------------------------------------
	--INSERT INTO #tCompareViewsData　
	EXEC [test].[CompareViewsValues] @pFirstView,@pSecondView,@pAgentCodeIn,@pPrimaryKeys
	
	--SELECT * FROM #tCompareViewsData
END
GO
