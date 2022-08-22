SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerByTelbCustId]
	@pCustID    AS varchar (30)
AS
BEGIN
	SELECT RowID,wAgentCodeIn,wCustCName,wTelbCustomerID 
	FROM mCustomer
	WHERE wTelbCustomerID = @pCustID
END
GO
