SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerChipTranInfo] (
	@pAgentCodeIn VARCHAR(14)

	/*
	EXEC [spq].[GetCustomerChipTranInfo] '1000010180'
	EXEC [spq].[GetCustomerChipTranInfo] '1000048634'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllTelebetCustBal AS (
		SELECT RowID, wCustomerRid, wCurrCode, wType, wAgentCodeIn, wAmount FROM dbo.eTelebetCustBal AS etcb WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wCustomerRid, wCurrCode, wType, wAgentCodeIn, wAmount FROM arch.vwTelebetCustBal AS vtcb WITH (nolock)
	),cteCustomerChipTran AS (
		SELECT mcb.wCurrCode,
		       SUM(mcb.wTelBChip) AS wTelBChip
		FROM dbo.mCustomerBal mcb
		WHERE mcb.wAgentCodeIn = @pAgentCodeIn
		GROUP BY mcb.wCurrCode
	),
	cteCustomerBal AS (
		SELECT etcb.wCustomerRid,
			etcb.wCurrCode,
			CASE WHEN (SUM(CASE WHEN etcb.wType IN ('WIN_LOSS', 'LIVE_WIN_LOSS') THEN wAmount ELSE 0 END) < 0) 
				 THEN 0 
				 ELSE SUM(CASE WHEN etcb.wType IN ('WIN_LOSS', 'LIVE_WIN_LOSS') THEN wAmount ELSE 0 END) 
			END AS wCustWallet
		FROM cteAllTelebetCustBal etcb
		WHERE etcb.wAgentCodeIn = @pAgentCodeIn
		GROUP BY etcb.wCustomerRid,
			etcb.wCurrCode
	),
	cteCustCurrBal AS (
		SELECT ccb.wCurrCode,
			SUM(ccb.wCustWallet) AS wCustWallet
		FROM cteCustomerBal ccb
		GROUP BY ccb.wCurrCode

	)
	SELECT mc.wCurrCode,
           ccct.wTelBChip ,
           cccb.wCustWallet
	FROM dbo.mCurrency mc
	LEFT JOIN cteCustomerChipTran ccct
		ON ccct.wCurrCode = mc.wCurrCode
	LEFT JOIN cteCustCurrBal cccb
		ON cccb.wCurrCode = mc.wCurrCode
	WHERE ccct.wTelBChip IS NOT NULL
		OR cccb.wCustWallet IS NOT NULL
END
GO
