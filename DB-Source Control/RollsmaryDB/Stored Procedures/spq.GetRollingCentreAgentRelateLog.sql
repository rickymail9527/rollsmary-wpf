SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreAgentRelateLog]
	@pBatchGuid		VARCHAR(30) 
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	SELECT 
		rio.RowID,
        rio.wBatchGuid,
        rio.wCurDateTime,
        rio.wUpdBy,
        rio.wAuthBy,
        rio.wLogData,
		ISNULL(ur.wUsrId,'') AS wUpdByUsrId,
		ISNULL(ur.wCName,'') AS wUpdByCName,
		ISNULL(ar.wUsrId,'') AS wAuthByUsrId,
		ISNULL(ar.wCName,'') AS wAuthByCName
	FROM dbo.eRollingCentreAgentRelateLog rio
		LEFT JOIN dbo.mUsr ur
		ON rio.wUpdBy = ur.RowID
		LEFT JOIN dbo.mUsr ar
		ON rio.wAuthBy = ar.RowID
	WHERE 
		@pBatchGuid = rio.wBatchGuid

END


GO
