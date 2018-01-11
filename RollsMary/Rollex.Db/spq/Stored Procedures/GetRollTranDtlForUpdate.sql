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
    
	SELECT @sShift4TranNo = rts4.wTranNo
		FROM dbo.eRollTran AS rt
			 INNER JOIN	dbo.eRollTran AS rts4 ON rt.wAgentCodeIn = rts4.wAgentCodeIn AND rt.wPeriodCodeIn = rts4.wPeriodCodeIn
		WHERE rt.RowId = @pRollTranTranNo AND rts4.wShift = 4;

	SELECT @sAgentCodeIn = wAgentCodeIn, @sCompNo = wCompNo FROM dbo.eRollTran AS rt WHERE wTranNo = @pRollTranNo;
	
    SELECT @sLatestSettleInstantDt = MAX(wCurDateTime) FROM	dbo.eSettleTranInstantDtl WHERE wAgentCodeIn = @sAgentCodeIn AND wCompNo = @sCompNo;
    
	;WITH RatioSum AS (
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
		FROM dbo.eRollTranDtlRatio AS rr
			 INNER JOIN eRollTranDtl AS rd ON rd.RowID = rr.wReferRID
		WHERE rd.wTranNo = @pRollTranNo
		GROUP BY wReferRID
	)

	SELECT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling,	rtd.wDailyBal
		,rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, rtd.wIOURefNo, rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth
		,rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD
		,rtd.wRollSource
		,rtdr.*,
    	(SELECT SUM(wRolling) FROM dbo.eRollTranDtl WHERE wTranNo = rtd.wTranNo AND wSeqNo <= rtd.wSeqNo) AS wRollTranRolling, rt.wCardCode, a.wAgentCode, a.wCName, c.wCName AS wCageCName
		,ISNULL(@sShift4TranNo, NULL) AS wShift4TranNo, @sLatestSettleInstantDt AS wLatestSettleInstantDt, rt.wCustType, rt.wChipCode, rt.wPlayType, rt.wStatus,
		ISNULL(rt.wStatus_Place, 'O') AS wStatus_Place,	rt.wTelbSessionID
	FROM dbo.eRollTranDtl AS rtd
		LEFT OUTER JOIN	dbo.eRollTran AS rt ON rt.wTranNo=rtd.wTranNo
		LEFT OUTER JOIN	dbo.mCompany AS c ON rtd.wCompNo = c.wCompNo
		LEFT OUTER JOIN dbo.mAgent AS a ON a.wAgentCodeIn = rt.wAgentCodeIn
		LEFT OUTER JOIN	RatioSum AS rtdr on rtdr.wReferRID = rtd.RowID 
    WHERE rtd.wTranNo = @pRollTranNo AND rtd.wShift <= 3 --AcsShared.ddsFilter(ddsRollTranDtl, "wShift", FilterOperator.IsLessThanOrEqualTo, null, 3);
	ORDER BY rtd.wSeqNo;
END