SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetAgentLevelLst_ByAgentCodeIn]
(
	/*
	版面:	營運管理Dtl
	Remark: 營運Send SMS時找到AgentLevel的信息, @SetTransferSMS_Operate function
	
	EXEC [apiGet].[OP_GetAgentLevelLst_ByAgentCodeIn] '1000010080'
	*/

	@pAgentCodeIn  AS varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	
    ----------------------------------------------------------------------------
	--SELECT 
	--	mal.wLvlAgentCodeIn, 
	--	mal.wIsShareGrp, 
	--	mal.wType, 
	--	mal.wAgentLevel, 
	--	ma.wWrittenLang, 
	--	ma.wAgentCode, 
	--	ma.wGroupNo, 
	--	ma.wAgentNo, 
	--	ma.wCName AS wAgentCName,
	--	ma.wEName as wAgentEName
	--FROM dbo.mAgentLevel mal
	--INNER JOIN dbo.mAgent ma ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
	--WHERE mal.wAgentCodeIn = @pAgentCodeIn
	--AND mal.wType = 'AGENT' And mal.wExpireYearMth = ''
	--ORDER BY mal.wAgentLevel DESC

	

	CREATE TABLE #tmpAgentLst(
		wLvlAgentCodeIn varchar(14),
		wIsShareGrp char(1),
		wType varchar(10),
		wAgentLevel int,
		wWrittenLang varchar(50),
		wAgentCode nvarchar(20),
		wGroupNo nvarchar(15),
		wAgentNo nvarchar(20),
		wAgentCName nvarchar(30),
		wAgentEName nvarchar(40)
	)

	INSERT INTO #tmpAgentLst
	(
	    wLvlAgentCodeIn,
	    wIsShareGrp,
	    wType,
	    wAgentLevel,
	    wWrittenLang,
	    wAgentCode,
	    wGroupNo,
	    wAgentNo,
	    wAgentCName,
	    wAgentEName
	)
	SELECT ma.wAgentCodeIn,ma.wIsShareGrp,ma.wType,ma.wAgentLevel,wWrittenLang,wAgentCode,wGroupNo,wAgentNo,ma.wCName,ma.wEName 
	FROM dbo.mAgent ma 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	INSERT INTO #tmpAgentLst
	SELECT 
		mal.wLvlAgentCodeIn, 
		mal.wIsShareGrp, 
		mal.wType, 
		mal.wAgentLevel, 
		ma.wWrittenLang, 
		ma.wAgentCode, 
		ma.wGroupNo, 
		ma.wAgentNo, 
		ma.wCName AS wAgentCName,
		ma.wEName as wAgentEName
	FROM dbo.mAgentLevel mal
	INNER JOIN dbo.mAgent ma ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
	WHERE mal.wAgentCodeIn = @pAgentCodeIn
	AND mal.wType = 'AGENT' And mal.wExpireYearMth = ''
	AND mal.wLvlAgentCodeIn <> @pAgentCodeIn
	ORDER BY mal.wAgentLevel DESC

	SELECT wLvlAgentCodeIn,
	    wIsShareGrp,
	    wType,
	    wAgentLevel,
	    wWrittenLang,
	    wAgentCode,
	    wGroupNo,
	    wAgentNo,
	    wAgentCName,
	    wAgentEName FROM #tmpAgentLst tal
		ORDER BY wAgentLevel DESC
END


GO
