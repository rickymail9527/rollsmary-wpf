SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranFoodOrderSettingCompList]

/*
			exec [spq].[GetPitTranFoodOrderSettingCompList]
			點餐 -- 點餐設定
			OP: 37645
*/

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	/*
	DECLARE @sResult TABLE (
		CompNo				INT, 
		CompCName			NVARCHAR(30),
		PrintCount			INT,
		DishCount			INT,
		CanEditPrintLoc		CHAR(1)
	)
	--*/

	--RecStatus   R - 已拒絕   P - 跟進中    T-  已取消     C - 已完成

	CREATE TABLE #sCompList(
	CompNo				INT, 
	CompCName			NVARCHAR(30),
	SortSeq			INT
	)
	
	CREATE TABLE #sOrderItem (
	DishCount		INT,
	CompNo			INT
	)

	INSERT INTO #sCompList
	(
	    CompNo,
	    CompCName,
		SortSeq
	)
	SELECT mc.wCompNo, mc.wCName, mc.wSortSeq
	FROM RollsMary.dbo.mCompany AS mc
	WHERE mc.wStatus = 'A'

	--加共用 COMP = 0
	INSERT INTO #sCompList
	(
	    CompNo,
	    CompCName
	)
	VALUES
	(   0,  -- CompNo - int
	    N'共用' -- CompCName - nvarchar(30)
	    )

	INSERT INTO #sOrderItem
	(
	    DishCount,
	    CompNo
	)
	SELECT COUNT(lui.RowID) AS DishCount, ic.CompNo FROM dbo.OrderItem AS lui
	INNER JOIN dbo.ItemCategory AS ic
	ON lui.ItemCategoryRID = ic.RowID
	INNER JOIN #sCompList AS scl
	ON scl.CompNo = ic.CompNo
	GROUP BY ic.CompNo
	
	DECLARE @sShareDishCount INT = 0
	SELECT @sShareDishCount = soi.DishCount FROM #sOrderItem AS soi
	WHERE soi.CompNo = 0

	SELECT mc.CompNo, 
	mc.CompCName, 
	SUM((CASE WHEN fpls.RowID IS NOT NULL THEN 1 ELSE 0 END)) AS PrintCount, 
	CASE WHEN mc.CompNo = 0 THEN ISNULL(coi.DishCount, 0) ELSE ISNULL(coi.DishCount, 0) + @sShareDishCount END AS DishCount,
	CASE WHEN mc.CompNo = 0 THEN 'N' ELSE 'Y' END AS CanEditPrintLoc
	FROM #sCompList AS mc
	LEFT JOIN dbo.FoodPrintLocSetting AS fpls
	ON mc.CompNo = fpls.CompNo
	LEFT JOIN #sOrderItem AS coi
	ON coi.CompNo = mc.CompNo
	GROUP BY mc.CompNo, mc.CompCName, coi.DishCount, mc.SortSeq
	ORDER BY mc.SortSeq

   	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL 
		DROP TABLE #sCompList
   	IF OBJECT_ID('tempdb..#sOrderItem') IS NOT NULL 
		DROP TABLE #sOrderItem
END

GO
