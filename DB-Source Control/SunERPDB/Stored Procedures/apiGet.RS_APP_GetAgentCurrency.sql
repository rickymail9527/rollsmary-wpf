SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentCurrency]
	/*
		@pCurrCode VARCHAR(3),
		@pToCurrCode VARCHAR(3),
		@pYearMth VARCHAR(6)
	
	*/
	

	/*		
		EXEC [apiGet].[RS_APP_GetAgentCurrency] 
	*/
AS
BEGIN
	
	SET NOCOUNT ON;

	----------------------------------------------------------------------------
	/*SELECT DISTINCT wCurrCode, wCName, wEName
	FROM RollsMary.dbo.mCurrency*/

	
	
	SELECT  DISTINCT wCurr AS wCurrCode,  wCName, wEName
	FROM [RollsMary].[dbo].[fnGetCurrList]('', '', '', '', '')
	-- WHERE wCurr <> wToCurr AND wFxRate IS NOT NULL
	




	
	
END

GO
