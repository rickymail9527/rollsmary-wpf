SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[RS_APP_SetMthEndInfo]
(
	@pAgentCodeInFrom AS VARCHAR(14),
	@pErrCode INT OUTPUT,
	@pErrMsg nvarchar(2000) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE 
		@sYearMthNow varchar(6) = CONVERT(varchar(6), GetDate(),112)

	--Try One
	EXEC [RollsMary].[spa].[SetMthEndInfo] 
	@pCompNo = 10, 
	@pYearMth = @sYearMthNow, 
	@pAgentCodeIn = @pAgentCodeInFrom, 
	@pLineGrp = N'', 
	@pTranType = 'H', 
	@pIsSummary = 'Y', 
	@pCreateRec = 'Y', 
	@pTryRunMode = '1', 
	@pLocationGrp = 'ALL',
	@pGlobalPointFxRate = 1.000000,
	@pFxRate_ForeignToHKD = 0.000000,
	@pCurrFxRateLst = NULL,
	@pUpdBy = 1000000000,
	@pRtnCode = @pErrCode OUTPUT,
	@pErrMessage = @pErrMsg OUTPUT
	
END


GO
