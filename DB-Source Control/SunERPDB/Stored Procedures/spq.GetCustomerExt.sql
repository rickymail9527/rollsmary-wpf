SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerExt]
	@pCustomerID	VARCHAR(14) = '',
	@pExtType		VARCHAR(30) = ''

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

DECLARE @sCustomerID VARCHAR(14) = @pCustomerID,
@sExtType VARCHAR(30) = @pExtType
	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		CustomerRID		BIGINT, 
		CustomerID		VARCHAR(14),
		CrtTimestamp	DATETIME2(7), 
		ExtType			VARCHAR(30), 
		ExtValue		NVARCHAR(200), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
	)
	--*/

	SELECT 
		ce.RowID,
        ce.CustomerRID,
		c.CustomerID,
        ce.CrtTimestamp,
        ce.ExtType,
        ce.ExtValue,
        ce.UpdBy,
        ce.UpdDT
	FROM dbo.CustomerExt ce
	INNER JOIN dbo.Customer c
		ON c.RowID = ce.CustomerRID
	WHERE 
		(@sCustomerID = '' OR c.CustomerID = @sCustomerID)
		AND (@sExtType = '' OR ce.ExtType = @sExtType)
	
END

GO
