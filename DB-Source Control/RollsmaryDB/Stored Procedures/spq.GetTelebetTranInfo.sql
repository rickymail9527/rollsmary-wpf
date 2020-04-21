SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetTranInfo] (
	@pCustomerRID BIGINT,
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14)
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllTelebetTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustomerRid, wCurrCode, wChipCode, wTotWinLoss, wSysStage, 
		wTelbTranVer, wRollTranRid, wSessionID, wUpdBy, wRatio
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustomerRid, wCurrCode, wChipCode, wTotWinLoss, wSysStage, 
		wTelbTranVer, wRollTranRid, wSessionID, wUpdBy, wRatio
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteAllTelebetTranDtl AS (
		SELECT RowID, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wSysStatus, wTelebetTranRid, 
		wAgentTotCustCurTableBal_HKD, wAgentTotCustCurTableBal_CNY, wAgentTotCustCurTableBal_PHP FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wSysStatus, wTelebetTranRid, 
		wAgentTotCustCurTableBal_HKD, wAgentTotCustCurTableBal_CNY, wAgentTotCustCurTableBal_PHP FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	)
	SELECT ett.RowID,
		ett.wCompNo,
		ett.wCageCodeIn,
		ett.wAgentCodeIn,
		ma.wAgentCode_Old,
		mc.wTelbCustomerID AS wCustomerID,
		mc.wCustCName,
		ett.wCustomerRid,
		ettd.wType,
		ettd.wAmount,
		ettd.wAmount_C,
		ettd.wAmount_S,
		ettd.wAmount_I,
		ettd.wAmount_CI,
		ettd.wAmount_MI,
		ett.wCurrCode,
		ett.wChipCode,
		ett.wTotWinLoss AS wWinLossAmt,
		ett.wSysStage,
		ettd.wSysStatus,
		ett.wTelbTranVer,
		ett.RowID AS wTelebetTranRid,
		ettd.RowID AS wTelebetTranDtlRid,
		ett.wRollTranRid,
		ett.wSessionID,
		ett.wUpdBy,
		ettd.wAgentTotCustCurTableBal_HKD,
		ettd.wAgentTotCustCurTableBal_CNY,
		ettd.wAgentTotCustCurTableBal_PHP,
		ett.wRatio
	FROM cteAllTelebetTran ett
	LEFT JOIN cteAllTelebetTranDtl ettd
		ON ett.RowID = ettd.wTelebetTranRid
	LEFT JOIN dbo.mCustomer mc
		ON ett.wCustomerRid = mc.RowID
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ett.wAgentCodeIn
	WHERE ett.wCustomerRid = @pCustomerRID
		AND ett.wCompNo = @pCompNo
		AND ett.wCageCodeIn = @pCageCodeIn
END
GO
