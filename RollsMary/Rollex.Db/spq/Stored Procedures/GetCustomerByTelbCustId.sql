CREATE PROCEDURE [spq].[GetCustomerByTelbCustId]
	@pCustID    AS varchar (30)
AS
BEGIN
	SELECT RowID,wAgentCodeIn,wCustCName,wTelbCustomerID 
	FROM mCustomer
	WHERE wTelbCustomerID = @pCustID
END
