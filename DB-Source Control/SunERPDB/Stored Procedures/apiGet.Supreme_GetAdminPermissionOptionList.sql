SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

cREATE PROCEDURE [apiGet].[Supreme_GetAdminPermissionOptionList]  
AS
BEGIN		

	SELECT FunctionCode,FeatureName,SeqNo FROM dbo.SupremePermission	  WHERE IsAdminUsed='Y'
	ORDER BY SeqNo ASC


END
GO
