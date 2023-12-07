SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetIOUTran_BPlay] (@pBPlayTranRefNo VARCHAR(20))
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wAmount, wBPlayRefNo, wTranType, wIsVoid FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wRefNo, wAmount, wBPlayRefNo, wTranType, wIsVoid FROM arch.vwIOUTran AS vit WITH (nolock)
	)
	SELECT wRefNo
		,wAmount
	FROM cteAllIOUTran
	WHERE wBPlayRefNo = @pBPlayTranRefNo
		AND wTranType IN ('IO', 'CIO', 'SO')
		AND ISNULL(wIsVoid,'N') = 'N'

END



GO
