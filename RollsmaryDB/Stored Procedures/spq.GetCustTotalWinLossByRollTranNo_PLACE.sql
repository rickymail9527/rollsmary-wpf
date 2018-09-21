SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustTotalWinLossByRollTranNo_PLACE] (@pRollTranNo VARCHAR(30))
/*
	exec [spq].[GetCustTotalWinLossByRollTranNo_PLACE] 
*/
	WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sMaxDate DATE

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wDate, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wDate, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	)
	SELECT @sMaxDate = MAX(ecwlt.wDate)
	FROM cteAllCustWinLossTran ecwlt
	WHERE ecwlt.wRollTranNo = @pRollTranNo

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@sMaxDate)

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wDate, wRollTranNo, wWinLoss FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wDate, wRollTranNo, wWinLoss FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArch = 'Y'
	)
	SELECT @pRollTranNo AS wRollTranNo,
		SUM(ISNULL(ecwlt.wWinLoss, 0)) AS wTotWinLoss
	FROM cteAllCustWinLossTran ecwlt
	WHERE ecwlt.wDate = @sMaxDate
		AND ecwlt.wRollTranNo = @pRollTranNo
END
GO
