SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[RS_APP_GetAgentChipBSummary]
	
	@pAgentCodeIn VARCHAR(14),
	@pToCurrCode VARCHAR(3),
	@pErrCode INT OUTPUT
	
	-- exec [apiGet].[RS_APP_GetAgentChipBSummary] N'33000000010055', N'', 0
	-- exec [apiGet].[RS_APP_GetAgentChipBSummary] N'33000000010081', N'SGD', 0
	-- exec [apiGet].[RS_APP_GetAgentChipBSummary] N'33000000010029', N'USD', 0 -- 正數
	-- exec [apiGet].[RS_APP_GetAgentChipBSummary] N'33000000010029', N'JPY', 0 -- 沒有該幣別
AS
BEGIN
	
	DECLARE
		@sYearMth VARCHAR(6) = CONVERT(VARCHAR(6), GETDATE(), 112), -- 當前日期
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
		@sToCurr VARCHAR(3) = @pToCurrCode
		
	 
	SET NOCOUNT ON;    
	------------------------------------------------------------------------------------
	/*處理幣別*/	
	SELECT wCurr,wFxRate,wToCurr
	INTO #tmpCurrList
	FROM RollsMary.dbo.fnGetCurrList(N'', @sToCurr, '', '','')

	/*判斷有無匯率*/
	IF　NOT EXISTS(SELECT 1 FROM #tmpCurrList)
		BEGIN
			SET @pErrCode = 1018 -- ERR_CURRCODE_NOT_EXISTS			
			SELECT @pErrCode AS ErrCode
			RETURN;		
		END
	
	------------------------------------------------------------------------------------
	/*Get Chip data*/	
	SELECT 
		mab.wCurrCode,
		ISNULL(CAST(SUM(mab.wStoreCashChip) AS NUMERIC(22,0)),0) AS wStoreCashChip
	INTO #tmpmab
	FROM RollsMary.dbo.mAgentBal AS mab	
	WHERE mab.wAgentCodeIn = @sAgentCodeIn
	GROUP BY mab.wCurrCode;
	-------------------------------------------------------------------------------------
	/*處理匯率資料與合併資料*/
	
	SELECT 
		'ALL' AS wCurrCode,		
		ISNULL(CAST(SUM(mab.wStoreCashChip * fgcl.wFxRate) AS NUMERIC(22,0)), 0) AS wStoreCashChip 
	FROM #tmpmab　mab
	INNER JOIN #tmpCurrList AS fgcl
		ON fgcl.wCurr = mab.wCurrCode
	UNION ALL
	SELECT *
	FROM #tmpmab
	
	-------------------------------------------------------------------------------------
	/*DROP TABLE*/
	DROP TABLE IF EXISTS #tmpmab
	DROP TABLE IF EXISTS #tmpCurrList

	-------------------------------------------------------------------------------------
	/*SELECT 'ALL' AS wCurrCode,
		   CAST(SUM(mab.wStoreCashChip * fgcl.wFxRate) AS NUMERIC(22,0)) AS wStoreCashChip
	FROM RollsMary.dbo.mAgentBal AS mab
		INNER JOIN RollsMary.dbo.fnGetCurrList('', @sToCurr, '', '', '') AS fgcl
			ON fgcl.wCurr = mab.wCurrCode
	WHERE mab.wAgentCodeIn = @sAgentCodeIn
	UNION ALL
	SELECT mab.wCurrCode,
		   CAST(SUM(mab.wStoreCashChip) AS NUMERIC(22,0)) AS wStoreCashChip
	FROM RollsMary.dbo.mAgentBal AS mab	
	WHERE mab.wAgentCodeIn = @sAgentCodeIn
	GROUP BY mab.wCurrCode;*/
	------------------------------------------------------------------------------------
	

END
GO
