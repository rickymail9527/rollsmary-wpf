SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_CheckActionCode]
(
	@pActionCode VARCHAR(64)
)
AS
BEGIN
	SET NOCOUNT ON;	
	
	SELECT 
		TOP 1
		mu.RowID AS wUsrRid, 
		mu.wCompNo, 
		ISNULL(mu.wCName, mu.wName) AS wDisplayName,
		mu.wLineGrp,
		mu.wTitle 
	FROM dbo.mUsr mu
	WHERE mu.wActionCode = @pActionCode
	AND mu.wStatus = 'ACTIVE'
END





GO
