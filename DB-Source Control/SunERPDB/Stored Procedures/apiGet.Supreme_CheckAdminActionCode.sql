SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[Supreme_CheckAdminActionCode] 
(
	@pActionCode VARCHAR(64),
	@pFunctionCode 	 VARCHAR(100)
)
AS
BEGIN
	SET NOCOUNT ON;	

	SELECT TOP 1 mu.RowID UserRID FROM RollsMary.dbo.mUsr mu 
	INNER JOIN dbo.SupremeAdminPermission sap ON sap.UserRid=mu.RowID 
	WHERE sap.FunctionCode=@pFunctionCode AND mu.wActionCode=@pActionCode AND sap.RecStatus='A'




	
END




GO
