SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [mdRpt].[GetEasyBetRollingByDate]
(
	/*
	EXEC [mdRpt].[GetEasyBetRollingByDate] '2017-08-01','2017-11-30'
	*/
	@pFDate			AS		DATETIME2,
	@pTDate			AS		DATETIME2
)
AS
BEGIN
	SET NOCOUNT ON

	CREATE TABLE #sTempDateHeader (
		wDate DATETIME2 ,
		wAgentCodeIn VARCHAR(14),
		wLocation VARCHAR(50),
		wCurrCode VARCHAR(3)
	)

	CREATE TABLE #sTempRollingTable (
		wDate DATETIME2,
		wAgentCodeIn VARCHAR(14),
		wLocation VARCHAR(50),
		--wARatio_C NUMERIC(18, 4),
		--wARatio_S NUMERIC(18, 4),
		--wARatio_I NUMERIC(18, 4),
		--wARatio_CI NUMERIC(18, 4),
		--wARatio_MI NUMERIC(18, 4),
		wARolling_C NUMERIC(18, 4),
		wARolling_S NUMERIC(18, 4),
		wARolling_I NUMERIC(18, 4),
		wARolling_CI NUMERIC(18, 4),
		wARolling_MI NUMERIC(18, 4),
		wAWinLoss NUMERIC(18, 4),
		--wBRatio_C NUMERIC(18, 4),
		--wBRatio_S NUMERIC(18, 4),
		--wBRatio_I NUMERIC(18, 4),
		--wBRatio_CI NUMERIC(18, 4),
		--wBRatio_MI NUMERIC(18, 4),
		wBRolling_C NUMERIC(18, 4),
		wBRolling_S NUMERIC(18, 4),
		wBRolling_I NUMERIC(18, 4),
		wBRolling_CI NUMERIC(18, 4),
		wBRolling_MI NUMERIC(18, 4),
		wBWinLoss NUMERIC(18, 4),
		wCurrCode VARCHAR(3)
	)

	CREATE TABLE #sTempRollingInstantTable (
		wDate DATETIME2,
		wAgentCodeIn VARCHAR(14),
		wLocation VARCHAR(50),
		wAInstantSettled NUMERIC(18, 4),
		wBInstantSettled  NUMERIC(18, 4),
		wCurrCode VARCHAR(3)
	)

	--Fill Date header Table with range of start & end date
	;WITH cteDateRange AS (
		SELECT @pFDate AS wDate
		UNION ALL
		SELECT DATEADD(day,1,wDate) as myDate
		FROM cteDateRange
		WHERE DATEADD(day,1,wDate) <=  @pTDate
	), cteTelebet AS (
		SELECT ett.wAgentCodeIn, ett.wCurrCode, c.wLocation
		FROM dbo.eTelebetTran ett
		LEFT JOIN mCompany c ON ett.wCompNo = c.wCompNo
	)
	INSERT INTO #sTempDateHeader (wDate, wAgentCodeIn, wCurrCode, wLocation)
	SELECT dr.wDate, ett.wAgentCodeIn, ett.wCurrCode, ett.wLocation
	FROM cteDateRange dr
	CROSS JOIN cteTelebet ett
	OPTION (MAXRECURSION 0)

	--SELECT * FROM #sTempDateHeader
	----
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = DATEADD(MS, -1, DATEADD(D, 1, CONVERT(DATETIME2, @pTDate)))

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTelebetTran VARCHAR(1),
				@sUseArchTelebetTranInfo_EasyBet VARCHAR(1),
				@sUseArchSettleTranInstant VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eTelebetTran';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTelebetTran OUTPUT;	--varchar(1)

		SET @sTable = 'eTelebetTranInfo_EasyBet';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTelebetTranInfo_EasyBet OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTranInstant';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTranInstant OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	--------------------------------------------------------------------------------------------------------
	;WITH cteAllTelebetTran AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wCustomerRid, wTelbTranVer, wSessionID, wRollTranRid, wCurrCode, wChipCode, wTotRollingAmt, wTotWinLoss, wStatus, wSysStage, wUpdBy, wUpdDt, wRatio
		FROM dbo.eTelebetTran
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wCustomerRid, wTelbTranVer, wSessionID, wRollTranRid, wCurrCode, wChipCode, wTotRollingAmt, wTotWinLoss, wStatus, wSysStage, wUpdBy, wUpdDt, wRatio
		FROM arch.vwTelebetTran WHERE @sUseArchTelebetTran = 'Y'
	), cteAllTeleberTranInfo_EasyBet AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wDate, wYearMth, wSessionID, wSeqNo, wCapital = wCapital_C + wCapital_S + wCapital_I + wCapital_CI + wCapital_MI, wCapital_C, wCapital_S, wCapital_I, wCapital_CI, wCapital_MI, wRolling, wTableCheckOutAmt, wWinLoss, wHasBet, wHasFundIn, wTips, wPropsChipRollTranRid, wWithdrawal_Capital, wWithdrawal_Win
		from dbo.eTelebetTranInfo_EasyBet WHERE wType = 'DAY_END_SETTLE'
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wType, wDate, wYearMth, wSessionID, wSeqNo, wCapital = wCapital_C + wCapital_S + wCapital_I + wCapital_CI + wCapital_MI, wCapital_C, wCapital_S, wCapital_I, wCapital_CI, wCapital_MI, wRolling, wTableCheckOutAmt, wWinLoss, wHasBet, wHasFundIn, wTips, wPropsChipRollTranRid, wWithdrawal_Capital, wWithdrawal_Win
		FROM arch.vwTelebetTranInfo_EasyBet WHERE @sUseArchTelebetTranInfo_EasyBet = 'Y' AND wType = 'DAY_END_SETTLE'
	), cteShowType AS
	(
		SELECT ettibe.wSessionID, 
		CASE WHEN SUM(CASE WHEN ISNULL(ettd.wBPlayRefNo,'') != '' THEN 1 ELSE 0 END) > 0 THEN 'B' ELSE 'A' END AS wOShowType,
		CASE WHEN ett.wRatio > 0 THEN 'B' ELSE 'A' END AS wNShowType
		FROM eTelebetTranInfo_EasyBet ettibe
		INNER JOIN  eTelebetTran ett ON ettibe.wSessionID = ett.wSessionID
		LEFT JOIN eTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
		Group By ettibe.wSessionID, ett.wRatio
	), cteSession AS
	(
		SELECT
			ettieb.wSessionID,
			ettieb.wCompNo,
			ettieb.wDate,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN (ettieb.wCapital_C / ettieb.wCapital) ELSE 0 END AS wARatio_C,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN (ettieb.wCapital_S / ettieb.wCapital) ELSE 0 END AS wARatio_S,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN (ettieb.wCapital_I / ettieb.wCapital) ELSE 0 END AS wARatio_I,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN (ettieb.wCapital_CI / ettieb.wCapital) ELSE 0 END AS wARatio_CI,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN (ettieb.wCapital_MI / ettieb.wCapital) ELSE 0 END AS wARatio_MI,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN ettieb.wRolling ELSE 0 END AS wARolling,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_C / ettieb.wCapital), -4) ELSE 0 END AS wARolling_C,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_S / ettieb.wCapital), -4) ELSE 0 END AS wARolling_S,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_I / ettieb.wCapital), -4) ELSE 0 END AS wARolling_I,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_CI / ettieb.wCapital), -4) ELSE 0 END AS wARolling_CI,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_MI / ettieb.wCapital), -4) ELSE 0 END AS wARolling_MI,
			CASE WHEN st.wNShowType = 'A' AND wOShowType = 'A' THEN ettieb.wWinLoss ELSE 0 END AS wAWinLoss,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN (ettieb.wCapital_C / ettieb.wCapital) ELSE 0 END AS wBRatio_C,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN (ettieb.wCapital_S / ettieb.wCapital) ELSE 0 END AS wBRatio_S,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN (ettieb.wCapital_I / ettieb.wCapital) ELSE 0 END AS wBRatio_I,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN (ettieb.wCapital_CI / ettieb.wCapital) ELSE 0 END AS wBRatio_CI,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN (ettieb.wCapital_MI / ettieb.wCapital) ELSE 0 END AS wBRatio_MI,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN ettieb.wRolling ELSE 0 END AS wBRolling,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_C / ettieb.wCapital), -4) ELSE 0 END AS wBRolling_C,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_S / ettieb.wCapital), -4) ELSE 0 END AS wBRolling_S,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_I / ettieb.wCapital), -4) ELSE 0 END AS wBRolling_I,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_CI / ettieb.wCapital), -4) ELSE 0 END AS wBRolling_CI,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN ROUND(ettieb.wRolling * (ettieb.wCapital_MI / ettieb.wCapital), -4) ELSE 0 END AS wBRolling_MI,
			CASE WHEN st.wNShowType = 'B' OR wOShowType = 'B' THEN ettieb.wWinLoss ELSE 0 END AS wBWinLoss
		FROM cteAllTeleberTranInfo_EasyBet ettieb
		INNER JOIN cteShowType st ON st.wSessionID = ettieb.wSessionID
		WHERE ettieb.wDate BETWEEN @pFDate AND @pTDate
	)
	INSERT INTO #sTempRollingTable
	(
		wDate,
		wAgentCodeIn,
		wLocation,
		wARolling_C,
		wARolling_S,
		wARolling_I,
		wARolling_CI,
		wARolling_MI,
		wAWinLoss,
		wBRolling_C,
		wBRolling_S,
		wBRolling_I,
		wBRolling_CI,
		wBRolling_MI,
		wBWinLoss,
		wCurrCode
	)
	SELECT
		s.wDate,
		ett.wAgentCodeIn,
		c.wLocation,
		SUM(CASE WHEN s.wARatio_C > 0.1 THEN s.wARolling - (s.wARolling_S + s.wARolling_I + s.wARolling_CI + s.wARolling_MI) ELSE s.wARolling_C END),
		SUM(CASE WHEN s.wARatio_S > 0.1 THEN s.wARolling - (s.wARolling_C + s.wARolling_I + s.wARolling_CI + s.wARolling_MI) ELSE s.wARolling_S END),
		SUM(CASE WHEN s.wARatio_I > 0.1 THEN s.wARolling - (s.wARolling_C + s.wARolling_S + s.wARolling_CI + s.wARolling_MI) ELSE s.wARolling_I END),
		SUM(CASE WHEN s.wARatio_CI > 0.1 THEN s.wARolling - (s.wARolling_C + s.wARolling_S + s.wARolling_I + s.wARolling_MI) ELSE s.wARolling_CI END),
		SUM(CASE WHEN s.wARatio_MI > 0.1 THEN s.wARolling - (s.wARolling_C + s.wARolling_S + s.wARolling_I + s.wARolling_CI) ELSE s.wARolling_MI END),
		SUM(s.wAWinLoss),
		SUM(CASE WHEN s.wBRatio_C > 0.1 THEN s.wBRolling - (s.wBRolling_S + s.wBRolling_I + s.wBRolling_CI + s.wBRolling_MI) ELSE s.wBRolling_C END),
		SUM(CASE WHEN s.wBRatio_S > 0.1 THEN s.wBRolling - (s.wBRolling_C + s.wBRolling_I + s.wBRolling_CI + s.wBRolling_MI) ELSE s.wBRolling_S END),
		SUM(CASE WHEN s.wBRatio_I > 0.1 THEN s.wBRolling - (s.wBRolling_C + s.wBRolling_S + s.wBRolling_CI + s.wBRolling_MI) ELSE s.wBRolling_I END),
		SUM(CASE WHEN s.wBRatio_CI > 0.1 THEN s.wBRolling - (s.wBRolling_C + s.wBRolling_S + s.wBRolling_I + s.wBRolling_MI) ELSE s.wBRolling_CI END),
		SUM(CASE WHEN s.wBRatio_MI > 0.1 THEN s.wBRolling - (s.wBRolling_C + s.wBRolling_S + s.wBRolling_I + s.wBRolling_CI) ELSE s.wBRolling_MI END),
		SUM(s.wBWinLoss),
		ett.wCurrCode
	FROM cteSession s
	INNER JOIN cteAllTelebetTran ett ON ett.wSessionID = s.wSessionID
	LEFT JOIN mCompany c ON c.wCompNo = s.wCompNo
	Group By s.wDate, ett.wAgentCodeIn, c.wLocation, ett.wCurrCode

	;WITH cteAllRollTranDtl AS
	(
		SELECT erd.RowID, wCompNo, wCageCodeIn, erd.wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid, wArchive
		FROM dbo.eRollTranDtl erd
	--	LEFT JOIN dbo.eRollTranDtlIOU ertdi ON  ertdi.wReferRID=erd.RowID
		UNION ALL
		SELECT erd.RowID, wCompNo, wCageCodeIn, erd.wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid, wArchive
		FROM arch.vwRollTranDtl erd 
	--	LEFT JOIN dbo.eRollTranDtlIOU ertdi ON  ertdi.wReferRID=erd.RowID
		WHERE @sUseArchRollTran = 'Y'

	), cteAllRollTran AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation
		FROM dbo.eRollTran
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation
		FROM arch.vwRollTran WHERE @sUseArchRollTran = 'Y'
	), cteAllSettleTranInstant AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, wSettleCurrCode, wSettleFxRate, wSettleCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain, wToAgentCodeIn, wRemark, wRefSettleTranNo, wToExpCardCodeIn, wType, wVoidCompNo, wVoidDate, wVoidDateTime, wVoidUpdBy, wVoidUpdDt, wVoidShift, wReferRID, wDeductExpOpt, wToExpCard1CodeIn, wToExpCard2CodeIn, wToBFExpCardCodeIn, wToDiffCardCodeIn, wRefChipMoveTranNo, wFxRate, wPaidAtMacau, wLocationGrp, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wCommissionHKD, wCommissionCutoffHKD, wCustomerRid, wRemarkCancel, wEliteMember, wToBPlayAgentCodeIn, wBPlayChipTranRid, wBPlaySettleRidLst, wC_Roll_A_Play, wC_Comm_A_Play, wC_Roll_B_Play, wC_Comm_B_Play, wC_Roll_BX_Play, wC_Comm_BX_Play, wC_Roll_B_BX_Play, wC_Comm_B_BX_Play, wMI_Roll, wMI_Drink, wMI_Comm, wMI_Roll_A_Play, wMI_Comm_A_Play, wMI_Roll_B_Play, wMI_Comm_B_Play, wMI_Roll_BX_Play, wMI_Comm_BX_Play, wMI_Roll_B_BX_Play, wMI_Comm_B_BX_Play, wAuthBy, wVoidAuthBy, wUpLvlAgentCodeIn, wToEasyBetAgentCodeIn
		FROM dbo.eSettleTranInstant
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, wSettleCurrCode, wSettleFxRate, wSettleCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain, wToAgentCodeIn, wRemark, wRefSettleTranNo, wToExpCardCodeIn, wType, wVoidCompNo, wVoidDate, wVoidDateTime, wVoidUpdBy, wVoidUpdDt, wVoidShift, wReferRID, wDeductExpOpt, wToExpCard1CodeIn, wToExpCard2CodeIn, wToBFExpCardCodeIn, wToDiffCardCodeIn, wRefChipMoveTranNo, wFxRate, wPaidAtMacau, wLocationGrp, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wCommissionHKD, wCommissionCutoffHKD, wCustomerRid, wRemarkCancel, wEliteMember, wToBPlayAgentCodeIn, wBPlayChipTranRid, wBPlaySettleRidLst, wC_Roll_A_Play, wC_Comm_A_Play, wC_Roll_B_Play, wC_Comm_B_Play, wC_Roll_BX_Play, wC_Comm_BX_Play, wC_Roll_B_BX_Play, wC_Comm_B_BX_Play, wMI_Roll, wMI_Drink, wMI_Comm, wMI_Roll_A_Play, wMI_Comm_A_Play, wMI_Roll_B_Play, wMI_Comm_B_Play, wMI_Roll_BX_Play, wMI_Comm_BX_Play, wMI_Roll_B_BX_Play, wMI_Comm_B_BX_Play, wAuthBy, wVoidAuthBy, wUpLvlAgentCodeIn, wToEasyBetAgentCodeIn
		FROM arch.vwSettleTranInstant WHERE @sUseArchSettleTranInstant = 'Y'
	)
	INSERT INTO #sTempRollingInstantTable
	(
		wDate,
		wAgentCodeIn,
		wLocation,
		wAInstantSettled,
		wBInstantSettled,
		wCurrCode
	)
	SELECT 
		sti.wDate,
		rtd.wAgentCodeIn,
		c.wLocation,
		SUM(CASE WHEN rt.wShowType IN ('','E') THEN rtd.wRolling ELSE 0 END), 
		SUM(CASE WHEN rt.wShowType IN ('BX','B','BE') THEN rtd.wRolling ELSE 0 END), 
		rtd.wCurrCode
	FROM cteAllRollTranDtl rtd
	INNER JOIN cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	INNER JOIN cteAllSettleTranInstant sti ON sti.wSettleTranNo = rtd.wSettleInstantTranNo
	LEFT JOIN mCompany c ON c.wCompNo = rtd.wCompNo
	WHERE ISNULL(rtd.wTelbSessionID, '') != '' AND
	sti.wDate BETWEEN @pFDate AND @pTDate
	Group by sti.wDate, rtd.wAgentCodeIn, c.wLocation, rtd.wCurrCode

	--SELECT * FROM #sTempRollingTable
	--SELECT * FROM #sTempRollingInstantTable

	--Result
	SELECT 
		dh.wAgentCodeIn,
		ma.wAgentCode_Old,
		dh.wDate,
		dh.wLocation,
		ISNULL(rt.wARolling_C, 0) AS wACASH,
		ISNULL(rt.wARolling_S, 0) AS wAStock,
		ISNULL(rt.wARolling_I, 0) AS wAMarker,
		ISNULL(rt.wARolling_CI, 0) AS wACMarker,
		ISNULL(rt.wARolling_MI, 0) AS wAInterest,
		ISNULL(rit.wAInstantSettled, 0) AS wAInstantSettled,
		ISNULL(rt.wAWinLoss, 0) AS wAWL,
		ISNULL(rt.wBRolling_C, 0) AS wBCASH,
		ISNULL(rt.wBRolling_S, 0) AS wBStock,
		ISNULL(rt.wBRolling_I, 0) AS wBMarker,
		ISNULL(rt.wBRolling_CI, 0) AS wBCMarker,
		ISNULL(rt.wBRolling_MI, 0) AS wBInterest,
		ISNULL(rit.wBInstantSettled, 0) AS wBInstantSettled,
		ISNULL(rt.wBWinLoss, 0) AS wBWL,
		rt.wCurrCode
	FROM #sTempDateHeader dh
	LEFT JOIN #sTempRollingTable rt ON rt.wAgentCodeIn = dh.wAgentCodeIn AND rt.wLocation = dh.wLocation AND rt.wDate = dh.wDate AND rt.wCurrCode = dh.wCurrCode
	LEFT JOIN #sTempRollingInstantTable rit ON rit.wAgentCodeIn = dh.wAgentCodeIn AND rit.wLocation = dh.wLocation AND rit.wDate = dh.wDate AND rit.wCurrCode = dh.wCurrCode
	LEFT JOIN mAgent ma ON ma.wAgentCodeIn = dh.wAgentCodeIn
	WHERE rt.wAgentCodeIn IS NOT NULL OR rit.wAgentCodeIn IS NOT NULL

	DROP TABLE #sTempDateHeader;
	DROP TABLE #sTempRollingTable;
	DROP TABLE #sTempRollingInstantTable;
END



GO
