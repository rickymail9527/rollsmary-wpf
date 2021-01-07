SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetItemCategoryComboList]
/*
	Description:
	************
	點餐 分類 Combo List
	

	Remarks: 
	********
	分類1 EXAMPLE
	exec [spq].[GetItemCategoryComboList] 10, 0

	分類2 EXAMPLE
	用分類1 既ROWID 入CategoryRID
	exec [spq].[GetItemCategoryComboList] 10, 100000001
	
	Example Execution:
	******************
	exec [spq].[GetItemCategoryComboList] 10, 100000001
	*/
    
	@pCompNo INT,
	@pCategoryRID BIGINT = 0 -- 0: 拎第一層既 分類, not 0 : 拎某第一層既 第二層分類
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
		CategoryLevel		BIGINT
	)
	*/


	DECLARE 
	@sCompNo INT = @pCompNo,
	@sCategoryRID BIGINT = @pCategoryRID

	SELECT 
	ic.RowID,
    ic.CategoryRID,
    ic.CompNo,
    ic.CategoryCName,
    ic.CategoryEName,
    ic.FreeItem,
    ic.CategoryLevel
	FROM dbo.ItemCategory AS ic
	WHERE
	ic.CompNo = @sCompNo
	AND
	ic.CategoryRID = @sCategoryRID 
	AND 
	ic.RecStatus = 'A'
	


END
GO
