SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetItemCategory_ByRowID]
/*
	Description:
	************
	點餐 分類 popup
	

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetItemCategory_ByRowID] 100000002
	*/
    
	@pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		CategoryRID			BIGINT, 
		CompNo				INT, 
		CategoryCName		NVARCHAR(40), 
		CategoryEName		VARCHAR(50), 
		FreeItem			CHAR(1), 
		CategoryLevel		BIGINT, 
		RecStatus			CHAR(1), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
	)
	*/


	DECLARE 
	@sRowID BIGINT = @pRowID

	SELECT 
	ic.RowID,
    ic.CategoryRID,
    ic.CompNo,
    ic.CategoryCName,
    ic.CategoryEName,
    ic.FreeItem,
    ic.CategoryLevel,
    ic.RecStatus,
    ic.UpdBy,
    ic.UpdDT
	FROM dbo.ItemCategory AS ic
	WHERE
	ic.RowID = @sRowID 

	

END
GO
