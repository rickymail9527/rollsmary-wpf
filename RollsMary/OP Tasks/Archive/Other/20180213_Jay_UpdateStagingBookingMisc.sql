USE [CRM]
GO

DECLARE	@return_value int

EXEC	@return_value = [util].[RecalStgBookingMisc]
		@pItemCd = N'CUST_NAME'

SELECT	'Return Value' = @return_value

GO
