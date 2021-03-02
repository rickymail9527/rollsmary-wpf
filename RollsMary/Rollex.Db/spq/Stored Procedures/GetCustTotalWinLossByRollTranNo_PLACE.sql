
CREATE PROCEDURE [spq].[GetCustTotalWinLossByRollTranNo_PLACE] (@pRollTranNo VARCHAR(30))
/*
	exec [spq].[GetCustTotalWinLossByRollTranNo_PLACE] 
*/
	WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sMaxDate DATE

	SELECT @sMaxDate = MAX(ecwlt.wDate)
	FROM dbo.eCustWinLossTran ecwlt
	WHERE ecwlt.wRollTranNo = @pRollTranNo

	SELECT @pRollTranNo AS wRollTranNo,
		SUM(ISNULL(ecwlt.wWinLoss, 0)) AS wTotWinLoss
	FROM dbo.eCustWinLossTran ecwlt
	WHERE ecwlt.wDate = @sMaxDate
		AND ecwlt.wRollTranNo = @pRollTranNo
END