SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptJ11J12]
(
/*
	版面: 報表->J11及J12博彩佣金報表
	2020-02-27 OP#31884,J11及J12博彩佣金報表優化
	2020-03-18 OP#31884,B數加 Q線&V線戶口

    exec  [spq].[GetRptJ11J12] '201907',0,'','N','N'
*/
	@pDatePeroid AS		VARCHAR(6),
	@pCompNo	AS		INT,
	@pLineGrp	AS		NVARCHAR(20),  --20170504  R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS	VARCHAR(1),
	@pOnlyGreaterThanMaxComm AS VARCHAR(1) = 'N'  --Y 只顯示佣金比率大於1.25%數據
)
AS
BEGIN
	SET NOCOUNT ON;
	 --for dbml
   /* 
      Declare @sResult table(
        wDnAgentCodeIn VarChar(14),
        wAgentCodeIn VarChar(14),
		wAgentCode NVarChar(20),
		wCName NVarChar(50),
		wSettleLevel Int Not Null,
		wTotalRoll Decimal(38,4),
		wTotalComm Decimal(38,4),
		wTotalDrink Decimal(38,4),
		wWinLoss	DECIMAL(18, 4),
		wDataType VARCHAR(1)
	);
	  Select * from @sResult;  return;--*/
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pDatePeroid, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pDatePeroid, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)


--V線戶口 OP#11253, J11J12報表加顯示V線戶口
--Q線戶口 OP#17950,  J11J12報表加入OJ線戶口 2018-04-11 
BEGIN

    CREATE TABLE #sComm (
	   [wDnAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	VARCHAR(14),
	   [wAgentCode]	NVARCHAR(20),
	   [wCName]		NVARCHAR(50),
	   [wSettleLevel]	INT,
	   [wTotalRoll]	DECIMAL(18, 4),
	   [wTotalComm]	DECIMAL(18, 4),
	   [wTotalDrink]	DECIMAL(18, 4),
       wWinLoss	DECIMAL(18, 4),
	   wDataType VARCHAR(1)
    );

    SELECT
	   esis.wCompNo,
	   esis.wChipCode,
	   CAST(esis.wCommRate10 / 10000 AS DECIMAL(18, 4)) AS wCommRate,
	   CAST(esis.wDrinkRate10 / 10000 AS DECIMAL(18, 4)) AS wDrinkRate,
	   esis.wCurrCode,
	   ISNULL(esis.wPlayType, '') AS wPlayType,
	   esis.wCageCodeIn
    INTO #sCommDrinkRate
    FROM dbo.eSettleItemSet esis
    WHERE esis.wType = 'D'
		AND esis.wExpireYearMth = ''
		AND esis.wLineGrp = ''
		AND esis.wRollTypeCode = 'C';

    INSERT INTO #sComm (	  wDnAgentCodeIn,
					  wAgentCodeIn,
					  wAgentCode,
					  wCName,
					  wSettleLevel,
					  wTotalRoll,
					  wTotalComm,
					  wTotalDrink,
					  wWinLoss,
					  wDataType
				   )
    SELECT
	   tmp.wDnAgentCodeIn,
	   tmp.wAgentCodeIn,
	   tmp.wAgentCode,
	   tmp.wCName,
	   tmp.wSettleLevel,
	   SUM(tmp.wTotalRoll),
	   IIF((SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100), (1.25 / 100) * SUM(tmp.wTotalRoll) - SUM(tmp.wTotalDrink), SUM(tmp.wTotalComm)),  --if > 1.25, set comm + drink / roll = 1.25
	   SUM(tmp.wTotalDrink),
	   0 AS wWinLoss,
	   'A' AS wDataType
    FROM
    (   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = ertd.wCurrCode
									AND ccdr.wChipCode = ert.wChipCode
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wLineGrp = 'V'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL
	   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = 'HKD'
									AND ccdr.wChipCode = 'HKD'
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wLineGrp = 'V'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL --2018-04-11 加QJ線(股東組是OJ)
	    SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = ertd.wCurrCode
									AND ccdr.wChipCode = ert.wChipCode
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wShareGrp = 'OJ'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL
	   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = 'HKD'
									AND ccdr.wChipCode = 'HKD'
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wShareGrp = 'OJ'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0

	   --End2018-04-11 加QJ線
    ) AS tmp
	--WHERE ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR 
    GROUP BY tmp.wDnAgentCodeIn,
		   tmp.wAgentCodeIn,
		   tmp.wAgentCode,
		   tmp.wCName,
		   tmp.wSettleLevel 
    HAVING  ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR (SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100)
END;

--2020-02-26, OP#31884 增加B數
BEGIN
	CREATE TABLE #sSpecialBPlayRefNo(
			wBPlayRefNo VARCHAR(15)
		)
	CREATE table #BPlayList
		(	
			wBPlayTranRID			bigint,
			wRefBPlayNo				VARCHAR(20),
			wAgentCodeIn            varchar(14),
			wRolling				numeric(18, 4) default 0,
			wWinLoss				numeric(18, 4) default 0,	
		);
	CREATE TABLE #sBPlayComm (
			RowNo INT,
		   [wBPlayTranRID] BIGINT,
			wRefBPlayNo	 VARCHAR(20),
		   [wAgentCodeIn]	VARCHAR(14),
		   [wAgentCode]	NVARCHAR(20),
		   [wCName]		NVARCHAR(50),
		   [wSettleLevel]	INT,
		   wType  VARCHAR(5),
		   [wTotalRoll]	DECIMAL(18, 4),
		   [wWinLoss]	DECIMAL(18, 4),
		   [wTotalComm]	DECIMAL(18, 4),
		   [wCommRate]  DECIMAL(18, 4),
		   [wTotalDrink]	DECIMAL(18, 4)
		);
	CREATE TABLE #sCommBPlay (
	   [wDnAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	VARCHAR(14),
	   [wAgentCode]	NVARCHAR(20),
	   [wCName]		NVARCHAR(50),
	   [wSettleLevel]	INT,
	   [wTotalRoll]	DECIMAL(18, 4),
	   [wTotalComm]	DECIMAL(18, 4),
	   [wTotalDrink]	DECIMAL(18, 4),
       wWinLoss	DECIMAL(18, 4),
	   wDataType VARCHAR(1)
    );

    SELECT
	   esis.wCompNo,
	   esis.wChipCode,
	   CAST(esis.wCommRate10 / 10000 AS DECIMAL(18, 4)) AS wCommRate,
	   CAST(esis.wDrinkRate10 / 10000 AS DECIMAL(18, 4)) AS wDrinkRate,
	   esis.wCurrCode,
	   ISNULL(esis.wPlayType, '') AS wPlayType,
	   esis.wCageCodeIn
    INTO #sBPayCommDrinkRate
    FROM [dbo].[eBPlaySettleItemSet] esis
    WHERE esis.wType = 'D'
		AND esis.wExpireYearMth = ''
		AND esis.wLineGrp = ''

    ;With cteAllTelebetTranDtl AS (
				SELECT RowID, wBPlayRefNo, wType FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
				UNION ALL
				SELECT RowID, wBPlayRefNo, wType FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
			), cteEasyBetBPlay as 
			(
				Select DISTINCT ttd.wBPlayRefNo
				From cteAllTelebetTranDtl ttd
				Where ttd.wType = 'FUND_IN'
					AND ISNULL(ttd.wBPlayRefNo,'') != ''
			),cteSCMv3BPlay AS(
				SELECT DISTINCT ttpti.RefNo AS wBPlayRefNo
				FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti
				WHERE ttpti.PlayType ='BPlay' AND
					  ttpti.RefNo <> ''
			),cteAllSpecialBPlay AS(
				SELECT wBPlayRefNo
				FROM cteEasyBetBPlay
				UNION
				SELECT wBPlayRefNo
				FROM cteSCMv3BPlay
			)

			INSERT INTO #sSpecialBPlayRefNo
			(
			    wBPlayRefNo
			)
			SELECT casbp.wBPlayRefNo
			FROM cteAllSpecialBPlay casbp

    ;With cteAllBPlayTran AS (
		  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus, wPeriodCodeIn FROM dbo.eBPlayTran AS ebpt --因為
		  UNION ALL
		  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus, wPeriodCodeIn FROM arch.vwBPlayTran AS vbpt
	     )	
		, cteAllBPlayTranDtl AS (
			 SELECT wExternalAgentCodeName, wCapitalCurrCode,wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, 
			 wTableCheckOutAmt, wCommRate, wExpense, wCashOut , wCapitalType, wGameSite, wCapital, wBPlayTranRID, wSeqNo,
			 wStatusPlace, wStatusBPlay, wRolling, wWinLoss FROM dbo.eBPlayTranDtl AS ebptd
			 UNION ALL
			 SELECT wExternalAgentCodeName, wCapitalCurrCode,wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, 
			 wTableCheckOutAmt, wCommRate, wExpense, wCashOut , wCapitalType, wGameSite, wCapital, wBPlayTranRID, wSeqNo,
			 wStatusPlace, wStatusBPlay, wRolling, wWinLoss FROM arch.vwBPlayTranDtl AS vbptd
	     )	
		, cteBPlay as (
			Select p.RowID as wBPlayTranRID,p.wAgentCodeIn, p.wStartDate, p.wEndDate, p.wCurDateTime as wStartDateTime, '' as wIsMainIntroduce, pd.wExternalAgentCodeName, pd.wCapitalCurrCode,
					dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) as wFxRate,
					pd.wGameSite, l.wTitle as wGameSiteName, pde.wTableCheckOutAmt, pde.wCapital, 0 as wRatio, pd.wCommRate, pd.wExpense, pd.wCashOut , pd.wCapitalType, p.wRefNo AS wRefBPlayNo --因為了報表Sum總數以B數單來group by
				From cteAllBPlayTran p
					LEFT JOIN #sSpecialBPlayRefNo sbprn ON sbprn.wBPlayRefNo = p.wRefNo
					Left Join cteAllBPlayTranDtl pd on pd.wBPlayTranRID= p.RowID And pd.wSeqNo = 1				-- first Tran
					Left Join cteAllBPlayTranDtl pde on pde.wBPlayTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
					LEFT JOIN (Select * from dbo.vwOperateGameSite) l ON pd.wGameSite = CAST(l.wCode AS INT)
					LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = p.wAgentCodeIn
					LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.[wPeriodCodeIn] = p. wPeriodCodeIn
					LEFT JOIN dbo.mCompany c ON p.wCompNo = c.wCompNo
				Where (sp.wYear + sp.wMonth) = @pDatePeroid 
				 AND ((p.wCompNo = @pCompNo AND @pCompNo <> 0) OR (@pCompNo = 0 AND c.wLocation = 'macau'))
				 AND (@pLineGrp = ''  OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp))
				   --(@pAgentCodeIn = '' OR @pAgentCodeIn = p.wAgentCodeIn)			
					--And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or  -- O - 未結算, S
					--	 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
					--AND (@pLineGrp = ''  OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-22 R#30577 加上wLineGrp處理
					And p.wStatus = '4'  -- 已結算
					AND sbprn.wBPlayRefNo IS NULL --不包括好E投B數和E城B數
		)
		INSERT INTO #BPlayList
		SELECT t.wBPlayTranRID,t.wRefBPlayNo, t.wAgentCodeIn,SUM(td.wRolling), SUM(td.wWinLoss)
		FROM cteBPlay t
		LEFT JOIN cteAllBPlayTranDtl td on td.wBPlayTranRID  = t.wBPlayTranRID
		Where 
			( --(@pShowType = 'O' And Not ((td.wStatusBPlay  ='4' And td.wStatusPlace ='2') Or td.wStatusBPlay ='9')) Or  -- 未結算
				(td.wStatusBPlay = '11'))  -- 已結算
		GROUP BY  t.wBPlayTranRID,t.wRefBPlayNo, t.wAgentCodeIn

	;WITH cteAllBPlayTranSettle AS (
		SELECT wType, wParticipantName, wCommissionDiffHKD, wCapitalCommission, wRealWinLossHKD, wRealWinLossDiffHKD, wExchangeDiffHKD, 
		wCommRate, wCapitalCashOut, wCapitalTips, wDrinkRate, wCustDrink, wSettleCashOut, wSettleCurrCode, wFxRate, wCapitalRealWinLoss, wSettleRealWinLoss, 
		wSettleCommission, wBPlayAgentCodeIn, wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID, wRefNo FROM dbo.eBPlayTranSettle AS ebpts
		UNION ALL
		SELECT wType, wParticipantName, wCommissionDiffHKD, wCapitalCommission, wRealWinLossHKD, wRealWinLossDiffHKD, wExchangeDiffHKD, 
		wCommRate, wCapitalCashOut, wCapitalTips, wDrinkRate, wCustDrink, wSettleCashOut, wSettleCurrCode, wFxRate, wCapitalRealWinLoss, wSettleRealWinLoss, 
		wSettleCommission, wBPlayAgentCodeIn, wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID, wRefNo FROM arch.vwBPlayTranSettle AS vbpts
	)
	INSERT INTO #sBPlayComm
    SELECT  ROW_NUMBER() OVER(ORDER BY wRefBPlayNo) AS RowNo ,tmp.wBPlayTranRID, tmp.wRefBPlayNo ,tmp.wAgentCodeIn,a1.wAgentCode, a1.wCName, -1 AS wSettleLevel, 
	        tsc.wType, tmp.wRolling AS wTotalRoll, tmp.wWinLoss, tsc.wCapitalCommission AS wTotalComm, tsc.wCommRate,0 AS wTotalDrink
	FROM #BPlayList tmp
	Left Join cteAllBPlayTranSettle tsc ON tsc.wBPlayTranRID  = tmp.wBPlayTranRID AND tsc.wType In ('COMP','OVERSEA')
	LEFT JOIN cteAllBPlayTranSettle tsce ON tsce.wBPlayTranRID = tmp.wBPlayTranRID AND tsce.wType = 'MTHCOMM' and tsce.wBPlayAgentCodeIn = tmp.wAgentCodeIn --原AGENT
	INNER JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = tmp.wAgentCodeIn
	WHERE --tsc.wCapitalCommission > 0 AND tsce.wBPlayAgentCodeIn <> tsc.wBPlayAgentCodeIn  
	    tmp.wWinLoss <> 0 AND tsc.wCommRate > 0
		AND (tsce.wRollTranYearMth = @pDatePeroid OR ISNULL(@pDatePeroid, '') = '')
		AND  a1.wAgentCodeIn IS NOT NULL AND (a1.wStatus='A' OR @pIncludeInactiveAccount='Y')

	--V線戶口 OP#11253, J11J12報表加顯示V線戶口
    --Q線戶口 OP#17950, J11J12報表加入OJ線戶口
	INSERT INTO #sCommBPlay(wDnAgentCodeIn,wAgentCodeIn,wAgentCode,wCName,wSettleLevel,wTotalRoll,wTotalComm,wTotalDrink, wWinLoss,wDataType)
	SELECT
	   tmp.wDnAgentCodeIn,
	   tmp.wAgentCodeIn,
	   tmp.wAgentCode,
	   tmp.wCName,
	   tmp.wSettleLevel,
	   SUM(tmp.wTotalRoll),
	   IIF((SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100), (1.25 / 100) * SUM(tmp.wTotalRoll) - SUM(tmp.wTotalDrink), SUM(tmp.wTotalComm)),  --if > 1.25, set comm + drink / roll = 1.25
	   SUM(tmp.wTotalDrink),
	   0 AS wWinLoss,
	   'B' AS wDataType
    FROM
    (   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.eBPlayTran AS bpt ON bpt.wRefNo= ert.wRefNoBPlay
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = bpt.wAgentCodeIn
	   LEFT JOIN #sBPayCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = ertd.wCurrCode
									AND ccdr.wChipCode = ert.wChipCode
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wLineGrp = 'V'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL
	   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.eBPlayTran AS bpt ON bpt.wRefNo= ert.wRefNoBPlay
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = bpt.wAgentCodeIn
	   LEFT JOIN #sBPayCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = 'HKD'
									AND ccdr.wChipCode = 'HKD'
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wLineGrp = 'V'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL --2018-04-11 加QJ線(股東組是OJ)
	    SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.eBPlayTran AS bpt ON bpt.wRefNo= ert.wRefNoBPlay
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = bpt.wAgentCodeIn
	   LEFT JOIN #sBPayCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = ertd.wCurrCode
									AND ccdr.wChipCode = ert.wChipCode
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wShareGrp = 'OJ'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL
	   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.eBPlayTran AS bpt ON bpt.wRefNo= ert.wRefNoBPlay
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = bpt.wAgentCodeIn
	   LEFT JOIN #sBPayCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = 'HKD'
									AND ccdr.wChipCode = 'HKD'
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wShareGrp = 'OJ'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
    ) AS tmp
    GROUP BY tmp.wDnAgentCodeIn,
		   tmp.wAgentCodeIn,
		   tmp.wAgentCode,
		   tmp.wCName,
		   tmp.wSettleLevel 
    HAVING  ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR (SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100)
END
   
IF @pCompNo!=0 BEGIN  
	;WITH cteAllSettleTranDtl AS (
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	),cteBPlayCommRate AS(
	SELECT bc.RowNo,wCommRate = CASE WHEN (SELECT SUM(wCommRate) FROM #sBPlayComm WHERE wRefBPlayNo = bc.wRefBPlayNo AND RowNo <= bc.RowNo) > 1.25 
					 THEN (CASE WHEN (SELECT SUM(wCommRate) FROM #sBPlayComm WHERE wRefBPlayNo = bc.wRefBPlayNo AND RowNo < bc.RowNo) IS NULL 
								THEN IIF( bc.wCommRate > 1.25, 1.25, bc.wCommRate)
								WHEN (SELECT SUM(wCommRate) FROM #sBPlayComm WHERE wRefBPlayNo = bc.wRefBPlayNo AND RowNo < bc.RowNo) > 1.25 
								THEN 0 
								ELSE 1.25 - (SELECT SUM(wCommRate) FROM #sBPlayComm WHERE wRefBPlayNo = bc.wRefBPlayNo AND RowNo < bc.RowNo)
								END)
					 ELSE bc.wCommRate END
	FROM #sBPlayComm bc
   )  
	SELECT * FROM (
	 SELECT 
		wDnAgentCodeIn, 
		esd.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName,
		ISNULL(CASE WHEN 
					wSettleLevel=0 
				THEN 
					-1 
				ELSE 
					wSettleLevel 
				END,0) AS wSettleLevel ,
		-- 澳門區人仔, 港幣當 1:1
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg ELSE 
	        wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll
	    END) AS wTotalRoll,
		--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
	 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
	 --   END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
				(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
				(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
				/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
				THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
				ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
			ELSE
				(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
				(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
				/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
				THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
				ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
		END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
	        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
	    END) AS wTotalDrink
	    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
		-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
		-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
		 , wWinLoss = 0.0 ,'A' AS wDataType
		FROM 
			cteAllSettleTranDtl AS esd 
		LEFT JOIN 
			mAgent AS ma ON esd.wAgentCodeIn=ma.wAgentCodeIn
	    LEFT JOIN
	    	mCompany c ON esd.wSettleCompNo = c.wCompNo
		WHERE  
				wYearMth=@pDatePeroid
			AND 
				wSettleCompNo=@pCompNo 
			AND 
				wTranType='D' 
			AND 
				((wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
				 wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
			AND (ISNULL(@pLineGrp,'') = '' OR esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
			AND 
				esd.wChipCode <> ''
		    AND 
			    ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
			AND (ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR  (CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
				(IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
				(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
				/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)))
			ELSE
				(IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
					(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
					/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)))
			END) > (1.25 / 100))
		GROUP BY
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			wSettleLevel
		HAVING  
		--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
		--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
		SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0
		UNION
	    SELECT * FROM #sComm AS sc
		UNION 
		SELECT bc.wAgentCodeIn AS wDnAgentCodeIn,bc.wAgentCodeIn,bc.wAgentCode,bc.wCName,wSettleLevel = -1,	
				bc.wTotalRoll, wTotalComm = bc.wWinLoss * bcr.wCommRate / 100,  
				bc.wTotalDrink, bc.wWinLoss,'B' AS wDataType
		FROM #sBPlayComm bc
		INNER JOIN cteBPlayCommRate bcr ON bc.RowNo = bcr.RowNo
		LEFT JOIN (SELECT wRefBPlayNo FROM #sBPlayComm GROUP BY wRefBPlayNo HAVING SUM(wCommRate) > 1.25) maxr ON maxr.wRefBPlayNo = bc.wRefBPlayNo
		WHERE maxr.wRefBPlayNo  IS NOT NULL OR ISNULL(@pOnlyGreaterThanMaxComm,'') = 'N'
		UNION 
		SELECT * FROM #sCommBPlay
				) AS rtn
		ORDER BY 
			wDnAgentCodeIn, 
			wSettleLevel
END
ELSE BEGIN
	;WITH cteAllSettleTranDtl AS (
		SELECT RowID, wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wCurrCode, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT RowID, wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wCurrCode, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	), cteTotalSettleTranDtl AS (
		SELECT * 
		FROM cteAllSettleTranDtl
	),cteBPlayCommRate AS(
	SELECT bc.RowNo,wCommRate = CASE WHEN (SELECT SUM(wCommRate) FROM #sBPlayComm WHERE wRefBPlayNo = bc.wRefBPlayNo AND RowNo <= bc.RowNo) > 1.25 
					 THEN (CASE WHEN (SELECT SUM(wCommRate) FROM #sBPlayComm WHERE wRefBPlayNo = bc.wRefBPlayNo AND RowNo < bc.RowNo) IS NULL 
								THEN IIF( bc.wCommRate > 1.25, 1.25, bc.wCommRate)
								WHEN (SELECT SUM(wCommRate) FROM #sBPlayComm WHERE wRefBPlayNo = bc.wRefBPlayNo AND RowNo < bc.RowNo) > 1.25 
								THEN 0 
								ELSE 1.25 - (SELECT SUM(wCommRate) FROM #sBPlayComm WHERE wRefBPlayNo = bc.wRefBPlayNo AND RowNo < bc.RowNo)
								END)
					 ELSE bc.wCommRate END
	FROM #sBPlayComm bc
   )  
	SELECT * FROM (
	 SELECT 
		wDnAgentCodeIn, 
		esd.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName,
		ISNULL(CASE WHEN 
					wSettleLevel=0 
				THEN 
					-1 
				ELSE 
					wSettleLevel 
				END,0) AS wSettleLevel ,
		-- 澳門區人仔, 港幣當 1:1
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg ELSE 
	        wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll
	    END) AS wTotalRoll,
		--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
	 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
	 --   END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
			(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
				(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
				/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
				THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
				ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
		ELSE
			(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
				(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
				/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
				THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
				ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
		END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
	        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
	    END) AS wTotalDrink
	    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
		-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
		-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
		, wWinLoss = 0.0, 'A' AS wDataType
		FROM 
			cteAllSettleTranDtl AS esd 
	    INNER JOIN
	    	mCompany c ON esd.wSettleCompNo = c.wCompNo
		LEFT JOIN 
			mAgent AS ma ON esd.wAgentCodeIn=ma.wAgentCodeIn
		WHERE  
			wYearMth=@pDatePeroid
		AND 
			wTranType='D' 
	    AND
	    	-- 報表只用於澳門
	    	c.wLocation = 'macau'
		AND (ISNULL(@pLineGrp,'') = '' OR  esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
		AND
			esd.wChipCode <> ''
	    AND 
			ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
		AND (ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR  (CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
				(IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
					(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
					/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)))
			ELSE
				(IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
					(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
					/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)))
			END) > (1.25 / 100))
		GROUP BY
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			wSettleLevel 
		HAVING  
		--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
		--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
		SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0
		UNION
	    SELECT * FROM #sComm AS sc
		UNION 
		SELECT bc.wAgentCodeIn AS wDnAgentCodeIn,bc.wAgentCodeIn,bc.wAgentCode,bc.wCName,wSettleLevel = -1,	
				bc.wTotalRoll, wTotalComm = bc.wWinLoss * bcr.wCommRate / 100,  
				bc.wTotalDrink, bc.wWinLoss,'B' AS wDataType
		FROM #sBPlayComm bc
		INNER JOIN cteBPlayCommRate bcr ON bc.RowNo = bcr.RowNo
		LEFT JOIN (SELECT wRefBPlayNo FROM #sBPlayComm GROUP BY wRefBPlayNo HAVING SUM(wCommRate) > 1.25) maxr ON maxr.wRefBPlayNo = bc.wRefBPlayNo
		WHERE maxr.wRefBPlayNo  IS NOT NULL OR ISNULL(@pOnlyGreaterThanMaxComm,'') = 'N'
		UNION 
		SELECT * FROM #sCommBPlay
	    ) AS rtn
		ORDER BY 
			wDnAgentCodeIn, wDataType,
			wSettleLevel
END

END

IF OBJECT_ID('tempdb..#sComm') IS NOT NULL
  DROP TABLE #sComm 
IF OBJECT_ID('tempdb..#sCommDrinkRate') IS NOT NULL
  DROP TABLE #sCommDrinkRate 
IF OBJECT_ID('tempdb..#sSpecialBPlayRefNo') IS NOT NULL
  DROP TABLE #sSpecialBPlayRefNo 
IF OBJECT_ID('tempdb..#BPlayList') IS NOT NULL
  DROP TABLE #BPlayList
IF OBJECT_ID('tempdb..#sBPlayComm') IS NOT NULL
  DROP TABLE #sBPlayComm
IF OBJECT_ID('tempdb..#sBPayCommDrinkRate') IS NOT NULL
  DROP TABLE #sBPayCommDrinkRate
IF OBJECT_ID('tempdb..#sCommBPlay') IS NOT NULL
  DROP TABLE #sCommBPlay



	SET NOCOUNT ON;
	 --for dbml
   /* Declare @sResult table(
        wDnAgentCodeIn VarChar(14),
        wAgentCodeIn VarChar(14),
		wAgentCode NVarChar(20),
		wCName NVarChar(50),
		wSettleLevel Int Not Null,
		wTotalRoll Decimal(38,4),
		wTotalComm Decimal(38,4),
		wTotalDrink Decimal(38,4)
	);
	  Select * from @sResult --*/
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pDatePeroid, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pDatePeroid, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)


--V線戶口 OP#11253, J11J12報表加顯示V線戶口
--Q線戶口 OP#17950,  J11J12報表加入OJ線戶口 2018-04-11 
BEGIN

    CREATE TABLE #sComm (
	   [wDnAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	VARCHAR(14),
	   [wAgentCode]	NVARCHAR(20),
	   [wCName]		NVARCHAR(50),
	   [wSettleLevel]	INT,
	   [wTotalRoll]	DECIMAL(18, 4),
	   [wTotalComm]	DECIMAL(18, 4),
	   [wTotalDrink]	DECIMAL(18, 4)
    );

    SELECT
	   esis.wCompNo,
	   esis.wChipCode,
	   CAST(esis.wCommRate10 / 10000 AS DECIMAL(18, 4)) AS wCommRate,
	   CAST(esis.wDrinkRate10 / 10000 AS DECIMAL(18, 4)) AS wDrinkRate,
	   esis.wCurrCode,
	   ISNULL(esis.wPlayType, '') AS wPlayType,
	   esis.wCageCodeIn
    INTO #sCommDrinkRate
    FROM dbo.eSettleItemSet esis
    WHERE esis.wType = 'D'
		AND esis.wExpireYearMth = ''
		AND esis.wLineGrp = ''
		AND esis.wRollTypeCode = 'C';

    INSERT INTO #sComm (	  wDnAgentCodeIn,
					  wAgentCodeIn,
					  wAgentCode,
					  wCName,
					  wSettleLevel,
					  wTotalRoll,
					  wTotalComm,
					  wTotalDrink
				   )
    SELECT
	   tmp.wDnAgentCodeIn,
	   tmp.wAgentCodeIn,
	   tmp.wAgentCode,
	   tmp.wCName,
	   tmp.wSettleLevel,
	   SUM(tmp.wTotalRoll),
	   IIF((SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100), (1.25 / 100) * SUM(tmp.wTotalRoll) - SUM(tmp.wTotalDrink), SUM(tmp.wTotalComm)),  --if > 1.25, set comm + drink / roll = 1.25
	   SUM(tmp.wTotalDrink)
    FROM
    (   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = ertd.wCurrCode
									AND ccdr.wChipCode = ert.wChipCode
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wLineGrp = 'V'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL
	   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = 'HKD'
									AND ccdr.wChipCode = 'HKD'
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wLineGrp = 'V'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL --2018-04-11 加QJ線(股東組是OJ)
	    SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = ertd.wCurrCode
									AND ccdr.wChipCode = ert.wChipCode
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wShareGrp = 'OJ'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0
	   UNION ALL
	   SELECT
		  ertd.wAgentCodeIn AS wDnAgentCodeIn,
		  ertd.wAgentCodeIn,
		  ma.wAgentCode,
		  ma.wCName,
		  -1 AS wSettleLevel,
		  SUM(ertd.wRolling) AS wTotalRoll,
		  SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
		  SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
	   FROM dbo.eRollTranDtl AS ertd
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
	   INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
	   LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
									AND ccdr.wCompNo = ertd.wCompNo
									AND ccdr.wCurrCode = 'HKD'
									AND ccdr.wChipCode = 'HKD'
									AND ccdr.wPlayType = ert.wPlayType
	   LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
	   WHERE ma.wShareGrp = 'OJ'
		    AND ertd.wYear + ertd.wMonth = @pDatePeroid
		    AND (	  @pCompNo = 0
				  OR @pCompNo = ertd.wCompNo
			   )
		    AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
	   GROUP BY ertd.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wCName
	   HAVING SUM(ertd.wRolling) > 0

	   --End2018-04-11 加QJ線
    ) AS tmp
    GROUP BY tmp.wDnAgentCodeIn,
		   tmp.wAgentCodeIn,
		   tmp.wAgentCode,
		   tmp.wCName,
		   tmp.wSettleLevel;    

END;
   
IF @pCompNo!=0 BEGIN  
	;WITH cteAllSettleTranDtl AS (
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	)  
	SELECT * FROM (
	 SELECT 
		wDnAgentCodeIn, 
		esd.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName,
		ISNULL(CASE WHEN 
					wSettleLevel=0 
				THEN 
					-1 
				ELSE 
					wSettleLevel 
				END,0) AS wSettleLevel ,
		-- 澳門區人仔, 港幣當 1:1
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg ELSE 
	        wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll
	    END) AS wTotalRoll,
		--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
	 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
	 --   END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
				(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
				(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
				/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
				THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
				ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
			ELSE
				(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
				(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
				/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
				THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
				ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
		END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
	        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
	    END) AS wTotalDrink
	    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
		-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
		-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
		
		FROM 
			cteAllSettleTranDtl AS esd 
		LEFT JOIN 
			mAgent AS ma ON esd.wAgentCodeIn=ma.wAgentCodeIn
	    LEFT JOIN
	    	mCompany c ON esd.wSettleCompNo = c.wCompNo
		WHERE  
				wYearMth=@pDatePeroid
			AND 
				wSettleCompNo=@pCompNo 
			AND 
				wTranType='D' 
			AND 
				((wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
				 wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
			AND (ISNULL(@pLineGrp,'') = '' OR esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
			AND 
				esd.wChipCode <> ''
		    AND 
			    ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
		GROUP BY
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			wSettleLevel
		HAVING  
		--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
		--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
		SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0
		UNION
	    SELECT * FROM #sComm AS sc
	    ) AS rtn
		ORDER BY 
			wDnAgentCodeIn, 
			wSettleLevel
END
ELSE BEGIN
	;WITH cteAllSettleTranDtl AS (
		SELECT RowID, wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wCurrCode, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT RowID, wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
		wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
		wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
		wI_Drink,wS_Drink, wCurrCode, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	), cteTotalSettleTranDtl AS (
		SELECT * 
		FROM cteAllSettleTranDtl
	)
	SELECT * FROM (
	 SELECT 
		wDnAgentCodeIn, 
		esd.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName,
		ISNULL(CASE WHEN 
					wSettleLevel=0 
				THEN 
					-1 
				ELSE 
					wSettleLevel 
				END,0) AS wSettleLevel ,
		-- 澳門區人仔, 港幣當 1:1
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg ELSE 
	        wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll
	    END) AS wTotalRoll,
		--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
	 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
	 --   END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
			(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
				(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
				/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
				THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
				ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
		ELSE
			(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
				(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
				/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
				THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
				ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
		END) AS wTotalComm,
		SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    	ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
	        wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
	    END) AS wTotalDrink
	    -- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
		-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
		-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
		
		FROM 
			cteAllSettleTranDtl AS esd 
	    INNER JOIN
	    	mCompany c ON esd.wSettleCompNo = c.wCompNo
		LEFT JOIN 
			mAgent AS ma ON esd.wAgentCodeIn=ma.wAgentCodeIn
		WHERE  
			wYearMth=@pDatePeroid
		AND 
			wTranType='D' 
	    AND
	    	-- 報表只用於澳門
	    	c.wLocation = 'macau'
		AND (ISNULL(@pLineGrp,'') = '' OR  esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
		AND
			esd.wChipCode <> ''
	    AND 
			ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
		GROUP BY
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			wSettleLevel 
		HAVING  
		--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
		--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
		SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0
		UNION
	    SELECT * FROM #sComm AS sc
	    ) AS rtn
		ORDER BY 
			wDnAgentCodeIn, 
			wSettleLevel
END



END

DROP TABLE #sComm;
DROP TABLE #sCommDrinkRate;


GO
