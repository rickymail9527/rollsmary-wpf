SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentIOUSummary]	
	
	@pAgentCodeIn VARCHAR(14),
	@pIsOverdue VARCHAR(1) = '',
	@pToCurrCode VARCHAR(3),
	@pErrCode INT OUTPUT

	/*
		EXEC [apiGet].[RS_APP_GetAgentIOUSummary] N'55000000010066', N'Y', 'PHP', 0 --已過期 
		EXEC [apiGet].[RS_APP_GetAgentIOUSummary] N'33000000010575', N'N', 'PHP', 0 --未過期
		EXEC [apiGet].[RS_APP_GetAgentIOUSummary] N'55000000010066', N'Y', '', 0 --全部
		EXEC [apiGet].[RS_APP_GetAgentIOUSummary] N'33000000010575', N'', '', 0
	*/
AS
BEGIN
	DECLARE 
		
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
		@sIsOverdue VARCHAR(1) = @pIsOverdue,
		@sToCurr VARCHAR(3) = @pToCurrCode,
		@sYearMth VARCHAR(6) = CONVERT(VARCHAR(6), GETDATE(), 112) --現在時間
		
	SET NOCOUNT ON;
	----------------------------------------------------------------------------------------------------
	/*取所有下線*/
	SELECT al.wAgentCodeIn
	INTO #tmpAgentlst
	FROM RollsMary.dbo.fnGetLevelListWithFilter
		(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al

	/*取出目前匯率*/
	SELECT wCurr,wFxRate,wToCurr
	INTO #tmpCurrList
	FROM RollsMary.dbo.fnGetCurrList(N'', @sToCurr, '', '','')

	/*判斷有無匯率*/
	IF NOT EXISTS(SELECT 1 FROM #tmpCurrList)
		BEGIN
			SET @pErrCode = 1018 -- ERR_CURRCODE_NOT_EXISTS			
			SELECT @pErrCode AS ErrCode
			RETURN;
		END

	--------------------------------------------------------------------------------------------
	;WITH ctefilterIOU AS (
		/*
			取出IOU Overdue = Y 已過期  Overdue = N未過期 Overdue = ''全要
		*/
		SELECT mai.wAgentCodeIn, mai.wCurrCode,mai.wOutstanding
		FROM RollsMary.dbo.mAgentIOU mai
		INNER JOIN #tmpAgentlst tmpal ON tmpal.wAgentCodeIn = mai.wAgentCodeIn
		WHERE (@sIsOverdue ='' OR mai.wOverdue=@sIsOverdue)		
	)	
	
	------------------------------------------------------------------------------------------------------------
	/*Return Data*/

	SELECT
			'ALL' AS CurrCode,
			CAST(ISNULL(SUM(cteiou.wOutstanding * tmpClist.wFxRate),0) AS NUMERIC(22, 0)) AS Amount,
			CAST(0 AS NUMERIC(22,0)) AS PersonAmount,
			CAST(0 AS NUMERIC(22,0)) AS SubordinateAmount
		FROM ctefilterIOU cteiou		
		INNER JOIN #tmpCurrList tmpClist ON tmpClist.wCurr = cteiou.wCurrCode
	UNION ALL
	SELECT	cteiou.wCurrCode AS CurrCode,
			CAST(SUM(cteiou.wOutstanding)AS NUMERIC(22, 0)) AS Amount,
			CAST(SUM(IIF(cteiou.wAgentCodeIn = @sAgentCodeIn, cteiou.wOutstanding, 0))AS NUMERIC(22, 0)) AS PersonAmount,
			CAST(SUM(IIF(cteiou.wAgentCodeIn <> @sAgentCodeIn, cteiou.wOutstanding, 0))AS NUMERIC(22, 0)) AS SubordinateAmount			 
	FROM ctefilterIOU cteiou	
	GROUP BY cteiou.wCurrCode

		
	---------------------------------------------------------------------------------------------
	--DROP TABLE
	DROP TABLE IF EXISTS #tmpAgentlst
	DROP TABLE IF EXISTS #tmpCurrList
	
	
END

GO
