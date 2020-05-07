SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE  [apiGet].[SC_GetBTMRequest]
(	

	@pRequestID	bigint
)
AS
BEGIN
	SET NOCOUNT ON


	DECLARE @sRequest BIGINT = @pRequestID

	------------------------------------------------

	SELECT dtl.wQueryStr FROM dbo.eApiAuthTran aat
	INNER JOIN dbo.eApiAuthTranDtl dtl
	ON aat.RowID = dtl.wRefRowID
	AND dtl.wProcessID = 'REQUEST'
	WHERE aat.RowID = @sRequest
	AND aat.wStatus = 'O'
END

GO
