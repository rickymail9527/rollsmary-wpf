
CREATE PROCEDURE [spq].[GetCustWinLossByRollTran] (@pRollTranNo VARCHAR(14))
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sMaxDate date 

	--SELECT @sMaxDate = Max(ecwlt.wDate), ecwlt.wCustomerRid
	--FROM dbo.eCustWinLossTran ecwlt
	--WHERE wRollTranNo = @pRollTranNo
	--GROUP BY ecwlt.wCustomerRid

	--SELECT ecwlt.RowID AS wCustWinLossRID
	--FROM dbo.eCustWinLossTran ecwlt
	--WHERE wRollTranNo = @pRollTranNo
	--AND ecwlt.wDate = @sMaxDate

	--WITH tmpCustWinLossTran AS (
	--	SELECT Max(ecwlt.wDate) AS wMaxDate, ecwlt.wCustomerRid
	--	FROM dbo.eCustWinLossTran ecwlt
	--	WHERE wRollTranNo = @pRollTranNo
	--	GROUP BY ecwlt.wCustomerRid
	--)
	--SELECT ecwlt.RowID AS wCustWinLossRID
	--FROM dbo.eCustWinLossTran ecwlt
	--INNER JOIN tmpCustWinLossTran tcwlt ON ecwlt.wDate = tcwlt.wMaxDate AND tcwlt.wCustomerRid = ecwlt.wCustomerRid
	--WHERE wRollTranNo = @pRollTranNo

	WITH cteCustWinLossTran AS (
		SELECT ecwlt.RowID, (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, ecwlt.wDate
		FROM dbo.eCustWinLossTran ecwlt
		WHERE wRollTranNo = @pRollTranNo
	)
	,tmpCustWinLossTran AS (
		SELECT Max(cte.wDate) AS wMaxDate, cte.wRelateCustWLTranRID
		FROM cteCustWinLossTran cte
		GROUP BY cte.wRelateCustWLTranRID
	)
	SELECT ecwlt.RowID AS wCustWinLossRID
	FROM dbo.eCustWinLossTran ecwlt
	INNER JOIN tmpCustWinLossTran tcwlt ON ecwlt.wDate = tcwlt.wMaxDate AND (tcwlt.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID OR tcwlt.wRelateCustWLTranRID = ecwlt.RowID)
	WHERE wRollTranNo = @pRollTranNo 

END