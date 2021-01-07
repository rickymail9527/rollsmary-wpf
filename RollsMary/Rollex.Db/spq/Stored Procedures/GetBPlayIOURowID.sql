
Create PROCEDURE [spq].[GetBPlayIOURowID] (@pGuid VARCHAR(30))
AS
BEGIN
	SET NOCOUNT ON;

	SELECT iou_r.RowID FROM dbo.eIOUTran iou_o
	INNER JOIN dbo.eIOUTran iou_r
	ON iou_o.wRefNo = iou_r.wRefNo
	AND RIGHT(iou_o.wTranType,1) = 'O'
	WHERE iou_r.wGuid = @pGuid
	AND iou_o.wStatus = 'O'

END