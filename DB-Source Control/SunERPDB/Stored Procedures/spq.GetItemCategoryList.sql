SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetItemCategoryList]
/*
	Description:
	************
	點餐 分類List
	

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetItemCategoryList] 10
	*/
    
	@pCompNo INT = 0 -- 0: 拎共用分類 , not 0 : -- 共用分類 + 該場管的分類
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
	@sCompNo INT = @pCompNo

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
	(ic.CompNo = @sCompNo OR ic.CompNo = 0) -- 共用分類 + 分類 / 共用分類
	AND 
	ic.RecStatus = 'A'
	ORDER BY ic.CompNo desc
	

END
GO
