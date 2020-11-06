SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerExt_ByCustomerRID]
	@pCustomerRID	BIGINT = 0

	/*
	OP 37002 管理實名客人 -- contact info
	exec [spq].[GetCustomerExt_ByCustomerRID] 28000000064573
	*/

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

DECLARE @sCustomerRID BIGINT = @pCustomerRID

	/*
	DECLARE @sResult TABLE (
		RowID - bigint
		CustomerRID - bigint
		CrtTimestamp - datetime2(7)
		ExtType - varchar(30)
		ExtValue - nvarchar(200)
	)
	--*/

SELECT ce.RowID,
       ce.CustomerRID,
       ce.CrtTimestamp,
       ce.ExtType,
       ce.ExtValue FROM dbo.CustomerExt AS ce
WHERE ce.CustomerRID = @sCustomerRID



END

GO
