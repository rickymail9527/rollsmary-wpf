SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtlForUpdate]
(
	@pRollTranTranNo AS			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
	DECLARE 
    	@pRollTranNo varchar(14),
		@sShift4TranNo varchar(14),
        @sAgentCodeIn varchar(14),
        @sCompNo					INT,
    	@sLatestSettleInstantDt    	DATETIME
        
	SET @pRollTranNo = CONVERT(VARCHAR(14), @pRollTranTranNo);
    
	-- All Roll Tran
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wPeriodCodeIn, wCardCode, wChipCode, wCustType, wPlayType, wStatus,
		wStatus_Place, wTelbSessionID
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wPeriodCodeIn, wCardCode, wChipCode, wCustType, wPlayType, wStatus,
		wStatus_Place, wTelbSessionID
		from dbo.eRollTran WITH (nolock)
	)
	SELECT rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt
	WHERE (rt.RowID = @pRollTranTranNo OR wTranNo = @pRollTranNo)

	;WITH cteAllRollTranDtl AS
	(
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling,	wDailyBal
		,wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth
		,wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD
		,wRollSource, wSettleCurrCode
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling,	wDailyBal
		,wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, wYear, wMonth
		,wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD
		,wRollSource, wSettleCurrCode
		from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllRollTranDtlWithIOURefNo AS
	(
	   Select rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling,	rtd.wDailyBal
		,rtd.wMthBal, rtd.wRemark, rtd.wSetType,rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, rtdi.wIOURefNo, rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth
		,rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD
		,rtd.wRollSource, rtd.wSettleCurrCode
		from cteAllRollTranDtl rtd WITH (nolock)
		Left JOIN eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
	),
	cteAllRollTranDtlWithIOURefNoV2 AS
	(
	     SELECT DISTINCT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling,rtd.wDailyBal
		,rtd.wMthBal, rtd.wRemark, rtd.wSetType,rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, 
		wIOURefNo= STUFF((SELECT ',' +  wIOURefNo
                          FROM cteAllRollTranDtlWithIOURefNo AS rtd2 WHERE rtd2.RowID = rtd.RowID
                          FOR XML PATH('')), 1, 1, ''),
		rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth,rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital, rtd.wAuthBy,
		rtd.wFxRateChip, rtd.wRollingHKD,rtd.wRollSource, rtd.wSettleCurrCode
        FROM cteAllRollTranDtlWithIOURefNo AS rtd
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtlWithIOURefNoV2 rtd
	WHERE rtd.wTranNo = @pRollTranNo

	----------------------------------------------------------------------------

	SELECT @sShift4TranNo = rts4.wTranNo
		FROM #sAllRollTran AS rt
			 INNER JOIN	dbo.eRollTran AS rts4 ON rt.wAgentCodeIn = rts4.wAgentCodeIn AND rt.wPeriodCodeIn = rts4.wPeriodCodeIn
		WHERE rt.RowId = @pRollTranTranNo AND rts4.wShift = 4;

	SELECT @sAgentCodeIn = wAgentCodeIn, @sCompNo = wCompNo FROM #sAllRollTran AS rt WHERE wTranNo = @pRollTranNo;
	
	;WITH cteAllSettleTranInstantDtl AS (
		SELECT RowID, wCurDateTime, wAgentCodeIn, wCompNo FROM dbo.eSettleTranInstantDtl AS estid WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime, wAgentCodeIn, wCompNo FROM arch.vwSettleTranInstantDtl AS vstid WITH (nolock)
	)
    SELECT @sLatestSettleInstantDt = MAX(wCurDateTime) FROM	cteAllSettleTranInstantDtl WHERE wAgentCodeIn = @sAgentCodeIn AND wCompNo = @sCompNo;
    
	;WITH cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr
	),
	RatioSum AS (
		SELECT wReferRID,
			SUM(CASE WHEN wRollTypeCode = 'C' THEN wRollInput ELSE 0 END) AS wRollInputCash,
			SUM(CASE WHEN wRollTypeCode = 'I' THEN wRollInput ELSE 0 END) AS wRollInputIOU,
			SUM(CASE WHEN wRollTypeCode = 'CI' THEN wRollInput ELSE 0 END) AS wRollInputCIOU,
			SUM(CASE WHEN wRollTypeCode = 'S' THEN wRollInput ELSE 0 END) AS wRollInputCapital,
			SUM(CASE WHEN wRollTypeCode = 'MI' THEN ISNULL(wRollInput,0) ELSE 0 END) AS wRollInputMIOU,

			SUM(CASE WHEN wRollTypeCode = 'C' THEN wRollRatio ELSE 0 END) AS wRollRatioCash,
			SUM(CASE WHEN wRollTypeCode = 'I' THEN wRollRatio ELSE 0 END) AS wRollRatioIOU,
			SUM(CASE WHEN wRollTypeCode = 'CI' THEN wRollRatio ELSE 0 END) AS wRollRatioCIOU,
			SUM(CASE WHEN wRollTypeCode = 'S' THEN wRollRatio ELSE 0 END) AS wRollRatioCapital,
			SUM(CASE WHEN wRollTypeCode = 'MI' THEN ISNULL(wRollRatio,0) ELSE 0 END) AS wRollRatioMIOU,

			SUM(CASE WHEN wRollTypeCode = 'C' THEN wRatio ELSE 0 END) AS wRatioCash,
			SUM(CASE WHEN wRollTypeCode = 'I' THEN wRatio ELSE 0 END) AS wRatioIOU,
			SUM(CASE WHEN wRollTypeCode = 'CI' THEN wRatio ELSE 0 END) AS wRatioCIOU,
			SUM(CASE WHEN wRollTypeCode = 'S' THEN wRatio ELSE 0 END) AS wRatioCapital,
			SUM(CASE WHEN wRollTypeCode = 'MI' THEN ISNULL(wRatio,0) ELSE 0 END) AS wRatioMIOU
		FROM cteAllRollTranDtlRatio AS rr
			 INNER JOIN #sAllRollTranDtl AS rd ON rd.RowID = rr.wReferRID
		WHERE rd.wTranNo = @pRollTranNo
		GROUP BY wReferRID
	)

	SELECT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling,	rtd.wDailyBal
		,rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, rtd.wIOURefNo, rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth
		,rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD
		,rtd.wRollSource
		,rtdr.*,
    	(SELECT SUM(wRolling) FROM #sAllRollTranDtl WHERE wTranNo = rtd.wTranNo AND wSeqNo <= rtd.wSeqNo) AS wRollTranRolling, rt.wCardCode, a.wAgentCode, a.wCName, c.wCName AS wCageCName
		,ISNULL(@sShift4TranNo, NULL) AS wShift4TranNo, @sLatestSettleInstantDt AS wLatestSettleInstantDt, rt.wCustType, rt.wChipCode, rt.wPlayType, rt.wStatus,
		ISNULL(rt.wStatus_Place, 'O') AS wStatus_Place,	rt.wTelbSessionID, rtd.wSettleCurrCode
	FROM #sAllRollTranDtl AS rtd
		LEFT OUTER JOIN	#sAllRollTran AS rt ON rt.wTranNo=rtd.wTranNo
		LEFT OUTER JOIN	dbo.mCompany AS c ON rtd.wCompNo = c.wCompNo
		LEFT OUTER JOIN dbo.mAgent AS a ON a.wAgentCodeIn = rt.wAgentCodeIn
		LEFT OUTER JOIN	RatioSum AS rtdr on rtdr.wReferRID = rtd.RowID 
    WHERE rtd.wTranNo = @pRollTranNo AND rtd.wShift <= 3 --AcsShared.ddsFilter(ddsRollTranDtl, "wShift", FilterOperator.IsLessThanOrEqualTo, null, 3);
	ORDER BY rtd.wSeqNo;

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END



GO
