SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SupremeApp_GetSupremeLookUp]
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT 
        lui.RecType,
        lui.RecCode,
        lui.SeqNo,
        lui.Title        
	FROM dbo.LookUpItem lui
	WHERE 
		lui.RecType = 'SUPREME_APP_TERMTYPE'
		AND lui.RecStatus = 'A'
	ORDER BY 
		lui.RecType, lui.SeqNo
END
GO
