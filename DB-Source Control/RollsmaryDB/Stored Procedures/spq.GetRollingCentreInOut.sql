SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreInOut]
	@pBatchGuid		VARCHAR(30) 
	,@pTranNo		VARCHAR(14)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	SELECT 
		rio.RowID,
		rio.wCurDateTime,
        rio.wBatchGuid,
		rio.wTranNo,
        rio.wInOutType,
        rio.wAmount,
        rio.wRemark,
        rio.wUpdDt,
        rio.wUpdBy,
        rio.wStatus,
		ur.wCName AS wUpdByCName
	FROM dbo.eRollingCentreInOut rio
		INNER JOIN dbo.mUsr ur
		ON rio.wUpdBy = ur.RowID
	WHERE 
		@pBatchGuid = rio.wBatchGuid
		AND (ISNULL(@pTranNo,'') = '' OR rio.wTranNo = @pTranNo )
		AND rio.wStatus = 'A'

END


GO
