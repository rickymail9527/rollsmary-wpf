SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetTelebetCustomerByAgentCodeIn]
/*
	版面: API
*/
(
    @pAgentCodeIn VARCHAR(14),
	@pPlatform VARCHAR(20),
    @pTotTelbCustCnt INT = 0 OUTPUT
	/*
	DECLARE @pTotTelbCustCnt NUMERIC(18, 4);
	EXEC [apiGet].[SCM_GetTelebetCustomerByAgentCodeIn] @pAgentCodeIn = '1000048634',                        -- varchar(14)
	                                                @pTotTelbCustCnt = @pTotTelbCustCnt OUTPUT -- numeric(18, 4)

	select @pTotTelbCustCnt
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT @pTotTelbCustCnt = COUNT(1) 
	FROM RollsMary.dbo.mCustomer mc
	WHERE mc.wIsTelbet = 'Y'
		AND mc.wAgentCodeIn = @pAgentCodeIn
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')

	SELECT mc.RowID,
		ISNULL(mc.wTelbCustomerID, '') AS TelbCustomerID,
		mc.wStatus AS CustStatus
	FROM RollsMary.dbo.mCustomer mc
	WHERE mc.wIsTelbet = 'Y'
		AND mc.wAgentCodeIn = @pAgentCodeIn
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')

END
GO
