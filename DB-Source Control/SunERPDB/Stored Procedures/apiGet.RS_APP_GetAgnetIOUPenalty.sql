SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgnetIOUPenalty]
	
	@pAgentCodeIn VARCHAR(14), -- 必填
	@pToCurrCode VARCHAR(3), -- 必填
	@pErrCode INT OUTPUT

	/*
		EXEC　[apiGet].[RS_APP_GetAgnetIOUPenalty]　'33000000010568', N'HKD', ''
		EXEC　[apiGet].[RS_APP_GetAgnetIOUPenalty]　'55000000010176', N'PHP', ''
		EXEC　[apiGet].[RS_APP_GetAgnetIOUPenalty]　'55000000010114', N'AUD', ''
	*/
AS
BEGIN
	DECLARE
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
		@sYearMth VARCHAR(6) = convert(varchar(6), getdate(), 112), --現在時間
		@sToCurr  VARCHAR(3) = @pToCurrCode	
	SET NOCOUNT ON;
	------------------------------------------------------------
    /*
		取下線 
		@sYearMth =>目前時間，因為fnGetLevelListWithFilter需要傳入時間					
	*/
	SELECT al.wAgentCodeIn
	INTO #tmpAgentlst
	FROM RollsMary.dbo.fnGetLevelListWithFilter
		(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al

	/**/
	SELECT wCurr,wFxRate,wToCurr
	INTO #tmpCurrList
	FROM RollsMary.dbo.fnGetCurrList(N'', @sToCurr, '', '','')


	/*判斷有無該匯率*/
	IF　NOT EXISTS(SELECT 1 FROM #tmpCurrList)
		BEGIN
			SET @pErrCode = 1018 -- ERR_CURRCODE_NOT_EXISTS			
			SELECT @pErrCode AS ErrCode
			RETURN;
		END
	------------------------------------------------------------------------------------
	;WITH cteIOUPenalty AS (
		SELECT 
			eip.wAgentCodeIn,
			eip.wCurrCode,
			CAST((eip.wInAmt - eip.wTotSettleAmt) AS NUMERIC(22,0)) AS IOUPenalty			
		FROM RollsMary.dbo.eIOUPenalty eip
		LEFT JOIN #tmpAgentlst tmpal
				ON tmpal.wAgentCodeIn = eip.wAgentCodeIn		
	)

	---------------------------------------------------------------------------------------------------------
	SELECT 
		'ALL' AS CurrCode, 
		CAST(SUM((cteioup.IOUPenalty * clst.wFxRate)) AS NUMERIC(22,0)) AS Amount, 
		CAST(0 AS NUMERIC(22,0))AS PersonAmount, 
		CAST(0 AS NUMERIC(22,0)) AS SubordinateAmount
	FROM cteIOUPenalty cteioup
	INNER JOIN #tmpCurrList clst ON clst.wCurr = cteioup.wCurrCode
	UNION ALL
	SELECT 
		cteioup.wCurrCode AS CurrCode, 
		SUM(CAST(cteioup.IOUPenalty AS NUMERIC(22,0))) AS Amount, 
		SUM(CAST(IIF(cteioup.wAgentCodeIn = @sAgentCodeIn, cteioup.IOUPenalty, 0) AS NUMERIC(22,0))) AS PersonAmount, 
		SUM(CAST(IIF(cteioup.wAgentCodeIn <> @sAgentCodeIn, cteioup.IOUPenalty, 0) AS NUMERIC(22,0))) AS SubordinateAmount
	FROM cteIOUPenalty cteioup
	GROUP BY cteioup.wCurrCode

	
	
	/*SELECT 
		'ALL' AS CurrCode, 
		CAST(SUM((PersonAmount + SubordinateAmount) * clst.wFxRate) AS NUMERIC(22,0)) AS Amount, 
		CAST(0 AS NUMERIC(22,0))AS PersonAmount, 
		CAST(0 AS NUMERIC(22,0)) AS SubordinateAmount
	FROM ctePersonIOU piou
	JOIN cteSubordinateIOU siou ON siou.wCurrCode = piou.wCurrCode
	JOIN #tmpCurrList clst ON clst.wCurr = piou.wCurrCode
	UNION ALL
	SELECT 
		piou.wCurrCode AS CurrCode, 
		CAST((PersonAmount + SubordinateAmount) AS NUMERIC(22,0)) AS Amount, 
		piou.PersonAmount, 
		SubordinateAmount	
	FROM ctePersonIOU piou
	JOIN cteSubordinateIOU siou ON siou.wCurrCode = piou.wCurrCode*/
	

	-----------------------------------------------------------------------------------------------
	--DROP TABLE
	DROP TABLE IF EXISTS #tmpAgentlst
	DROP TABLE IF EXISTS #tmpCurrList
	
	
END

GO
