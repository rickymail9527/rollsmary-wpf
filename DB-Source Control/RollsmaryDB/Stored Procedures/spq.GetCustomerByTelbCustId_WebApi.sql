SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerByTelbCustId_WebApi] (
	@pCustID AS VARCHAR(30)
	/*
		exec [spq].[GetCustomerByTelbCustId_WebApi] '00109100328'
	*/
	)
AS
SET NOCOUNT ON;

BEGIN
	SET @pCustID = ISNULL(@pCustID, '');

	SELECT c.RowID,
		c.wAgentCodeIn,
		ma.wAgentCode,
		ma.wAgentCode_Old,
		c.wTelbCustomerID,
		c.wIsTelbPremiumAcc,
		c.wTelbPw
	FROM mCustomer c
	INNER JOIN dbo.mAgent ma
		on ma.wAgentCodeIn = c.wAgentCodeIn
	WHERE c.wIsTelbet = 'Y'
		AND c.wStatus = 'A'
		AND (
			c.wTelbCustomerID = @pCustID
			OR c.wTelbCustomerNumID = @pCustID
			)

END
GO
