SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentWinLossByMonths]
	
	@pAgentCodeIn VARCHAR(14), -- 戶口 (必填)
    @pYearMth VARCHAR(6),      -- 顯示月份 (必填)
    @pShowType VARCHAR(1),      -- P for Person 個人,S for Subordinate 下線
	@pToCurrCode VARCHAR(3),
	@pErrCode INT OUTPUT
	

	/*
		EXEC [apiGet].[RS_APP_GetAgentWinLossByMonths] '33000000010570', '202305' ,'P', 'HKD', ''
		EXEC [apiGet].[RS_APP_GetAgentWinLossByMonths] '33000000010061', '202305' ,'S', 'HKD', ''
		EXEC [apiGet].[RS_APP_GetAgentWinLossByMonths] '33000000010572', '202305' ,'P', 'HKD', ''
		EXEC [apiGet].[RS_APP_GetAgentWinLossByMonths] '33000000010062', '202305' ,'S', 'HKD', ''
		EXEC [apiGet].[RS_APP_GetAgentWinLossByMonths] '33000000010062', '202305' ,'P', 'USD', ''
		EXEC [apiGet].[RS_APP_GetAgentWinLossByMonths] '33000000010062', '202305' ,'S', 'USD', ''
	*/
AS
BEGIN

	SET NOCOUNT ON;

	
	----------------------------------------------------------------------------------------------------
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
            @sYearMth VARCHAR(6) = @pYearMth,
            @sShowType VARCHAR(1) = ISNULL(@pShowType, 'P'),
			@sToCurr VARCHAR(3) = @pToCurrCode

	----------------------------------------------------------------------------------------------------
	/*處理下線*/
    SELECT al.wAgentCodeIn
    INTO #tmpAgent
    FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al
    WHERE (@sShowType <> 'S'AND al.wAgentCodeIn = @sAgentCodeIn)
          OR
         (@sShowType = 'S'AND al.wAgentCodeIn <> @sAgentCodeIn);

	
	/*取匯率*/
	SELECT wCurr,wFxRate,wToCurr
	INTO #tmpCurrList
	FROM RollsMary.dbo.fnGetCurrList(N'', @sToCurr, @sYearMth, '','')
	
	/*判斷有無匯率*/
	IF　NOT EXISTS(SELECT 1 FROM #tmpCurrList)
		BEGIN			
			SET @pErrCode = 1018 -- ERR_CURRCODE_NOT_EXISTS			
			SELECT @pErrCode AS ErrCode			
			RETURN;
		END
		

	----------------------------------------------------------------------------------------------------
	/*處理上下數資料*/
	;WITH ctewinLoss AS(
		SELECT  mabrm.wYearMth AS YearMth, 
			mabrm.wCurrCode AS CurrCode,
			CAST(SUM(mabrm.wWinLossAPlay + mabrm.wWinLossTelAPlay + mabrm.wWinLossBPlay + mabrm.wWinLossTelBPlay) AS NUMERIC(22, 0)) AS WinLossAll,
			CAST(SUM(mabrm.wWinLossAPlay + mabrm.wWinLossTelAPlay)AS NUMERIC(22, 0)) AS WinLossAPlay, 
			CAST(SUM(mabrm.wWinLossBPlay + mabrm.wWinLossTelBPlay)AS NUMERIC(22, 0)) AS WinLossBPlay		 	
		FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm
			INNER JOIN #tmpAgent al
				ON mabrm.wAgentCodeIn = al.wAgentCodeIn
		WHERE mabrm.wYearMth = @sYearMth
		GROUP BY mabrm.wCurrCode, mabrm.wYearMth
	)

	SELECT  cwl.YearMth AS YearMth,
			'ALL' AS CurrCode,
			CAST(SUM((WinLossAll * clst.wFxRate)) AS NUMERIC(22, 0))AS WinLossAll,
			CAST(0 AS NUMERIC(22, 0)) AS WinLossAPlay, 
			CAST(0 AS NUMERIC(22, 0))  AS WinLossBPlay	
	FROM ctewinLoss cwl
		INNER JOIN #tmpCurrList clst
			ON cwl.CurrCode = clst.wCurr
	GROUP BY  cwl.YearMth
	UNION ALL
	SELECT *
	FROM ctewinLoss

	
	---------------------------------------------------------------------------------------------------
	/*Drop tmptable */
	DROP TABLE IF EXISTS #tmpAgent
	DROP TABLE IF EXISTS #tmpCurrList
END
GO
