SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetAssistantMonitorSummaryV3]
/*
	Description:
	************
	直接去 RollsMary.dbo.eAssistantMonitorSummary 拎data

	Remarks: 
	********
	wFunction types:
	'COMPLAINT', 'ADVICE', 'REQUEST', 'ROOM', 'APPROVAL'

	想做FILTER 的 wFunction 由FigureXML 轉用GROUPED string  e.g.: 'COMPLAINT,ADVICE,REQUEST'
	
	Example Execution:
	******************
	exec SUNERP.[apiGet].[SUNMD_GetAssistantMonitorSummaryV3] 'carey.chan','COMPLAINT,ADVICE,REQUEST'
	*/
    @pADAccount VARCHAR(40),
    @pFigureStr VARCHAR(200) 
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
        wFunction   NVARCHAR(100), 
        wCount      INT
	)

	SELECT * from @sResult RETURN;
	*/


	DECLARE 
	@sADAccount VARCHAR(40) = @pADAccount,
	@sFigureStr VARCHAR(200) = @pFigureStr;


	CREATE TABLE  #sFunctions (
		wFunction NVARCHAR(100)
	)

	SET @sADAccount = NULLIF(@pADAccount, '');
	
	INSERT INTO #sFunctions
	(
	    wFunction
	)
	SELECT DISTINCT
	value AS wFunction
	FROM STRING_SPLIT(@sFigureStr,',')
	

	SELECT
    eams.wFunction,
    eams.wCount
	FROM RollsMary.dbo.eAssistantMonitorSummary AS eams
	INNER JOIN #sFunctions sf 
		ON sf.wFunction = eams.wFunction
	WHERE 
	eams.wADAccount = @sADAccount

	
	
	
	IF OBJECT_ID('tempdb..#sFunctions') IS NOT NULL
		DROP TABLE #sFunctions
		

END
GO
