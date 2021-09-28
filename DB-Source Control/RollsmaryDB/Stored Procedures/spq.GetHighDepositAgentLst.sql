SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHighDepositAgentLst]
(
/*
   說明：2019-11-07,OP#35030,取得大額以上層級的Agent
   2019-11-11_11:45:36 加上返回JsonResult  ***simon***
   2020-01-10 取匯率改為查數易方法，參照[spq].[GetAgentSummary_AmountByCurrCode]
   2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle

  EXEC [spq].[GetHighDepositAgentLst] ''

  DECLARE @pOutputRsultJson NVARCHAR(max)  
  EXEC [spq].[GetHighDepositAgentLst] '', 'Y', @pOutputRsultJson output
  select @pOutputRsultJson AS JsonList
  
*/
  @pAgentCodeIn			VARCHAR(14) = '',
  @pIsOnlyOutputJson	VARCHAR(1) = 'N', --Y / N, Y= Only output Json,但不Select List, N =Only Select List, default=N
  @pOutputRsultJson		NVARCHAR(max) = '' OUTPUT--返回Result List Join
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sYearMth VARCHAR(6) = '';
	CREATE TABLE #sCurrRate(
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wFxRateMonth numeric(12,6),
		wFxRateDefault numeric(12,6)
	);

		--外線Line
	CREATE TABLE #sOtherLine_hda(
		wLineGrp	NVARCHAR(10)
	)

	--先取得外線戶口
	INSERT INTO  #sOtherLine_hda(wLineGrp)
		SELECT wLineGrp FROM Rollsmary.[dbo].[fnAgentAccountTypeUpDownV4OtherLine]();

	SELECT @sYearMth = p.wYear + p.wMonth
    FROM (
			SELECT TOP 1 wCompNo,wDate
			FROM eCompShift
			WHERE wCompNo = 10 AND wCageCodeIn = '1000000001' AND wLineGrp = ''
			ORDER BY wDate DESC,wShift DESC
		) e
	LEFT JOIN mSettlePeriod p ON p.wCompNo = e.wCompNo AND e.wDate BETWEEN p.wStartDate AND p.wEndDate

	INSERT INTO #sCurrRate
	SELECT mc.wCurrCode,
		(SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wDate <= CONVERT(DATE, GETDATE()) 
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'DATE'
		ORDER BY mcp.wDate DESC) AS wFxRate, 
		(SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wYearMth <= @sYearMth 
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'MONTH'
		ORDER BY mcp.wYearMth DESC) AS wFxRateMonth, 
		isnull( (SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wType = 'DEFAULT'
		ORDER BY mcp.wYearMth DESC),1) AS wFxRateDefault 	
	FROM dbo.mCurrency mc


   ;WITH cteExcludeAgent AS (
		SELECT wAgentCodeIn 
		FROM dbo.mAgent AS ma 
		LEFT JOIN #sOtherLine_hda sol ON (ma.wLineGrp = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) AND ma.wShareGrp NOT IN('OJ')
		WHERE ma.wStatus IN ('A','I') 
		 AND (   ma.wAgentCode LIKE N'%營%' 
			  OR ma.wAgentCode LIKE N'%舊%'
			   OR sol.wLineGrp IS NOT NULL
			 --2020-06-04_14:30:04以下寫法不正確， 更改爲Join #sOtherLine 
			 --OR ma.wLineGrp IN (SELECT wLineGrp FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine()) 
			  --OR ma.wViewGrp IN (SELECT wLineGrp FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine())
			  OR wAgentCodeIn IN (SELECT wAgentCodeIn FROM mAgentIdentity WHERE wType = 'COMPANY_ACCT' AND wValue = 'Y')
			) 
	 UNION ALL   --特殊戶口 也算外線
	    SELECT '5000013343' AS wAgentCodeIn UNION ALL  
	    SELECT '9500026158' AS wAgentCodeIn
   ),cteAgentBal AS (
	   SELECT
		  ab.wAgentCodeIn,
		  wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, cp.wFxRateDefault)),
		  wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, cp.wFxRateDefault)),
		  wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, cp.wFxRateDefault))
	   FROM mAgentBal ab WITH (NOLOCK)
	   --LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
	   LEFT JOIN #sCurrRate cp ON cp.wCurrCode = ab.wCurrCode  --2020-01-10 取匯率改為查數易方法
	   INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
	   INNER JOIN dbo.mCage cg ON cg.wCageCodeIn = ab.wCageCodeIn
	   GROUP BY ab.wAgentCodeIn
    )	
	SELECT ab.wAgentCodeIn, ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip, ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt, ISNULL(ab.wHoldChipAmt, 0) AS wHoldChipAmt,
	        CASE WHEN (ISNULL(ab.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0) - ISNULL(ab.wHoldChipAmt, 0)) >= 50000000 THEN 'GIANT'
			WHEN (ISNULL(ab.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0) - ISNULL(ab.wHoldChipAmt, 0)) >= 30000000 THEN 'HIGH'
			WHEN (ISNULL(ab.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0) - ISNULL(ab.wHoldChipAmt, 0)) >= 10000000 THEN 'BIG'
		    END AS wHighDepositLvl 
	INTO #sHighDepositAgentLst
	FROM cteAgentBal ab 
	LEFT JOIN cteExcludeAgent ea ON ab.wAgentCodeIn = ea.wAgentCodeIn
	WHERE ea.wAgentCodeIn IS NULL 
	  AND ((ISNULL(ab.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0) - ISNULL(ab.wHoldChipAmt, 0)) >= 10000000)
	  AND (ISNULL(@pAgentCodeIn, '')  = '' OR ISNULL(@pAgentCodeIn, '') = ab.wAgentCodeIn);


    IF ISNULL(@pIsOnlyOutputJson,'') = 'Y'
	BEGIN
		SELECT @pOutputRsultJson = (
			SELECT shda.wAgentCodeIn, shda.wStoreCashChip, shda.wMthInterestAmt, shda.wHoldChipAmt, shda.wHighDepositLvl  
				FROM #sHighDepositAgentLst AS shda FOR JSON PATH 
		);
	END
	ELSE
	BEGIN
		SELECT shda.wAgentCodeIn, shda.wStoreCashChip, shda.wMthInterestAmt, shda.wHoldChipAmt, shda.wHighDepositLvl  
			FROM #sHighDepositAgentLst shda;
	END

	IF OBJECT_ID('tempdb..#sHighDepositAgentLst') IS NOT NULL
		DROP TABLE #sHighDepositAgentLst;
    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate;
	IF OBJECT_ID('tempdb..#sOtherLine_hda') IS NOT NULL
		DROP TABLE #sOtherLine_hda;
END
GO
