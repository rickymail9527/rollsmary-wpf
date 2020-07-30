SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFoodOrderPrepareList]
	/*
		PitPad FoodOrder System用
		exec spq.GetFoodOrderPrepareList 10, 'P', 80000000010003
	*/

	@pCompNo		INT,
	@pStatus		VARCHAR(1), -- P 準備中 / C 已完成
	@pFoodPrintLocSettingRID  BIGINT
AS
BEGIN
    SET NOCOUNT ON;

--DECLARE
--	@pCompNo		INT = 10,
--	@pStatus		VARCHAR(1) = 'P', -- P 準備中 / C 已完成
--	@pFoodPrintLocSettingRID  BIGINT = 80000000010003
	/*
	DECLARE @RtnResult TABLE  (
		RecType				VARCHAR(20),
		CompNo				INT,
		FoodOrderRowID		BIGINT,
		FoodOrderDtlRowID	BIGINT,
		OrderTranNo			VARCHAR(20),
		CrtTimestamp		DATETIME2(7),
		LocationName		NVARCHAR(500),
		RecStatus			VARCHAR(1),
		CategoryRID			BIGINT,
		CategoryCName		NVARCHAR(400),
		OrderItemRID		BIGINT,
		ItemName			NVARCHAR(40),
		Qty					INT,
		Amt					NUMERIC(18,4),
		Remark				NVARCHAR(50)
	)
	--*/

	DECLARE 
		@sCompNo		INT = @pCompNo,
		@sStatus		VARCHAR(1) = @pStatus,
		@sFoodPrintLocSettingRID  bigint = @pFoodPrintLocSettingRID,
		@sNow			DATETIME2(7) = dbo.fnUTC8Now()

	CREATE TABLE #sTmpFoodOrderList (
    	FoodOrderRowID		BIGINT,
		FoodOrderDtlRowID	BIGINT,
		CompNo				INT,
		OrderTranNo			VARCHAR(20),
		LocationName		NVARCHAR(500),
		RecStatus			VARCHAR(1),
		OrderItemRID		BIGINT,
		ItemName			NVARCHAR(40),
		Qty					INT,
		Amt					NUMERIC(18,4),
		Remark				NVARCHAR(50),
		CategoryCName		NVARCHAR(400),
		CategoryRID			BIGINT,
		CrtTimestamp		DATETIME2(7)
    )

	CREATE TABLE #sFoodOrderList (
		RecType				VARCHAR(20),
		CompNo				INT,
		FoodOrderRowID		BIGINT,
		FoodOrderDtlRowID	BIGINT,
		OrderTranNo			VARCHAR(20),
		CrtTimestamp		DATETIME2(7),
		LocationName		NVARCHAR(500),
		RecStatus			VARCHAR(1),
		CategoryRID			BIGINT,
		CategoryCName		NVARCHAR(400),
		OrderItemRID		BIGINT,
		ItemName			NVARCHAR(40),
		Qty					INT,
		Amt					NUMERIC(18,4),
		Remark				NVARCHAR(50)
	)

	INSERT INTO #sTmpFoodOrderList
	(
	    FoodOrderRowID,
		FoodOrderDtlRowID,
	    CompNo,
	    OrderTranNo,
	    LocationName,
	    RecStatus,
	    OrderItemRID,
	    ItemName,
	    Qty,
	    Amt,
	    Remark,
	    CategoryCName,
	    CategoryRID,
		CrtTimestamp
	)
	SELECT 
		ptfo.RowID,
		ptfod.RowID,
		ptfo.CompNo,
		ptfo.OrderTranNo,
		ptfo.LocationName,
		ptfod.RecStatus,
		ptfod.OrderItemRID,
		oi.SubCategoryCName,
		ptfod.Qty,
		ptfod.Amt,
		ptfod.Remark,
		ISNULL(ic2.CategoryCName, ic.CategoryCName) + CASE WHEN ISNULL(ic2.CategoryCName, '') = '' THEN '' ELSE ' > ' + ic.CategoryCName END,
		oi.ItemCategoryRID,
		ptfo.CrtTimestamp
	FROM dbo.PitTranFoodOrder ptfo
	INNER JOIN dbo.PitTranFoodOrderDtl ptfod
		ON ptfod.PitTranFoodOrderRID = ptfo.RowID
	INNER JOIN dbo.ItemPrintLocation AS ipl
		ON ipl.OrderItemRID = ptfod.OrderItemRID
	INNER JOIN dbo.OrderItem oi
		ON oi.RowID = ptfod.OrderItemRID
	INNER JOIN dbo.ItemCategory ic
		ON ic.RowID = oi.ItemCategoryRID
	LEFT JOIN dbo.ItemCategory ic2
		ON ic2.RowID = ic.CategoryRID
	WHERE ptfo.CompNo = @sCompNo
	AND 
		(ptfod.RecStatus = 'P'
		OR (ptfod.RecStatus = 'C' AND ptfod.UpdDT > DATEADD(DAY, -1, @sNow)))
	AND ptfod.RecStatus = @sStatus
	AND ipl.FoodPrintLocSettingRID = @sFoodPrintLocSettingRID


	INSERT INTO #sFoodOrderList
	(
	    RecType,
		CompNo,
	    FoodOrderRowID,
		FoodOrderDtlRowID,
	    OrderTranNo,
	    CrtTimestamp,
	    LocationName,
	    RecStatus,
	    CategoryRID,
	    CategoryCName,
	    OrderItemRID,
	    ItemName,
	    Qty,
	    Amt,
	    Remark
	)
	SELECT 
		'HDR',
		stfol.CompNo,
		stfol.FoodOrderRowID,
		0,
		stfol.OrderTranNo,
		stfol.CrtTimestamp,
		stfol.LocationName,
		stfol.RecStatus,
		0,
		'',
		0,
		'',
		0,
		0,
		''
	FROM #sTmpFoodOrderList stfol
	GROUP BY 
		stfol.CompNo,
        stfol.FoodOrderRowID,
        stfol.OrderTranNo,
        stfol.CrtTimestamp,
        stfol.LocationName,
        stfol.RecStatus

	INSERT INTO #sFoodOrderList
	(
	    RecType,
		CompNo,
	    FoodOrderRowID,
		FoodOrderDtlRowID,
	    OrderTranNo,
	    CrtTimestamp,
	    LocationName,
	    RecStatus,
	    CategoryRID,
	    CategoryCName,
	    OrderItemRID,
	    ItemName,
	    Qty,
	    Amt,
	    Remark
	)
	SELECT 
		'SUB',
		stfol.CompNo,
		stfol.FoodOrderRowID,
		0,
		stfol.OrderTranNo,
		stfol.CrtTimestamp,
		'',
		'',
		stfol.CategoryRID,
		stfol.CategoryCName,
		0,
		'',
		0,
		0,
		''
	FROM #sTmpFoodOrderList stfol
	GROUP BY 
		stfol.CompNo,
        stfol.FoodOrderRowID,
		--stfol.FoodOrderDtlRowID,
        stfol.OrderTranNo,
        stfol.CrtTimestamp,
        stfol.CategoryRID,
        stfol.CategoryCName

	INSERT INTO #sFoodOrderList
	(
	    RecType,
		CompNo,
	    FoodOrderRowID,
		FoodOrderDtlRowID,
	    OrderTranNo,
	    CrtTimestamp,
	    LocationName,
	    RecStatus,
	    CategoryRID,
	    CategoryCName,
	    OrderItemRID,
	    ItemName,
	    Qty,
	    Amt,
	    Remark
	)
	SELECT 
		'ITEM',
		stfol.CompNo,
		FoodOrderRowID,
		FoodOrderDtlRowID,
		stfol.OrderTranNo,
		stfol.CrtTimestamp,
		'',
		'',
		stfol.CategoryRID,
		'',
		stfol.OrderItemRID,
		stfol.ItemName,
		stfol.Qty,
		stfol.Amt,
		stfol.Remark
	FROM #sTmpFoodOrderList stfol

	
	SELECT * FROM #sFoodOrderList sfol
	ORDER BY sfol.CrtTimestamp, sfol.OrderTranNo, sfol.CategoryRID, sfol.OrderItemRID

	IF OBJECT_ID('tempdb..#sTmpFoodOrderList') IS NOT NULL
		DROP TABLE #sTmpFoodOrderList

	IF OBJECT_ID('tempdb..#sFoodOrderList') IS NOT NULL
		DROP TABLE #sFoodOrderList

END
GO
