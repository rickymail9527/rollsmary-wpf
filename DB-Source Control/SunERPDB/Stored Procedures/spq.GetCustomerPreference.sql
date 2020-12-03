SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerPreference]
	@pCustomerRID	BIGINT = 0,
	@pCustomerID	VARCHAR(14) = '',
	@pRecStatus		CHAR(1) = 'A' -- N - All / A - Active / T - Terminate

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

DECLARE @sCustomerRID BIGINT = @pCustomerRID,
@sCustomerID VARCHAR(14) = @pCustomerID,
@sRecStatus CHAR(1) = @pRecStatus

	/*
	DECLARE @sResult TABLE (
		RowID				BIGINT, 
		CustomerRID			BIGINT, 
		CustomerID			VARCHAR(14), 
		PreferenceCode		VARCHAR(50), 
		PreferenceValue		NVARCHAR(1000), 
		RecStatus			CHAR(1), 
		CrtBy				BIGINT, 
		CrtDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
	)
	--*/

	SELECT 
		cp.RowID,
        cp.CustomerRID,
		c.CustomerID,
        cp.PreferenceCode,
        cp.PreferenceValue,
        cp.RecStatus,
        cp.CrtBy,
        cp.CrtDT,
        cp.UpdBy,
        cp.UpdDT
	FROM dbo.CustomerPreference cp
	INNER JOIN dbo.Customer c
		ON c.RowID = cp.CustomerRID
	WHERE 
		(@sCustomerID = '' OR c.CustomerID = @sCustomerID)
		AND (@sCustomerRID = 0 OR c.RowID = @sCustomerRID)
		AND (@sRecStatus = 'N' OR cp.RecStatus = @sRecStatus)
	
END


GO
