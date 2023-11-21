SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentSummary]
	
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pToCurrCode VARCHAR(3)

	/*
		exec  [apiGet].[RS_APP_GetAgentSummary] N'33000000010566', '201406', 'HKD'
		exec  [apiGet].[RS_APP_GetAgentSummary] N'33000000010566', '202003', 'HKD'
		exec  [apiGet].[RS_APP_GetAgentSummary] N'33000000010566', '202304', 'USD'
	*/
AS
BEGIN
	DECLARE 
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
		@sYearMth VARCHAR(6) = @pYearMth,
		@sToCurr VARCHAR(3) = @pToCurrCode

	SET NOCOUNT ON;

-----------------------------------------------------------------------------------------------		
	/*取下線	*/
	SELECT al.wAgentCodeIn
    INTO #tmpAgentlst
    FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al


	/*取出目前匯率*/
	SELECT wCurr,wFxRate,wToCurr
	INTO #tmpCurrList
	FROM RollsMary.dbo.fnGetCurrList(N'', @sToCurr, @sYearMth, '','')

	/**/
	SELECT wPeriodCodeIn
	INTO #tmpSettlePeriod
	FROM RollsMary.dbo.mSettlePeriod msp
	WHERE CONCAT(msp.wYear, msp.wMonth) = @sYearMth
-----------------------------------------------------------------------------------------------	
	;WITH cteExpTran AS (
			SELECT 		
			eet.wCurCode AS CurCode, 
			eet.wAmount AS　Amount		
		FROM RollsMary.dbo.eExpTran eet
		INNER JOIN #tmpSettlePeriod tslp 
		ON tslp.wPeriodCodeIn = eet.wPeriodCodeIn
		WHERE eet.wAgentCodeIn = @sAgentCodeIn
	), 
	cteBFTran AS (	
		SELECT
		ebft.wCurrCode AS CurCode,
		ebft.wInAmt AS Amount				
		FROM RollsMary.dbo.eBFTran ebft
		INNER JOIN #tmpSettlePeriod tslp 
			ON ebfT.wPeriodCodeIn =tslp.wPeriodCodeIn
		WHERE ebfT.wItemGrp = 'BFEXP' AND 
			ebft.wAgentCodeIn = @sAgentCodeIn                   
	),	
	cteBalRollingMonth AS(
		/*
			取輸贏數與轉碼數，並處理匯率
		*/
		SELECT 
			CAST((mabrm.wWinLossAPlay * clst.wFxRate) AS NUMERIC(22,0)) AS wWinLossAPlay,
			CAST((mabrm.wWinLossBPlay * clst.wFxRate) AS NUMERIC(22, 0)) AS wWinLossBPlay,  
			CAST((mabrm.wWinLossTelAPlay * clst.wFxRate) AS　NUMERIC(22, 0)) AS wWinLossTelAPlay, 
			CAST((mabrm.wWinLossTelBPlay * clst.wFxRate) AS　NUMERIC(22, 0)) AS wWinLossTelBPlay,
			CAST((mabrm.wRollingAPlay * clst.wFxRate) AS　NUMERIC(22, 0)) AS wRollingAPlay,
			CAST((mabrm.wRollingBPlay * clst.wFxRate) AS　NUMERIC(22, 0)) AS wRollingBPlay
		FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm
			INNER JOIN #tmpAgentlst tagentlst ON tagentlst.wAgentCodeIn = mabrm.wAgentCodeIn
			INNER JOIN #tmpCurrList clst ON mabrm.wCurrCode = clst.wCurr
			WHERE mabrm.wYearMth = @sYearMth
	),	
	cteCashChip AS (
		/*總存款*/		
		SELECT N'cashChip' AS SummaryName, 
			ISNULL(CAST(SUM((mab.wStoreCashChip * currlist.wFxRate)) AS NUMERIC(22, 0)),0) AS ToCurrAmount
		FROM RollsMary.dbo.mAgentBal mab
		INNER JOIN #tmpCurrList currlist ON currlist.wCurr = mab.wCurrCode
		WHERE mab.wAgentCodeIn = @sAgentCodeIn
	),
	cteIou AS (
		/*總貸款*/
		SELECT N'IOU' AS SummaryName,
			ISNULL(CAST(SUM(mai.wOutstanding * currlist.wFxRate)AS NUMERIC(22, 0)), 0) AS ToCurrAmount
		FROM RollsMary.dbo.mAgentIOU mai 		
		INNER JOIN #tmpAgentlst tagentlst ON tagentlst.wAgentCodeIn = mai.wAgentCodeIn
		INNER JOIN #tmpCurrList currlist ON currlist.wCurr = mai.wCurrCode
	),
	cteRolling AS (
		/*本月轉碼數*/
		
		SELECT  N'rollingByMth' AS SummaryName, 				
				ISNULL(CAST(SUM(wRollingAPlay + wRollingBPlay) AS NUMERIC(22,0)),0)AS ToCurrAmount
		FROM ctebalrollingmonth
	),
	cteWinLoss AS (
		/*本月輸贏數*/		
		SELECT N'winLossByMth' AS SummaryName,				
				ISNULL(CAST(SUM(wWinLossAPlay + wWinLossBPlay + 
						wWinLossTelAPlay + wWinLossTelBPlay)AS NUMERIC(22, 0)),0) AS ToCurrAmount
		FROM ctebalrollingmonth
	),
	cteExpense AS(
		/*本月消費*/
		SELECT N'expenseByMth'AS SummaryName, 
			ISNULL(CAST(SUM(trandata.Amount * tmpcl.wFxRate) AS NUMERIC(22,0)),0)AS ToCurrAmount
		FROM
			(SELECT * FROM cteExpTran UNION ALL SELECT * FROM cteBFTran ) AS trandata
			INNER JOIN #tmpCurrList tmpcl ON trandata.CurCode = tmpcl.wCurr
	)/* 暫時先註解掉
		,	
		cteRebenue AS (
		/*預估收益 estimated revenue */
		SELECT N'estimatedRevenue' AS summaryname ,CAST(SUM(0)AS NUMERIC(22,4)) AS AmountHKD
	)
	
	*/
	

	
	---------------------------------------------------------------------
	SELECT * FROM cteCashChip
	UNION ALL
	SELECT * FROM cteIou
	UNION ALL	
	SELECT * FROM cteRolling
	UNION ALL
	SELECT * FROM cteWinLoss
	--UNION ALL
	--SELECT * FROM cteRebenue	

	---------------------------------------------------------------------------------------
	/*Drop tmptable */
	DROP TABLE IF EXISTS #tmpAgentlst
	DROP TABLE IF EXISTS #tmpCurrList
	DROP TABLE IF EXISTS #tmpSettlePeriod
	
	/*
		SELECT lv.wAgentCodeIn -- @pAgentCodeIn 的所有下線 Agent	
		FROM RollsMary.dbo.mAgentLevel lv
			INNER JOIN RollsMary.dbo.mAgent ag
				ON lv.wAgentCodeIn = ag.wAgentCodeIn
		WHERE lv.wLvlAgentCodeIn = @sAgentCodeIn
				AND lv.wExpireYearMth = ''
	
	*/
END


GO
