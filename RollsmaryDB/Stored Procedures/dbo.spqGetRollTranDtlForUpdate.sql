SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRollTranDtlForUpdate] (
	/*
		EXEC [dbo].[spqGetRollTranDtlForUpdate] 1000188494
	*/
	@pRollTranTranNo AS BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @pRollTranNo varchar(14),
		@sShift4TranNo varchar(14),
		@sAgentCodeIn varchar(14),
		@sCompNo INT,
		@sLatestSettleInstantDt DATETIME

	SET @pRollTranNo = Convert(VARCHAR(14), @pRollTranTranNo);

	SELECT @sShift4TranNo = rts4.wTranNo
	FROM eRollTran rt
	INNER JOIN eRollTran rts4
		ON rt.wAgentCodeIn = rts4.wAgentCodeIn
			AND rt.wPeriodCodeIn = rts4.wPeriodCodeIn
	WHERE rt.RowId = @pRollTranTranNo
		AND rts4.wShift = 4

	SELECT @sAgentCodeIn = wAgentCodeIn,
		@sCompNo = wCompNo
	FROM eRollTran rt
	WHERE wTranNo = @pRollTranTranNo

	SELECT @sLatestSettleInstantDt = MAX(wCurDateTime)
	FROM eSettleTranInstantDtl stid
	WHERE wAgentCodeIn = @sAgentCodeIn
		AND wCompNo = @sCompNo;

	WITH RatioSum
	AS (
		SELECT wReferRID,
			SUM(CASE WHEN wRollTypeCode = 'C' THEN wRollInput ELSE 0 END) AS wRollInputCash,
			SUM(CASE WHEN wRollTypeCode = 'I' THEN wRollInput ELSE 0 END) AS wRollInputIOU,
			SUM(CASE WHEN wRollTypeCode = 'CI' THEN wRollInput ELSE 0 END) AS wRollInputCIOU,
			SUM(CASE WHEN wRollTypeCode = 'S' THEN wRollInput ELSE 0 END) AS wRollInputCapital,
			SUM(CASE WHEN wRollTypeCode = 'C' THEN wRollRatio ELSE 0 END) AS wRollRatioCash,
			SUM(CASE WHEN wRollTypeCode = 'I' THEN wRollRatio ELSE 0 END) AS wRollRatioIOU,
			SUM(CASE WHEN wRollTypeCode = 'CI' THEN wRollRatio ELSE 0 END) AS wRollRatioCIOU,
			SUM(CASE WHEN wRollTypeCode = 'S' THEN wRollRatio ELSE 0 END) AS wRollRatioCapital,
			SUM(CASE WHEN wRollTypeCode = 'C' THEN wRatio ELSE 0 END) AS wRatioCash,
			SUM(CASE WHEN wRollTypeCode = 'I' THEN wRatio ELSE 0 END) AS wRatioIOU,
			SUM(CASE WHEN wRollTypeCode = 'CI' THEN wRatio ELSE 0 END) AS wRatioCIOU,
			SUM(CASE WHEN wRollTypeCode = 'S' THEN wRatio ELSE 0 END) AS wRatioCapital
		FROM eRollTranDtlRatio rr
		INNER JOIN eRollTranDtl rd
			ON rd.RowID = rr.wReferRID
		WHERE rd.wTranNo = @pRollTranNo
		GROUP BY wReferRID
		)
	SELECT rtd.RowID,
		rtd.wCompNo,
		rtd.wCageCodeIn,
		rtd.wTranNo,
		rtd.wSeqNo,
		rtd.wDate,
		rtd.wShift,
		rtd.wPeriodCodeIn,
		rtd.wRollDateTime,
		rtd.wCashType,
		rtd.wRolling,
		rtd.wDailyBal,
		rtd.wMthBal,
		rtd.wRemark,
		rtd.wSetType,
		rtd.wUpdBy,
		rtd.wUpdDt,
		rtd.wPrtPage,
		rtd.wPrtRow,
		rtd.wRollTranBal,
		ertdi.wIOURefNo,
		rtd.wSettleInstantTranNo,
		rtd.wYear,
		rtd.wMonth,
		rtd.wAgentCodeIn,
		rtd.wCageDailyBal,
		rtd.wCageMthBal,
		rtd.wCurrCode,
		rtd.wFxRate,
		rtd.wIsMthInterestRoll,
		rtd.wIsLocalCapital,
		rtd.wAuthBy,
		rtd.wFxRateChip,
		rtd.wRollingHKD,
		rtdr.*,
		wRollTranRolling = (
			SELECT SUM(wRolling)
			FROM eRollTranDtl
			WHERE wTranNo = rtd.wTranNo
				AND wSeqNo <= rtd.wSeqNo
			),
		--    	rt.wRolling AS wRollTranRolling,
		rt.wCardCode,
		a.wAgentCode,
		a.wCName,
		c.wCName AS wCageCName,
		wShift4TranNo = ISNULL(@sShift4TranNo, NULL),
		wLatestSettleInstantDt = @sLatestSettleInstantDt,
		rt.wCustType,
		rt.wChipCode,
		rt.wPlayType,
		rt.wStatus,
		isnull(rt.wStatus_Place, 'O') as wStatus_Place,
		rt.wTelbSessionID
	--		rtd.wCurrCode  --duplicated
	FROM eRollTranDtl rtd 
	left JOIN  dbo.eRollTranDtlIOU ertdi  ON rtd.RowID = ertdi.wReferRID
	LEFT JOIN eRollTran rt
		ON rt.wTranNo = rtd.wTranNo
	LEFT JOIN mCompany c
		ON rtd.wCompNo = c.wCompNo
	LEFT JOIN mAgent a
		ON a.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN RatioSum rtdr
		ON rtdr.wReferRID = rtd.RowID
	WHERE rtd.wTranNo = @pRollTranNo
END





GO
