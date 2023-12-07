SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentCurrencyFxRate]
	
	@pCurrCode VARCHAR(3),
	@pToCurrCode VARCHAR(3),
	@pYearMth VARCHAR(6),
	@pErrCode INT OUTPUT

	/*
		EXEC [apiGet].[RS_APP_GetAgentCurrencyFxRate] '', '', '202305',''
		EXEC [apiGet].[RS_APP_GetAgentCurrencyFxRate] '', 'JPY', '202305',''
	*/
AS
BEGIN
	DECLARE
		@sCurrCode VARCHAR(3) = @pCurrCode,
		@sToCurrCode VARCHAR(3) = @pToCurrCode,
		@sYearMth VARCHAR(6) = ISNULL(@pYearMth, CONVERT(VARCHAR(6), GETDATE(), 112))

	SET NOCOUNT ON;
	------------------------------------------------------------------------------------    
	SELECT  wCurr, wFxRate, wToCurr, wCName, wEName
	INTO #tmpCurrList
	FROM [RollsMary].[dbo].[fnGetCurrList](@sCurrCode, @sToCurrCode, @sYearMth, '', '')
	--WHERE wToCurr IS NOT NULL

	/*判斷有無匯率*/
	IF　NOT EXISTS(SELECT 1 FROM #tmpCurrList)
		BEGIN
			SET @pErrCode = 1018 -- ERR_CURRCODE_NOT_EXISTS			
			SELECT @pErrCode AS ErrCode
			RETURN;
		END

	------------------------------------------------------------------------------------
	SELECT *
	FROM #tmpCurrList	
	--------------------------------------------------------------------------------------
	DROP TABLE IF EXISTS #tmpCurrList

END
GO
