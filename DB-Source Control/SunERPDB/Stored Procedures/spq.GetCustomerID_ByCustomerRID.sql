SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerID_ByCustomerRID]
	@pCustomerRID	BIGINT = 0

	/*
	OP 37002 管理實名客人
	exec [spq].[GetCustomerID_ByCustomerRID] 28000000064573
	*/

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

DECLARE @sCustomerRID BIGINT = @pCustomerRID

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		CustomerRID		BIGINT, 
		CrtTimestamp	DATETIME2(7), 
		IDType			VARCHAR(10), 
		IDNo			VARCHAR(30), 
		IDNationality	VARCHAR(3), 
		IDName			NVARCHAR(50), 
		RecStatus		CHAR(1)
	)
	--*/


	SELECT ci.RowID,
           ci.CustomerRID,
           ci.CrtTimestamp,
           ci.IDType,
           ci.IDNo,
           ci.IDNationality,
           ci.IDName,
           ci.RecStatus
		   FROM dbo.CustomerID AS ci		  
		   WHERE ci.CustomerRID = @sCustomerRID
		   AND ci.RecStatus = 'A'

END

GO
