SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSIOUDailyComp]
(
	@pDate DATE,
	@pAssetRefIOU NVARCHAR(max),
	@pAssetAgent NVARCHAR(max)
)
AS
--DECLARE 	@pDate DATE = '2019-10-10',
--	@pAssetRefIOU NVARCHAR(max) = '[{"RefNo":"97798"},{"RefNo":"a06331"},{"RefNo":"A142980"},{"RefNo":"A33164"}]'
BEGIN
	SET NOCOUNT ON;
	SET @pDate = DATEADD(DAY,-1,@pDate)
	DECLARE @sDailyStart DATETIME2(7), @sDailyEnd DATETIME2(7)
	DECLARE @sMonthlyStart DATETIME2(7), @sMonthlyEnd DATETIME2(7)
	DECLARE @sYearStart DATETIME2(7), @sYearEnd DATETIME2(7)
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()

	SET @sYearStart = CAST(CAST(YEAR(@pDate) AS VARCHAR(4)) +'-01-01' AS datetime2(7))
	SET @sYearEnd = CAST(CAST(YEAR(@pDate) AS VARCHAR(4)) +'-12-31 23:59:59' AS datetime2(7))
	SET @sMonthlyStart = CAST(CAST(YEAR(@pDate) AS VARCHAR(4)) +'-'+CAST(MONTH(@pDate) AS VARCHAR(2)) + '-01' AS datetime2(7))
	SET @sMonthlyEnd = DATEADD(SECOND,-1,(DATEADD(MONTH,1,CAST(CAST(YEAR(@pDate) AS VARCHAR(4)) +'-'+CAST(MONTH(@pDate) AS VARCHAR(2))  + '-01' AS datetime2(7)))))
	SET @sDailyStart = CAST(CAST(@pDate AS DATE) AS DATETIME2(7))
	SET @sDailyEnd =  DATEADD(SECOND,-1,(DATEADD(DAY,1,CAST(CAST(@pDate AS DATE) AS DATETIME2(7)))))

	--集團博彩借貸情報:
	DECLARE @sIOUDailySettleAmtHKD NUMERIC(22,4),				--本日回過期M:       萬          　(借貸單還款日期-貸款日期-限期)
			@sIOUDailyNewOverdueAmtHKD NUMERIC(22,4),			--本日新增過期M:     萬          　(借貸單過期天數等於1天)
			@sIOUYearNewOverdueAmtHKD NUMERIC(22,4),			--本年過期M總額:     萬          　(借貸單罰息日期為本年度即2020年
			@sIOUTotalOverdueAmtHKD NUMERIC(22,4),				--過期Ｍ總額:        萬 比例 %    (借貸單過期天數大於等於1天) *要扣系統凍結數+個人借貸  ####以下項目手動調整 (存咭凍結, 公司不收, 娛樂埸額)
			@sIOUTotalNonOverdueAmtHKD NUMERIC(22,4),			--正常Ｍ總額:        萬 比例 %    (借貸單過期天數小於等於0天  *要扣個人借貸
			@sIOUTotalYearSettleAmtHKD NUMERIC(22,4)			--本年累計收回過期M: 萬          　(借貸單還款日期為本年度即2020年)

	--現金借貸情報:
	DECLARE @sCHMonthlyPenaltyReturnAmtHKD NUMERIC(22,4),		--本月現金利息收入:  萬             (個人借貸單本月總回息金額)
			@sCHMonthlySettleAmtHKD	NUMERIC(22,4),				--本月收回本金:      萬             (個人借貸單本月回本金總金額)
			@sCHMonthlyNonSettlePenaltyAmtHKD NUMERIC(22,4),	--本月未收利息金額:  萬  還息不達標  (個人借貸單本月未收回的過期利息)
			@sCHYearPenaltyReturnAmtHKD NUMERIC(22,4),			--本年累計利息收入:  萬             (個人借貸單本年總回息金額)
			@sCHYearSettleAmtHKD NUMERIC(22,4),					--本年累計本金收回:  萬             (個人借貸單本年回本金總金額)
			@sCHTotalTotalOutstandingAmtHKD NUMERIC(22,4)		--現金借貸總額：     萬             (全集團個人借貸單未回總金額)
		
	--資產借貸情報:
	DECLARE @sASMonthlyPenaltyReturnAmtHKD NUMERIC(22,4),		--本月資產利息收入:  萬          　(資產系統所有項目本月總回息金額)
			@sASMonthlySettleAmtHKD	NUMERIC(22,4),				--本月資產回收金額:  萬          　(全集團資產借貸單本月回M單總金額+資產系統借貸記錄所有項目本月回數金總金額)
			@sASMonthlyNonSettlePenaltyAmtHKD NUMERIC(22,4),	--本月未收利息金額:  萬          　有方案到期冇還或不達標 (資產系統所有項目本月或之前應收未收回的過期利息)  
			@sASYearPenaltyReturnAmtHKD NUMERIC(22,4),			--本年累計利息收入:  萬          　(資產系統所有項目本年總回息金額)
			@sASYearSettleAmtHKD NUMERIC(22,4),					--本年累計資產收回:  萬          　(全集團資產借貸單本年回M單總金額+資產系統借貸記錄所有項目本年回本金總金額)
			@sASTotalTotalOutstandingAmtHKD NUMERIC(22,4)		--資產借貸總額:    　萬          　(全集團資產借貸單+資產系統中的借貸記錄-已回本的記錄)

	--SELECT --集團博彩借貸情報:
	--	ISNULL(@sIOUDailySettleAmtHKD,0) AS IOUDailySettleAmtHKD, 
	--	ISNULL(@sIOUDailyNewOverdueAmtHKD,0) AS IOUDailyNewOverdueAmtHKD,
	--	ISNULL(@sIOUYearNewOverdueAmtHKD,0) AS IOUYearNewOverdueAmtHKD,
	--	ISNULL(@sIOUTotalOverdueAmtHKD,0) AS IOUTotalOverdueAmtHKD,
	--	ISNULL(@sIOUTotalNonOverdueAmtHKD,0) AS IOUTotalNonOverdueAmtHKD,
	--	ISNULL(@sIOUTotalYearSettleAmtHKD,0) AS IOUTotalYearSettleAmtHKD,
	--	--現金借貸情報:
	--	ISNULL(@sCHMonthlyPenaltyReturnAmtHKD,0) AS CHMonthlyPenaltyReturnAmtHKD,
	--	ISNULL(@sCHMonthlySettleAmtHKD,0) AS CHMonthlySettleAmtHKD,
	--	ISNULL(@sCHMonthlyNonSettlePenaltyAmtHKD,0) AS CHMonthlyNonSettlePenaltyAmtHKD,
	--	ISNULL(@sCHYearPenaltyReturnAmtHKD,0) AS CHYearPenaltyReturnAmtHKD,
	--	ISNULL(@sCHYearSettleAmtHKD,0) AS CHYearSettleAmtHKD,
	--	ISNULL(@sCHTotalTotalOutstandingAmtHKD,0) AS CHTotalTotalOutstandingAmtHKD,
		
	----資產借貸情報:
	--	ISNULL(@sASMonthlyPenaltyReturnAmtHKD,0) AS ASMonthlyPenaltyReturnAmtHKD,
	--	ISNULL(@sASMonthlySettleAmtHKD,0) AS ASMonthlySettleAmtHKD,
	--	ISNULL(@sASMonthlyNonSettlePenaltyAmtHKD,0) AS ASMonthlyNonSettlePenaltyAmtHKD, 
	--	ISNULL(@sASYearPenaltyReturnAmtHKD,0) AS ASYearPenaltyReturnAmtHKD,
	--	ISNULL(@sASYearSettleAmtHKD,0) AS ASYearSettleAmtHKD,
	--	ISNULL(@sASTotalTotalOutstandingAmtHKD,0) AS ASTotalTotalOutstandingAmtHKD

	--	RETURN

	CREATE TABLE #tmpAssetRefIOU(
			RefNo VARCHAR(15)
	)

	INSERT INTO #tmpAssetRefIOU(
			RefNo
	)
	SELECT 
		RefNo
	FROM OPENJSON(@pAssetRefIOU) 
	WITH (			 	  
		RefNo VARCHAR(15) '$.RefNo'			
	);

	CREATE TABLE #tmpAssetRefAgent(
			AgentCodeIn VARCHAR(14)
	)

	INSERT INTO #tmpAssetRefAgent(
			AgentCodeIn
	)
	SELECT 
		AgentCodeIn
	FROM OPENJSON(@pAssetAgent) 
	WITH (			 	  
		AgentCodeIn VARCHAR(14) '$.AgentCodeIn'			
	);

	INSERT INTO #tmpAssetRefIOU
	(
	    RefNo
	)
	SELECT eit.wRefNo
	FROM #tmpAssetRefAgent AS tara
	INNER JOIN dbo.eIOUTran AS eit ON tara.AgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O' AND eit.wIOUType = 'CH'
	GROUP BY eit.wRefNo 

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())
	--集團博彩借貸情報
	;WITH cteIOUReturn AS (
		SELECT wYearSettle_IOU_AmtHKD = SUM((CASE WHEN eitOrg.wIOUType <> 'CH' AND DATEADD(DAY,eitOrg.wCreditDay,ISNULL(eitOrg.wCheckOutDateTime,eitOrg.wCurDateTime)) < eit.wCurDateTime THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			wYearSettle_CH_AmtHKD = SUM((CASE WHEN eitOrg.wIOUType = 'CH' THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			wDaySettle_IOU_AmtHKD = SUM((CASE WHEN eit.wCurDateTime BETWEEN @sDailyStart AND @sDailyEnd AND eitOrg.wIOUType <> 'CH' AND DATEADD(DAY,eitOrg.wCreditDay,ISNULL(eitOrg.wCheckOutDateTime,eitOrg.wCurDateTime)) < eit.wCurDateTime THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			wMonthSettle_IOU_AmtHKD = SUM((CASE WHEN eit.wCurDateTime BETWEEN @sMonthlyStart AND @sMonthlyEnd AND eitOrg.wIOUType <> 'CH' AND DATEADD(DAY,eitOrg.wCreditDay,ISNULL(eitOrg.wCheckOutDateTime,eitOrg.wCurDateTime)) < eit.wCurDateTime THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			wMonthSettle_CH_AmtHKD = SUM((CASE WHEN eit.wCurDateTime BETWEEN @sMonthlyStart AND @sMonthlyEnd AND eitOrg.wIOUType = 'CH' THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			eitOrg.wAgentCodeIn, eitOrg.wRefNo, eitOrg.RowID AS wOrgRowID, eitOrg.wIOUType, eitOrg.wRollSource, eitOrg.wCurrCode
		FROM dbo.eIOUTran AS eit
		INNER JOIN dbo.eIOUTran AS eitOrg ON eitOrg.wRefNo = eit.wRefNo AND RIGHT(eitOrg.wTranType, 1) = 'O' AND DATEADD(DAY,eitOrg.wCreditDay,eitOrg.wCheckOutDateTime) < dbo.fnUTC8Now()
			--AND eitOrg.wRollSource NOT IN ('HOLD_COMM','HOLD_STORE')
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = eit.wAgentCodeIn AND (ma.wLineGrp NOT IN ('F','S','V') AND ma.wShareGrp NOT IN ('JZU','OZU','OW',N'舊01NB'))
		LEFT JOIN #sCurrRate scr ON eitOrg.wCurrCode = scr.wToCurrCode
		WHERE RIGHT(eit.wTranType,1) = 'R' AND eit.wCurDateTime BETWEEN @sYearStart AND @sYearEnd
		GROUP BY eitOrg.wAgentCodeIn, eitOrg.wRefNo, eitOrg.RowID, eitOrg.wIOUType, eitOrg.wRollSource, eitOrg.wCurrCode
		UNION ALL
        SELECT wYearSettle_IOU_AmtHKD = SUM((CASE WHEN eitOrg.wIOUType <> 'CH' AND DATEADD(DAY,eit.wCreditDay,ISNULL(eitOrg.wCheckOutDateTime,eitOrg.wCurDateTime)) < eit.wCurDateTime THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			wYearSettle_CH_AmtHKD = SUM((CASE WHEN eitOrg.wIOUType = 'CH' THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			wDaySettle_IOU_AmtHKD = SUM((CASE WHEN eit.wCurDateTime BETWEEN @sDailyStart AND @sDailyEnd AND eitOrg.wIOUType <> 'CH' AND DATEADD(DAY,eitOrg.wCreditDay,ISNULL(eitOrg.wCheckOutDateTime,eitOrg.wCurDateTime)) < eit.wCurDateTime THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			wMonthSettle_IOU_AmtHKD = SUM((CASE WHEN eit.wCurDateTime BETWEEN @sMonthlyStart AND @sMonthlyEnd AND eitOrg.wIOUType <> 'CH' AND DATEADD(DAY,eitOrg.wCreditDay,ISNULL(eitOrg.wCheckOutDateTime,eitOrg.wCurDateTime)) < eit.wCurDateTime THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			wMonthSettle_CH_AmtHKD = SUM((CASE WHEN eit.wCurDateTime BETWEEN @sMonthlyStart AND @sMonthlyEnd AND eitOrg.wIOUType = 'CH' THEN 1 ELSE 0 END) * (eit.wAmount * (CASE WHEN ISNULL(eitOrg.wRateType,'D')='D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eitOrg.wFxRate END))),
			eitOrg.wAgentCodeIn, eitOrg.wRefNo, eitOrg.RowID AS wOrgRowID, eitOrg.wIOUType, eitOrg.wRollSource, eitOrg.wCurrCode
		FROM dbo.eSpecialIOUTran AS eit
		INNER JOIN dbo.eSpecialIOUTran AS eitOrg ON eitOrg.wRefNo = eit.wRefNo AND RIGHT(eitOrg.wTranType, 1) = 'O' AND DATEADD(DAY,eitOrg.wCreditDay,ISNULL(eitOrg.wCheckOutDateTime,eitOrg.wCurDateTime)) < dbo.fnUTC8Now()
			--AND eitOrg.wRollSource NOT IN ('HOLD_COMM','HOLD_STORE')
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = eit.wAgentCodeIn AND (ma.wLineGrp NOT IN ('F','S','V') AND ma.wShareGrp NOT IN ('JZU','OZU','OW',N'舊01NB'))
		LEFT JOIN #sCurrRate scr ON eitOrg.wCurrCode = scr.wToCurrCode
		WHERE RIGHT(eit.wTranType,1) = 'R' AND eit.wCurDateTime BETWEEN @sYearStart AND @sYearEnd AND eit.wAmount > 0 
		GROUP BY eitOrg.wAgentCodeIn, eitOrg.wRefNo, eitOrg.RowID, eitOrg.wIOUType, eitOrg.wRollSource, eitOrg.wCurrCode
	)
	SELECT IIF(wYearSettle_IOU_AmtHKD < 0 ,0,wYearSettle_IOU_AmtHKD) AS wYearSettle_IOU_AmtHKD, wYearSettle_CH_AmtHKD, wDaySettle_IOU_AmtHKD, wMonthSettle_IOU_AmtHKD, wMonthSettle_CH_AmtHKD, wAgentCodeIn, wRefNo, wOrgRowID, wIOUType, wRollSource, wCurrCode
	INTO #tmpIOUReturn
	FROM cteIOUReturn

	SELECT wOutstanding_OD_AmtHKD = SUM((CASE WHEN mai.wOverdue = 'Y' AND mai.wMType <> 'CH' THEN 1 ELSE 0 END * (mai.wOutstanding * CASE WHEN ISNULL(mai.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE mai.wFxRate END))),
		wOutstanding_Non_AmtHKD = SUM((CASE WHEN mai.wOverdue <> 'Y' AND mai.wMType <> 'CH' THEN 1 ELSE 0 END * (mai.wOutstanding * CASE WHEN ISNULL(mai.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE mai.wFxRate END))),
		wOutstanding_CH_AmtHKD = SUM((CASE WHEN mai.wMType = 'CH' THEN 1 ELSE 0 END * (mai.wOutstanding * CASE WHEN ISNULL(mai.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE mai.wFxRate END))),
		wDayOutstanding_OD_AmtHKD = SUM((CASE WHEN mai.wOverdue = 'Y' AND mai.wMType <> 'CH' AND DATEADD(DAY,mai.wCreditDay,mai.wCheckOutDateTime) BETWEEN @sDailyStart AND @sDailyEnd THEN 1 ELSE 0 END * (mai.wOutstanding * CASE WHEN ISNULL(mai.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE mai.wFxRate END))),
		wYearOutstanding_OD_AmtHKD = (SUM(CASE WHEN mai.wOverdue = 'Y' AND mai.wMType <> 'CH' AND DATEADD(DAY,mai.wCreditDay,ISNULL(mai.wCheckOutDateTime,mai.wCurDateTime)) BETWEEN @sYearStart AND @sYearEnd THEN 1 ELSE 0 END * (mai.wOutstanding * CASE WHEN ISNULL(mai.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE mai.wFxRate END))),
		mai.wAgentCodeIn, mai.wRefNo, mai.wRefRID, mai.wMType, mai.wRollSource, mai.wCompNo, ISNULL(mai.wCheckOutDateTime,mai.wCurDateTime) AS wIOUStartDate, mai.wCurrCode
	INTO #tmpOutstandingIOU
	FROM dbo.mAgentIOU AS mai 
	INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = mai.wAgentCodeIn --AND ma.wLineGrp NOT IN ()
	LEFT JOIN #sCurrRate scr ON mai.wCurrCode = scr.wToCurrCode
	GROUP BY mai.wAgentCodeIn, mai.wRefNo, mai.wRefRID, mai.wMType, mai.wRollSource,mai.wCompNo, ISNULL(mai.wCheckOutDateTime,mai.wCurDateTime) , mai.wCurrCode

	SELECT ectfd.wIOURefNo, mai.wAgentCodeIn, SUM(ectfd.wFreezeAmt - ectfd.wSettleAmt) AS wFreezeAmt, 
		SUM((ectfd.wFreezeAmt - ectfd.wSettleAmt) * (CASE WHEN ISNULL(mai.wRateType, 'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE mai.wFxRate END)) AS wFreezeAmtHKD
	INTO #tmpFreezeIOU
	FROM dbo.eCapitalTranFreezeDtl AS ectfd 
	LEFT JOIN dbo.mAgentIOU AS mai ON mai.wRefNo = ectfd.wIOURefNo AND mai.wAgentCodeIn = ectfd.wIOUAgentCodeIn
	LEFT JOIN #sCurrRate scr ON mai.wCurrCode = scr.wToCurrCode
	WHERE ectfd.wEndDate IS NULL
	GROUP BY ectfd.wIOURefNo, mai.wAgentCodeIn,mai.wRateType,scr.wFxRate, mai.wFxRate

	SELECT eit.wRefNo, eit.RowID, SUM(eip.wCurPenalty) AS wCurPenalty, SUM(eip.wTotSettleAmt) AS wTotSettleAmt, eit.wCurrCode, 
		(CASE WHEN ISNULL(eit.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eit.wFxRate END) AS wFxRate
	INTO #tmpOutstandingIOUPenalty
	FROM dbo.eIOUTran AS eit
	INNER JOIN dbo.eIOUPenalty AS eip ON eip.wIOURid = eit.RowID AND eip.wRefNo = eit.wRefNo AND eip.wActionType <> 'ADJ' AND eip.wYearMth = FORMAT(@pDate, 'yyyyMM')
	LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
	WHERE eit.wIOUType = 'CH' AND RIGHT(eit.wTranType,1) = 'O'
	GROUP BY eit.wRefNo, eit.RowID, eit.wCurrCode, eit.wRateType,eit.wFxRate, scr.wFxRate

	SELECT eit.wRefNo, eit.RowID, 
		wMonthSettlePenaltyAmtHKD = SUM((CASE WHEN eip.wCurDateTime BETWEEN @sMonthlyStart AND @sMonthlyEnd THEN 1 ELSE 0 END) * (CASE WHEN ISNULL(eit.wRateType, 'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eit.wFxRate END) * eip.wOutAmt),
		wYearSettlePenaltyAmtHKD = SUM((CASE WHEN ISNULL(eit.wRateType, 'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE eit.wFxRate END) * eip.wOutAmt)
	INTO #tmpIOUPenaltyReturn
	FROM dbo.eIOUPenalty AS eip
	INNER JOIN dbo.eIOUTran AS eit ON eip.wIOURid = eit.RowID AND eip.wRefNo = eit.wRefNo AND eit.wIOUType = 'CH'
	LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
	WHERE eip.wCurDateTime BETWEEN @sYearStart AND @sYearEnd AND eip.wActionType = 'ADJ'
	GROUP BY eit.wRefNo, eit.RowID

	SELECT ite.RefNo, ite.AgentCodeIn,
		SUM(ite.Amount * (CASE WHEN ISNULL(mai.wRateType,'D') = 'D' THEN 1/ISNULL(scr.wFxRate,1) ELSE mai.wFxRate END)) AS wAmountHKD
	INTO #tmpIOUTranExclude
	FROM SUNERP.dbo.IOUTranExclude AS ite
	INNER JOIN dbo.mAgentIOU AS mai ON mai.wRefNo = ite.RefNo AND mai.wAgentCodeIn = ite.AgentCodeIn
	LEFT JOIN #sCurrRate scr ON mai.wCurrCode = scr.wToCurrCode
	GROUP BY ite.RefNo, ite.AgentCodeIn
	
	--SELECT * FROM #tmpIOUReturn AS tir
	--SELECT * FROM #tmpOutstandingIOU AS toi
	--SELECT * FROM #tmpFreezeIOU AS tfi
	--SELECT * FROM #tmpOutstandingIOUPenalty AS toip
	--SELECT * FROM #tmpIOUPenaltyReturn AS tipr

	SELECT @sIOUDailySettleAmtHKD = SUM(tir.wDaySettle_IOU_AmtHKD),
		@sIOUTotalYearSettleAmtHKD = SUM(tir.wYearSettle_IOU_AmtHKD),
		@sCHMonthlySettleAmtHKD = SUM(CASE WHEN tari.RefNo IS NULL THEN tir.wMonthSettle_CH_AmtHKD ELSE 0 END),
		@sCHYearSettleAmtHKD = SUM(CASE WHEN tari.RefNo IS NULL THEN tir.wYearSettle_CH_AmtHKD ELSE 0 END),
		@sASMonthlySettleAmtHKD = SUM(CASE WHEN tari.RefNo IS NOT NULL THEN tir.wMonthSettle_CH_AmtHKD ELSE 0 END),
		@sASYearSettleAmtHKD = SUM(CASE WHEN tari.RefNo IS NOT NULL THEN tir.wYearSettle_CH_AmtHKD ELSE 0 END)
	FROM #tmpIOUReturn AS tir 
	LEFT JOIN #tmpAssetRefIOU AS tari ON tari.RefNo = tir.wRefNo

	;WITH cteFreeze AS (
		SELECT tfi.wIOURefNo, SUM(wFreezeAmtHKD) AS wFreezeAmtHKD FROM #tmpFreezeIOU tfi GROUP BY tfi.wIOURefNo
	),cteExclude AS (
		SELECT tite.RefNo, SUM(tite.wAmountHKD) AS wAmountHKD FROM #tmpIOUTranExclude AS tite GROUP BY tite.RefNo
	)
	SELECT 
		@sIOUDailyNewOverdueAmtHKD = SUM(CASE WHEN toi.wDayOutstanding_OD_AmtHKD - ISNULL(tfi.wFreezeAmtHKD,0) - ISNULL(ite.wAmountHKD,0) <= 0 THEN 0 ELSE toi.wDayOutstanding_OD_AmtHKD - ISNULL(tfi.wFreezeAmtHKD,0) - ISNULL(ite.wAmountHKD,0) END),
 		@sIOUYearNewOverdueAmtHKD = SUM(CASE WHEN toi.wYearOutstanding_OD_AmtHKD - ISNULL(tfi.wFreezeAmtHKD,0) - ISNULL(ite.wAmountHKD,0) <= 0 THEN 0 ELSE toi.wYearOutstanding_OD_AmtHKD - ISNULL(tfi.wFreezeAmtHKD,0) - ISNULL(ite.wAmountHKD,0) END),
		@sIOUTotalOverdueAmtHKD = SUM(CASE WHEN toi.wOutstanding_OD_AmtHKD - ISNULL(tfi.wFreezeAmtHKD,0) - ISNULL(ite.wAmountHKD,0) <= 0 THEN 0 ELSE toi.wOutstanding_OD_AmtHKD - ISNULL(tfi.wFreezeAmtHKD,0) - ISNULL(ite.wAmountHKD,0) END),
		@sIOUTotalNonOverdueAmtHKD = SUM(CASE WHEN toi.wOutstanding_Non_AmtHKD - ISNULL(tfi.wFreezeAmtHKD,0) - ISNULL(ite.wAmountHKD,0) <= 0 THEN 0 ELSE toi.wOutstanding_Non_AmtHKD - ISNULL(tfi.wFreezeAmtHKD,0) - ISNULL(ite.wAmountHKD,0) END),
		@sCHTotalTotalOutstandingAmtHKD = SUM(CASE WHEN tari.RefNo IS NULL THEN ISNULL(toi.wOutstanding_CH_AmtHKD,0) ELSE 0 END),
		@sASTotalTotalOutstandingAmtHKD = SUM(CASE WHEN tari.RefNo IS NOT NULL THEN ISNULL(toi.wOutstanding_CH_AmtHKD,0) ELSE 0 END)
	FROM #tmpOutstandingIOU AS toi
	INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = toi.wAgentCodeIn
	LEFT JOIN cteFreeze AS tfi ON toi.wRefNo = tfi.wIOURefNo
	LEFT JOIN cteExclude AS ite ON ite.RefNo = toi.wRefNo
	LEFT JOIN #tmpAssetRefIOU AS tari ON tari.RefNo = toi.wRefNo
	WHERE (toi.wMType = 'CH' OR
		  (toi.wRollSource NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY') AND ma.wLineGrp NOT IN ('F','S','V') AND ma.wShareGrp NOT IN ('JZU','OZU','OW',N'舊01NB') AND (ma.wLineGrp <> 'R' OR toi.wCompNo <> 29) AND (ma.wLineGrp <> 'Q' OR toi.wIOUStartDate > '2016-07-16'))
		)

	SELECT @sCHMonthlyNonSettlePenaltyAmtHKD = SUM(CASE WHEN tari.RefNo IS NULL THEN (ISNULL(toip.wCurPenalty,0) - ISNULL(toip.wTotSettleAmt,0)) * ISNULL(toip.wFxRate,0) END),
		@sASMonthlyNonSettlePenaltyAmtHKD = SUM(CASE WHEN tari.RefNo IS NOT NULL THEN (ISNULL(toip.wCurPenalty,0) - ISNULL(toip.wTotSettleAmt,0)) * ISNULL(toip.wFxRate,0) END)
	FROM #tmpOutstandingIOUPenalty AS toip 
	LEFT JOIN #tmpAssetRefIOU AS tari ON tari.RefNo = toip.wRefNo

	SELECT @sCHMonthlyPenaltyReturnAmtHKD = SUM(CASE WHEN tari.RefNo IS NULL THEN ISNULL(tipr.wMonthSettlePenaltyAmtHKD,0) END),
		@sCHYearPenaltyReturnAmtHKD = SUM(CASE WHEN tari.RefNo IS NULL THEN ISNULL(tipr.wYearSettlePenaltyAmtHKD,0) END),
		@sASMonthlyPenaltyReturnAmtHKD = SUM(CASE WHEN tari.RefNo IS NOT NULL THEN ISNULL(tipr.wMonthSettlePenaltyAmtHKD,0) END),
		@sASYearPenaltyReturnAmtHKD = SUM(CASE WHEN tari.RefNo IS NOT NULL THEN ISNULL(tipr.wYearSettlePenaltyAmtHKD,0) END)
	FROM #tmpIOUPenaltyReturn AS tipr
	LEFT JOIN #tmpAssetRefIOU AS tari ON tipr.wRefNo = tari.RefNo

	SELECT --集團博彩借貸情報:
		ISNULL(@sIOUDailySettleAmtHKD,0) AS IOUDailySettleAmtHKD, 
		ISNULL(@sIOUDailyNewOverdueAmtHKD,0) AS IOUDailyNewOverdueAmtHKD,
		ISNULL(@sIOUYearNewOverdueAmtHKD,0) AS IOUYearNewOverdueAmtHKD,
		ISNULL(@sIOUTotalOverdueAmtHKD,0) AS IOUTotalOverdueAmtHKD,
		ISNULL(@sIOUTotalNonOverdueAmtHKD,0) AS IOUTotalNonOverdueAmtHKD,
		ISNULL(@sIOUTotalYearSettleAmtHKD,0) AS IOUTotalYearSettleAmtHKD,
		--現金借貸情報:
		ISNULL(@sCHMonthlyPenaltyReturnAmtHKD,0) AS CHMonthlyPenaltyReturnAmtHKD,
		ISNULL(@sCHMonthlySettleAmtHKD,0) AS CHMonthlySettleAmtHKD,
		ISNULL(@sCHMonthlyNonSettlePenaltyAmtHKD,0) AS CHMonthlyNonSettlePenaltyAmtHKD,
		ISNULL(@sCHYearPenaltyReturnAmtHKD,0) AS CHYearPenaltyReturnAmtHKD,
		ISNULL(@sCHYearSettleAmtHKD,0) AS CHYearSettleAmtHKD,
		ISNULL(@sCHTotalTotalOutstandingAmtHKD,0) AS CHTotalTotalOutstandingAmtHKD,
		
	--資產借貸情報:
		ISNULL(@sASMonthlyPenaltyReturnAmtHKD,0) AS ASMonthlyPenaltyReturnAmtHKD,
		ISNULL(@sASMonthlySettleAmtHKD,0) AS ASMonthlySettleAmtHKD,
		ISNULL(@sASMonthlyNonSettlePenaltyAmtHKD,0) AS ASMonthlyNonSettlePenaltyAmtHKD, 
		ISNULL(@sASYearPenaltyReturnAmtHKD,0) AS ASYearPenaltyReturnAmtHKD,
		ISNULL(@sASYearSettleAmtHKD,0) AS ASYearSettleAmtHKD,
		ISNULL(@sASTotalTotalOutstandingAmtHKD,0) AS ASTotalTotalOutstandingAmtHKD

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL 
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#tmpAssetRefIOU') IS NOT NULL
		DROP TABLE #tmpAssetRefIOU
	IF OBJECT_ID('tempdb..#tmpIOUReturn') IS NOT NULL 
		DROP TABLE #tmpIOUReturn
	IF OBJECT_ID('tempdb..#tmpOutstandingIOU') IS NOT NULL 
		DROP TABLE #tmpOutstandingIOU
	IF OBJECT_ID('tempdb..#tmpFreezeIOU') IS NOT NULL 
		DROP TABLE #tmpFreezeIOU
	IF OBJECT_ID('tempdb..#tmpOutstandingIOUPenalty') IS NOT NULL 
		DROP TABLE #tmpOutstandingIOUPenalty
	IF OBJECT_ID('tempdb..#tmpIOUPenaltyReturn') IS NOT NULL 
		DROP TABLE #tmpIOUPenaltyReturn
	IF OBJECT_ID('tempdb..#tmpIOUTranExclude') IS NOT NULL
		DROP TABLE #tmpIOUTranExclude

END
GO
