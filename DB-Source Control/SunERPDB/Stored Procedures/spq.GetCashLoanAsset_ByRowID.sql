SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanAsset_ByRowID]
/*

*/
(
	-- exec [spq].[GetCashLoanAsset_ByRowID] 10000000010001
	@pRowID   AS BIGINT
)
AS
BEGIN 
	SET NOCOUNT ON;

    
	DECLARE @sRowID BIGINT = @pRowID
	
	/*
		CREATE TABLE @resultTable (
			RowID bigint, 
			ContactRID bigint, 		
			RecType	varchar(20),
			RecDate Date,  
			RecStartDate Date,
			RecRemark NVARCHAR(2000), 
			UpdBy BIGINT, 
			UpdDT DATETIME2(7)
		)

	*/
	SELECT clcd.RowID,
           clcd.ContactRID,
           clcd.RecType,
           clcd.RecDate,
           clcd.RecStartDate,
           clcd.RecRemark,
           clcd.UpdBy,
           clcd.UpdDT FROM dbo.CashLoanContactDtl AS clcd
	WHERE clcd.RowID = @sRowID AND
	clcd.RecType = 'ASSET' 
END 

GO
