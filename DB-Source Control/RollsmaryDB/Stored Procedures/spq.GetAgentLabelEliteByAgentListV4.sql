SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentLabelEliteByAgentListV4] (
/*
OP#32175, OP#34846  取得AgentLabelElite

exec [spq].[GetAgentLabelEliteByAgentListV4] '2100043860'
exec [spq].[GetAgentLabelEliteByAgentListV4] N'[{"wAgentCodeIn":"2100043860"},{"wAgentCodeIn":"1000011654"}]'
*/
	@pAgentCodeInList VARCHAR(MAX)   --單個Agent 或者 多個Agent Json
)
AS
BEGIN

	DECLARE @sResultJson NVARCHAR(max) = '';
   CREATE TABLE #sAgentLabel_GetAgentLabelEliteByAgentListV4(
		[wAgentCodeIn] varchar(14), 
		[wLabelCode] varchar(30), 
		[wSeqNo] int, 
		[wLabelTitle] nvarchar(100)
	);

  CREATE TABLE #sAgentList_GetAgentLabelEliteByAgentListV4
	(		
		wAgentCodeIn VARCHAR(14)
	)

  IF LEFT(LTRIM(@pAgentCodeInList),1) = '{' OR LEFT(LTRIM(@pAgentCodeInList),1) =  '[' BEGIN
	    INSERT #sAgentList_GetAgentLabelEliteByAgentListV4(wAgentCodeIn)
		SELECT wAgentCodeIn
		FROM OPENJSON(@pAgentCodeInList)
		WITH(wAgentCodeIn varchar(14));
	END 
	ELSE BEGIN
	     INSERT #sAgentList_GetAgentLabelEliteByAgentListV4(wAgentCodeIn)
		 SELECT @pAgentCodeInList
	END
	
	
	EXEC Rollsmary.[spq].[GetAgentTypeLabelElite] @pAgentCodeInList,'N', @sResultJson OUTPUT;

	INSERT INTO #sAgentLabel_GetAgentLabelEliteByAgentListV4(wAgentCodeIn, wLabelCode, wSeqNo, wLabelTitle)	
	SELECT wAgentCodeIn, wLabelCode, wSeqNo, wLabelTitle
		FROM OPENJSON(@sResultJson)
		WITH([wAgentCodeIn] varchar(14), 
		[wLabelCode] varchar(30), 
		[wSeqNo] int, 
		[wLabelTitle] nvarchar(100));



	;WITH cteResult AS (SELECT lbl.wAgentCodeIn, wAgentLabelElite = STRING_AGG(CONVERT(VARCHAR(2), wSeqNo) + '.' + wLabelTitle , ' ' ) WITHIN GROUP(ORDER BY lbl.wSeqNo ) 
		FROM #sAgentLabel_GetAgentLabelEliteByAgentListV4 lbl 
		  GROUP BY lbl.wAgentCodeIn
	)
	SELECT agl.wAgentCodeIn, wAgentLabelElite = ISNULL(r.wAgentLabelElite,'')
		FROM #sAgentList_GetAgentLabelEliteByAgentListV4 agl
		LEFT JOIN cteResult r ON r.wAgentCodeIn = agl.wAgentCodeIn
	

	IF OBJECT_ID('tempdb..#sAgentLabel_GetAgentLabelEliteByAgentListV4') IS NOT NULL
		DROP TABLE #sAgentLabel_GetAgentLabelEliteByAgentListV4;
	IF OBJECT_ID('tempdb..#sAgentList_GetAgentLabelEliteByAgentListV4') IS NOT NULL
		DROP TABLE #sAgentList_GetAgentLabelEliteByAgentListV4;

END
GO
