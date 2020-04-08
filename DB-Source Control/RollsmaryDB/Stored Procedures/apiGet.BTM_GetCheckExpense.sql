SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[BTM_GetCheckExpense]
(	
	-- exec [apiGet].[GetBTMCheckExpense] '99000000010299'

	@pRequestID		bigint		
)
AS
BEGIN
	SET NOCOUNT ON
	SELECT TOP(1) wProcessID 
	FROM dbo.eApiAuthTranDtl AS eaatd 	
	WHERE wRefRowID=@pRequestID  
	ORDER BY eaatd.wStartDateTime DESC ;

END
GO
