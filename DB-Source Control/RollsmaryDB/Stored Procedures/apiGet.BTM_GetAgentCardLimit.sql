SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[BTM_GetAgentCardLimit]
(
    -- exec [apiGet].[BTM_GetAgentCardLimit] '1000010180'

    @pAgentCodeIn VARCHAR(14) -- (必填)
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sAgentCardLimitAmt NUMERIC(18,4) = 0

	;WITH cteAllACCreditTran AS (
	   SELECT eacct.wCreditAmt, eacct.wCardCodeIn, eacct.wYear, eacct.wMonth FROM dbo.eAgentCardCreditTran AS eacct
	)
	SELECT TOP 1 @sAgentCardLimitAmt = ISNULL(mac.wCreditAmt, 0) +
		ISNULL((SELECT TOP 1 wCreditAmt FROM cteAllACCreditTran WHERE wCardCodeIn = mac.wCardCodeIn ORDER BY (wYear + wMonth) DESC),0)
	FROM
		mAgentCard mac
	WHERE mac.wStatus = 'A'
	AND mac.wType = '3'
	AND mac.wAgentCodeIn =  @pAgentCodeIn

	SELECT @sAgentCardLimitAmt AS wAgentCardLimitAmt

END;
GO
