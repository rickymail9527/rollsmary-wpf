SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[RS_APP_GetAgentRollingByMonths]
(
    /*
		Get Agent Rolling By Months 
	*/

    -- exec apiGet.RS_APP_GetAgentRollingByMonths '1000010180', '202006' ,'P', 'HKD', 0
	-- exec apiGet.RS_APP_GetAgentRollingByMonths '1000010180', '201406' ,'S', 'HKD', 0
	-- exec apiGet.RS_APP_GetAgentRollingByMonths '1000010180', '201406' ,'S', 'JPY', 0

    @pAgentCodeIn VARCHAR(14), -- 戶口 (必填)
    @pYearMth VARCHAR(6),      -- 顯示月份 (必填)
    @pShowType VARCHAR(1),      -- P for Person 個人,S for Subordinate 下線
	@pToCurrCode VARCHAR(3),
	@pErrCode INT OUTPUT-- 轉換的幣別
	
)
AS
BEGIN
    SET NOCOUNT ON;

    --For DBML

    --SELECT
    --	YearMth	= CAST(''	AS VARCHAR(6)),				
    --	CurrCode = CAST(''	AS VARCHAR(3)),					
    --	RollAPlay = CAST(0 AS NUMERIC(22,4)),
    --	RollBPlay = CAST(0 AS NUMERIC(22,4)),		
    --	RollAll = CAST(0 AS NUMERIC(22,4))		
    --return	

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    --------------------------------------------------------------------------------------------------------------------------------

    DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
            @sYearMth VARCHAR(6) = @pYearMth,
            @sShowType VARCHAR(1) = ISNULL(@pShowType, 'P'),
			@sToCurr VARCHAR(3) = @pToCurrCode
    --------------------------------------------------------------------------------------------------------------------------------

    -- 下線
    SELECT *
    INTO #tmpAgent
    FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al
    WHERE (
              @sShowType != 'S'
              AND al.wAgentCodeIn = @sAgentCodeIn
          )
          OR
          (
              @sShowType = 'S'
              AND al.wAgentCodeIn != @sAgentCodeIn
          );
	/*處理匯率*/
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
    --------------------------------------------------------------------------------------------------------------------------------
	SELECT mabrm.wYearMth AS YearMth,
           N'ALL' AS CurrCode,
           CAST(0 AS　NUMERIC(22, 0)) AS RollAPlay,
           CAST(0 AS NUMERIC(22, 0)) AS RollBPlay,           
		   CAST(SUM((mabrm.wRollingAPlay + mabrm.wRollingBPlay) * clist.wFxRate) AS NUMERIC(22, 0)) AS RollAll
    FROM RollsMary.dbo.mAgentBalRollingMonth mabrm
        INNER JOIN #tmpAgent al
            ON mabrm.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN #tmpCurrList clist
			ON mabrm.wCurrCode = clist.wCurr
    WHERE mabrm.wYearMth = @sYearMth
	GROUP BY mabrm.wYearMth
	UNION ALL
    SELECT mabrm.wYearMth AS YearMth,
           mabrm.wCurrCode AS CurrCode,
           CAST(SUM(mabrm.wRollingAPlay) AS NUMERIC(22, 0)) AS RollAPlay,
           CAST(SUM(mabrm.wRollingBPlay) AS NUMERIC(22, 0)) AS RollBPlay,
           CAST(SUM(mabrm.wRollingAPlay + mabrm.wRollingBPlay) AS NUMERIC(22, 0)) AS RollAll		   
    FROM RollsMary.dbo.mAgentBalRollingMonth mabrm
        INNER JOIN #tmpAgent al
            ON mabrm.wAgentCodeIn = al.wAgentCodeIn
    WHERE mabrm.wYearMth = @sYearMth
    GROUP BY mabrm.wYearMth,
             mabrm.wCurrCode;

    IF OBJECT_ID('tempdb..#tmpAgent') IS NOT NULL
        DROP TABLE #tmpAgent;
	
	DROP TABLE IF EXISTS #tmpCurrList


END;









GO
