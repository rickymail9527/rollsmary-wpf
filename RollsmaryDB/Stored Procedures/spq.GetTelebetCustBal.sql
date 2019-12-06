SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetCustBal] (
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRid BIGINT,
	@pType VARCHAR(20),
	@pPlatform VARCHAR(20)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	;WITH cteAllTelebetCustBal AS (
		SELECT RowID, wType, wAgentCodeIn, wCustomerRid, wCurrCode, wAmount, wUpdDt FROM dbo.eTelebetCustBal AS etcb WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wType, wAgentCodeIn, wCustomerRid, wCurrCode, wAmount, wUpdDt FROM arch.vwTelebetCustBal AS vtcb WITH (nolock)
	)
	SELECT etcb.RowID,
		etcb.wType,
		etcb.wAgentCodeIn,
		etcb.wCustomerRid,
		etcb.wCurrCode,
		etcb.wAmount,
		etcb.wUpdDt
	FROM cteAllTelebetCustBal etcb
	INNER JOIN dbo.mCustomer mc ON mc.RowID = etcb.wCustomerRid
	WHERE (
			etcb.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			etcb.wCustomerRid = @pCustomerRid
			OR @pCustomerRid = 0
			)
		AND etcb.wType = @pType
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')
END
GO
