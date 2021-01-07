SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerBalChipTranDtl] (
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3)
	/*
		EXEC [spq].[GetCustomerBalChipTranDtl] '3300020031', 'CNY'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		mcb.wAgentCodeIn, 
		mcb.wCustomerRID,
		mc2.wTelbCustomerID,
		mcb.wCompNo,
		mc.wCName AS wCompCName,
		mcb.wCurrCode,
		mcb.wTelBChip,
		mcb.wChip_Store,
		mcb.wChip_Win
	FROM dbo.mCustomerBal mcb
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = mcb.wCompNo
	INNER JOIN dbo.mCustomer mc2
		ON mcb.wCustomerRID = mc2.RowID
	WHERE mcb.wAgentCodeIn = @pAgentCodeIn
		AND mcb.wCurrCode = @pCurrCode
	ORDER BY mc2.wTelbCustomerID
END
GO
