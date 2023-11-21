SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentIOUPenalty]
	
	@pAgentCodeIn VARCHAR(14), -- 必填
	@pToCurrCode VARCHAR(3), -- 必填
	@pErrCode INT OUTPUT


	/*
		EXEC　[apiGet].[RS_APP_GetAgentIOUPenalty]　'1000010180', N'HKD', ''
		EXEC　[apiGet].[RS_APP_GetAgentIOUPenalty]　'1000010180', N'PHP', ''
		EXEC　[apiGet].[RS_APP_GetAgentIOUPenalty]　'1000010180', N'AUD', ''
		EXEC　[apiGet].[RS_APP_GetAgentIOUPenalty]　'1000010180', N'JPY', ''
		EXEC　[apiGet].[RS_APP_GetAgentIOUPenalty]　'33000000010575', N'HKD', ''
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

	/*處理幣別*/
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
		INNER JOIN #tmpAgentlst tmpal
				ON tmpal.wAgentCodeIn = eip.wAgentCodeIn				
		WHERE  ISNULL(eip.wActionType, '') = ''
				AND eip.wStatus = 'O'
				AND eip.wDisable_Permanent != 1
				AND eip.wDisable_Current !=1 
	)

	---------------------------------------------------------------------------------------------------------
	SELECT 
		'ALL' AS CurrCode,
		CAST(ISNULL(SUM(cteioup.IOUPenalty * clst.wFxRate), 0)AS NUMERIC(22,0))AS Amount,		
		CAST(0 AS NUMERIC(22,0))AS PersonAmount, 
		CAST(0 AS NUMERIC(22,0)) AS SubordinateAmount
	FROM cteIOUPenalty cteioup
	INNER JOIN #tmpCurrList clst ON clst.wCurr = cteioup.wCurrCode
	UNION ALL
	SELECT 
		cteioup.wCurrCode AS CurrCode, 
		CAST(SUM(cteioup.IOUPenalty) AS NUMERIC(22,0)) AS Amount,
		CAST(SUM(IIF(cteioup.wAgentCodeIn = @sAgentCodeIn, cteioup.IOUPenalty, 0))AS NUMERIC(22,0))AS PersonAmount,
		CAST(SUM(IIF(cteioup.wAgentCodeIn <> @sAgentCodeIn, cteioup.IOUPenalty, 0))AS NUMERIC(22,0))AS SubordinateAmount		
	FROM cteIOUPenalty cteioup
	GROUP BY cteioup.wCurrCode
	

	-----------------------------------------------------------------------------------------------
	--DROP TABLE
	DROP TABLE IF EXISTS #tmpAgentlst
	DROP TABLE IF EXISTS #tmpCurrList
	
	
END

GO
