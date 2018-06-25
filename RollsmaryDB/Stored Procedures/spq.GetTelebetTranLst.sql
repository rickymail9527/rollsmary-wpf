SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetTranLst] (
	@pRowID BIGINT,
	@pCustomerRID BIGINT,
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14)
	/*
	exec [spq].[GetTelebetTranLst] 41000000010002, null, null, null
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllTelebetTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wCustomerRid, wTelbTranVer, wSessionID,
		wRollTranRid, wCurrCode, wChipCode, wTotRollingAmt, wTotWinLoss, wStatus, wSysStage, wUpdBy, wUpdDt 
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wCustomerRid, wTelbTranVer, wSessionID,
		wRollTranRid, wCurrCode, wChipCode, wTotRollingAmt, wTotWinLoss, wStatus, wSysStage, wUpdBy, wUpdDt  
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	)
	SELECT ett.RowID,
		ett.wCompNo,
		ett.wCageCodeIn,
		ett.wDate,
		ett.wShift,
		ett.wCurDateTime,
		ett.wAgentCodeIn,
		ett.wCustomerRid,
		ett.wTelbTranVer,
		ett.wSessionID,
		ett.wRollTranRid,
		ett.wCurrCode,
		ett.wChipCode,
		ett.wTotRollingAmt,
		ett.wTotWinLoss,
		ett.wStatus,
		ett.wSysStage,
		ett.wUpdBy,
		ett.wUpdDt
	FROM cteAllTelebetTran ett
	WHERE (
			ett.RowID = @pRowID
			OR @pRowID IS NULL
			)
		AND (
			ett.wCustomerRid = @pCustomerRID
			OR @pCustomerRID = 0
			OR @pCustomerRID IS NULL
			)
		AND (
			ett.wCompNo = @pCompNo
			OR @pCompNo = 0
			OR @pCompNo IS NULL
			)
		AND (
			ett.wCageCodeIn = @pCageCodeIn
			OR @pCageCodeIn = ''
			OR @pCageCodeIn IS NULL
			)


END
GO
