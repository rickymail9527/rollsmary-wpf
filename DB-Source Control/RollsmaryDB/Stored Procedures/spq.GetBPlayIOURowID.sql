SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBPlayIOURowID] (@pGuid VARCHAR(30))
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wGuid FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wRefNo, wGuid FROM arch.vwIOUTran AS vit WITH (nolock)
	)
	SELECT iou_r.RowID FROM dbo.eIOUTran iou_o
	INNER JOIN cteAllIOUTran iou_r
	ON iou_o.wRefNo = iou_r.wRefNo
	AND RIGHT(iou_o.wTranType,1) = 'O'
	WHERE iou_r.wGuid = @pGuid
	AND iou_o.wStatus = 'O'

END

GO
