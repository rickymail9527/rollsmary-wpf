SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDWinLossInfoV2_Assets]
(
	
	/*  
		版面：報表-->MD報表-->MD殺數報表V2 資產分佈部分
		exec [spq].[GetRptMDWinLossInfoV2_Assets] '1000010180', 'N'
	*/
	@pAgentCodeIn varchar(14),
	@pShowSubLevel VARCHAR(1)	
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentAssets TABLE(
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(20), --貨幣 
		wBAmount DECIMAL(18,4), --存卡
		wCredit_SUM DECIMAL(18,4), --總批額
		wCapitalAmt  DECIMAL(18,4), --股本
		wMthInterestAmt DECIMAL(18,4), --月息
		wFreezeAmt DECIMAL(18,4), --凍結
		wIOUPenalty DECIMAL(18,4) --總利息
	)

	INSERT INTO @sAgentAssets (wCurrCode, wCurrCName, wBAmount, wCredit_SUM, wCapitalAmt, wMthInterestAmt, wFreezeAmt, wIOUPenalty)
	SELECT c.wCurrCode, c.wCName, 0,0,0,0,0,0
	FROM dbo.mCurrency c
	WHERE c.wCurrCode IN ('AUD','CNY','HKD','KRW','PHP','TWD','USD')

	--Get Current Rate
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType 
	INTO #sCurrRate 
	FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	;WITH cteAmount AS( 
		SELECT wCurrCode, SUM(wStoreCashChip) AS wBAmount, SUM(ISNULL(wCapitalAmt,0)) AS wCapitalAmt, 
			   SUM(ISNULL(wMthInterestAmt,0)) AS wMthInterestAmt, SUM(ISNULL(wFreezeAmt,0)) AS wFreezeAmt
		FROM dbo.mAgentBal
		WHERE wAgentCodeIn = @pAgentCodeIn
		GROUP BY wCurrCode
	)
	UPDATE aa
	SET aa.wBAmount = ISNULL(a.wBAmount,0), aa.wCapitalAmt = ISNULL(a.wCapitalAmt,0), aa.wMthInterestAmt = ISNULL(a.wMthInterestAmt,0), aa.wFreezeAmt = ISNULL(a.wFreezeAmt,0)
	FROM @sAgentAssets aa
	LEFT JOIN cteAmount a ON a.wCurrCode = aa.wCurrCode 

	--Get 罰息
	;WITH cteAllIOUPenalty AS (
		SELECT eip.wCurrCode, SUM(ISNULL(eip.wCurPenalty, 0) - ISNULL(eip.wTotSettleAmt, 0))  AS wIOUPenalty
		FROM dbo.eIOUPenalty AS eip
		WHERE eip.wActionType = '' AND
			  eip.wDisable_Current != 1 AND
			  eip.wDisable_Permanent != 1 AND
			  eip.wStatus = 'O' AND
			  eip.wAgentCodeIn = @pAgentCodeIn
		GROUP BY eip.wCurrCode
    )
	UPDATE aa
	SET aa.wIOUPenalty = ISNULL(aip.wIOUPenalty,0)
	FROM @sAgentAssets aa
	LEFT JOIN cteAllIOUPenalty aip ON aip.wCurrCode = aa.wCurrCode 

	INSERT INTO @sAgentAssets (wCurrCode, wCurrCName, wBAmount, wCredit_SUM, wCapitalAmt, wMthInterestAmt, wFreezeAmt, wIOUPenalty)
	SELECT 'TTL', N'[總數]折算港幣', SUM(aa.wBAmount * cr.wFxRate),0,SUM(aa.wCapitalAmt * cr.wFxRate),
		   SUM(aa.wMthInterestAmt * cr.wFxRate),SUM(aa.wFreezeAmt * cr.wFxRate),SUM(aa.wIOUPenalty * cr.wFxRate) 
	FROM @sAgentAssets aa
	LEFT JOIN #sCurrRate cr ON cr.wCurrCode = aa.wCurrCode 

	SELECT wCurrCode, wCurrCName, wBAmount, wCredit_SUM, wCapitalAmt, wMthInterestAmt, wFreezeAmt, wIOUPenalty
	FROM @sAgentAssets

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
			DROP TABLE #sCurrRate
END
GO
