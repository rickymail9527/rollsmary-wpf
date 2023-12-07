SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOrderItemList]
/*
	Description:
	************
	點餐 -- 菜品list


	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetOrderItemList] 10
	*/
    @pCompNo INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		CompNo				INT, -- for frontend 睇 共用FLAG
		SubCategoryCName	NVARCHAR(100),	-- 菜品名
		SubCategoryEName	VARCHAR(100),	-- 英文
		Amt					NUMERIC(18,4),	-- 價格
		ServiceCharge		INT,			-- 服務費
		CategoryDisplay		NVARCHAR(100),  -- 分類
		RecStatus			CHAR(1)			-- 狀態
	)

	select * from @sResult
	RETURN;
	*/
	

	DECLARE 
	@sCompNo INT = @pCompNo


	SELECT
	oi.RowID,
	ic.CompNo,
    oi.SubCategoryCName,
    oi.SubCategoryEName,
    oi.Amt,
    oi.ServiceCharge,
	CASE WHEN icu.RowID IS NOT NULL THEN 
	icu.CategoryCName + N'>' + ic.CategoryCName
	ELSE
	ic.CategoryCName
	END AS CategoryDisplay,
    oi.RecStatus
	FROM dbo.OrderItem AS oi
	INNER JOIN dbo.ItemCategory AS ic
		ON oi.ItemCategoryRID = ic.RowID
	LEFT JOIN dbo.ItemCategory AS icu -- (join upperlevel if any)
		ON ic.CategoryRID = icu.RowID
	WHERE
	(ic.CompNo = @sCompNo OR ic.CompNo = 0)
	ORDER BY ic.CompNo DESC

	


END
GO
