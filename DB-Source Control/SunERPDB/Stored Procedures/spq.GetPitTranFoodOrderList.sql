SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranFoodOrderList]

/*
			exec [spq].[GetPitTranFoodOrderList] 80 ,'8000000001', 0 , 'DEFAULT'
	*/

	@pCompNo		INT,
	@pCageCodeIn	varchar(14), 
	@pFollowBy		BIGINT,
	@pSort			VARCHAR(20)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo INT = @pCompNo,
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
    @sFollowBy BIGINT = @pFollowBy,
	@sSort VARCHAR(20) = @pSort

	SET @sSort = ISNULL(@sSort, 'DEFAULT');

	/*
	DECLARE @sResult TABLE (
		RowID				BIGINT, 
		AgentCodeDisplay	NVARCHAR(400),
		OrderTranNo			varchar(20), 
		Qty					INT,
		LocationName		NVARCHAR(500), -- updated on 16/04/2020
		RecStatus			CHAR(1), 
		UpdDT				DATETIME2(7),
		OrderUpdDT			DATETIME2(7)
	)
	--*/

	--RecStatus   R - 已拒絕   P - 跟進中    T-  已取消     C - 已完成

	CREATE TABLE #sDataList(
		RowID				BIGINT, 
		AgentCodeDisplay	NVARCHAR(400),
		OrderTranNo			varchar(20), 
		Qty					INT,
		LocationName		NVARCHAR(500), -- updated on 16/04/2020
		RecStatus			CHAR(1), 
		UpdDT				DATETIME2(7),
		OrderUpdDT			DATETIME2(7)
	)

	DECLARE
	@sNow		DATETIME2(7) = dbo.fnUTC8Now();

	;WITH cteOrderQty AS (
		SELECT COUNT(ptdo.RowID) AS Qty , ptdod.PitTranFoodOrderRID
		FROM dbo.PitTranFoodOrderDtl ptdod
		INNER JOIN dbo.PitTranFoodOrder ptdo ON ptdo.RowID = ptdod.PitTranFoodOrderRID
		WHERE ptdo.CompNo = @sCompNo AND ptdo.CageCodeIn = @sCageCodeIn AND (ptdo.UpdBy = @sFollowBy OR @sFollowBy = 0)
		GROUP BY ptdod.PitTranFoodOrderRID
	)    
	INSERT INTO #sDataList
	(
	    RowID,
	    AgentCodeDisplay,
	    OrderTranNo,
	    Qty,
	    LocationName,
	    RecStatus,
	    UpdDT,
		OrderUpdDT
	)
	SELECT 
		ptdo.RowID,
		ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END,
		ptdo.OrderTranNo,
		ISNULL(coq.Qty, 0),
		ptdo.LocationName,  -- updated on 16/04/2020
		ptdo.RecStatus,
		ptdo.UpdDT,
		ptdo.CrtTimestamp
	FROM dbo.PitTranFoodOrder ptdo
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ptdo.AgentCodeIn
	LEFT JOIN cteOrderQty coq 
		ON coq.PitTranFoodOrderRID = ptdo.RowID
	WHERE 
		ptdo.CompNo = @sCompNo
		AND ptdo.CageCodeIn = @sCageCodeIn
		AND (ptdo.UpdBy = @sFollowBy OR @sFollowBy = 0)
  

  	;WITH cteExpiredRequest AS (
		SELECT sdl.RowID FROM #sDataList sdl
		WHERE sdl.UpdDT < DATEADD(DAY, -1, @sNow) AND (sdl.RecStatus = 'T' OR sdl.RecStatus = 'C' OR sdl.RecStatus = 'R')
	)	
	DELETE sdl
	FROM #sDataList sdl
	INNER JOIN cteExpiredRequest cer
		ON cer.RowID = sdl.RowID

	;WITH cteResult AS (
		SELECT
			CASE @sSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY OrderTranNo DESC)
			WHEN 'DATE' THEN
				ROW_NUMBER() OVER (ORDER BY UpdDT DESC)
			ELSE 
				ROW_NUMBER() OVER (ORDER BY RowID)
			END AS wRowNum,
			sdl.*
		FROM #sDataList sdl
	)
	SELECT 
        sdl.RowID ,
        sdl.RecStatus,
        sdl.LocationName,
        sdl.Qty,
        sdl.OrderTranNo,
        sdl.AgentCodeDisplay,       
		sdl.UpdDT,
		sdl.OrderUpdDT
	FROM cteResult sdl
	ORDER BY sdl.wRowNum

   	IF OBJECT_ID('tempdb..#sCustomerPosition') IS NOT NULL 
		DROP TABLE #sCustomerPosition

END





GO
