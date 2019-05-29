SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SCM_GetTelebetTranLst] (
	@pSessionID bigint
	/*
	exec [spq].[GetTelebetTranLst] 41000000010002, null, null, null
	*/
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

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
		ett.wUpdDt,
		ISNULL(cur.wFxRate,1) AS wFxRate,
		ISNULL(cur.wFxRateDivide,1) AS wFxRateDivide
	FROM dbo.eTelebetTran ett
	LEFT JOIN dbo.fnGetCurrList_All('', 'HKD', '', '') AS cur ON ett.wCurrCode = cur.wCurrCode
	WHERE ett.wSessionID = @pSessionID


END
GO
