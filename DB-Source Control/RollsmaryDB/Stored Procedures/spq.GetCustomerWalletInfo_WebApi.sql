SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerWalletInfo_WebApi] (
	@pAgentCodeIn	VARCHAR(14),
	@pCustomerRid	BIGINT,
	@pCurrCode		VARCHAR(3),
	@pType			VARCHAR(20)

	/*
	EXEC [spq].[GetCustomerWalletInfo] '1000010180', 0, ''
	EXEC [spq].[GetCustomerWalletInfo] '1000048634', 0, ''
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllTelebetCustBal AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wCurrCode, wAmount, wType FROM dbo.eTelebetCustBal AS etcb WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCustomerRid, wCurrCode, wAmount, wType FROM arch.vwTelebetCustBal AS vtcb WITH (nolock)
	)
	SELECT etcb.wAgentCodeIn,
		etcb.wCustomerRid,
		mc.wTelbCustomerID,
		etcb.wCurrCode,
		etcb.wAmount
	FROM cteAllTelebetCustBal etcb
	INNER JOIN dbo.mCustomer mc
		ON mc.RowID = etcb.wCustomerRid
	WHERE (
			etcb.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			etcb.wCustomerRid = @pCustomerRid
			OR @pCustomerRid = 0
			)
		AND (
			etcb.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
			)
		AND (
			etcb.wType = @pType
			OR @pType = ''
			)
		AND etcb.wType IN ('WIN_LOSS', 'LIVE_WIN_LOSS')
		AND etcb.wAmount <> 0
		AND mc.wStatus = 'A'
	ORDER BY mc.wTelbCustomerID

END
GO
