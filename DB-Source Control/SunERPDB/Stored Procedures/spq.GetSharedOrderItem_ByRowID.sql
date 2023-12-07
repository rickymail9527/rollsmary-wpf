SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSharedOrderItem_ByRowID]
/*
	Description:
	************
	點餐 -- 菜品 popup 睇共用菜品時CALL

	Remarks: 
	********
	@pCompNo = 0  共用菜品頁面 CALL
	@pCompNo not 0  各場館EDIT 共用菜品 PRINT LOCATION 時CALL
	
	Example Execution:
	******************
	exec [spq].[GetSharedOrderItem_ByRowID] 10000000010007, 10
	*/
    @pRowID BIGINT,
	@pCompNo INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID					BIGINT, 
		CompNo					INT, -- Update SetOrderItemAction 用
		FoodPrintLocSettingRID	BIGINT, -- 打印地點
		ItemCategoryRID			BIGINT, -- 分類 
		ItemCategoryLowerRID	BIGINT, -- 第二層分類  (如有)
		SubCategoryCName		NVARCHAR(100),  -- 菜品名
		SubCategoryEName		VARCHAR(100),  -- 英文
		Amt						NUMERIC(18,4),  -- 價格
		ServiceCharge			INT,  -- 服務費
		ItemChoiceRID			BIGINT,  
		RecStatus				CHAR(1), -- 狀態
		UpdBy					BIGINT, 
		UpdDT					DATETIME2(7)
	)

	Select * from @sResult
	RETURN;
	*/
	
	DECLARE 
	@sRowID BIGINT = @pRowID,
	@sCompNo INT = @pCompNo



	SELECT
    oi.RowID,
	ISNULL(ipl.CompNo, 0 ) AS CompNo,
	ISNULL(ipl.FoodPrintLocSettingRID, 0) AS FoodPrintLocSettingRID,
	CASE WHEN icu.RowID IS NOT NULL THEN icu.RowID ELSE oi.ItemCategoryRID END AS ItemCategoryRID,
	CASE WHEN icu.RowID IS NOT NULL THEN oi.ItemCategoryRID ELSE 0 END AS ItemCategoryLowerRID,
    oi.SubCategoryCName,
    oi.SubCategoryEName,
    oi.Amt,
    oi.ServiceCharge,
    oi.ItemChoiceRID,
    oi.RecStatus,
    oi.UpdBy,
    oi.UpdDT
	FROM dbo.OrderItem AS oi
	LEFT JOIN dbo.ItemPrintLocation AS ipl
		ON oi.RowID = ipl.OrderItemRID 
			AND ipl.CompNo = @sCompNo
	LEFT JOIN dbo.ItemCategory AS ic
		ON oi.ItemCategoryRID = ic.RowID
	LEFT JOIN dbo.ItemCategory AS icu -- (join upperlevel if any)
		ON ic.CategoryRID = icu.RowID
	WHERE
    oi.RowID = @sRowID
	
	


END
GO
