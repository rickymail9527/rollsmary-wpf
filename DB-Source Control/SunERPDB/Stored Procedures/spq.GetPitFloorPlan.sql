SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitFloorPlan] (
	/*
	版面：iPad場面平面圖

	EXEC [spq].[GetPitFloorPlan] 80, '8000000001',''
	*/
	@pCompNo INT = 0,
	@pCageCodeIn VARCHAR(14) = '',	
	@pSeatType VARCHAR(5) = 'SIT' -- SIT / STAND
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE (
		CompNo				INT, 
		CageCodeIn			VARCHAR(14),
		CageCName			NVARCHAR(30),
		TableCodeIn			VARCHAR(14),
		TableRemark			NVARCHAR(200),		-- NULL
		RoomCName			NVARCHAR(30),
		TableCName			NVARCHAR(30),
		UsagedStatus		VARCHAR(20),
		UsagedStatusCName	NVARCHAR(20),
		FloorPlanRowID		BIGINT,
		FloorPlanType		VARCHAR(50),
		FloorPlanLeft		INT,
		FloorPlanTop		INT,
		FloorPlanWidth		INT,
		FloorPlanHeight		INT,
		Rotation			INT,		
		SeatObjectId		INT,				-- NULL
		BookingCount		INT,
		CustCount			INT,
		PitTranRowID		BIGINT				-- NULL
	)
	--*/

	CREATE TABLE #sTable (
		RowID				BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		RoomCName			NVARCHAR(50),
		TableCodeIn			VARCHAR(14),
		TableCName			NVARCHAR(30),
		TableRemark			NVARCHAR(200),
		BookingCount		INT,
		CustomerCount		INT,
		UsagedStatus		VARCHAR(20),
		UsagedStatusCName	NVARCHAR(20)
	)
	CREATE CLUSTERED INDEX idx_sTable ON #sTable(RowID)
	
	;WITH cteBookingCount AS (
		SELECT
			wTableCodeIn AS TableCodeIn, 
			COUNT(*) AS BookingCount
		FROM RollsMary.dbo.eTableTran WITH (NOLOCK)
		WHERE 
			wStatus = 'O'
			AND wCompNo = @pCompNo
		GROUP BY wTableCodeIn
	),
	cteOccupiedCount AS (
		SELECT	
			pts.TableRID, 
			COUNT(pts.PitTranRID) AS CustomerCount,
			SUM(CASE WHEN OccupiedTable = 'Y' THEN 1 ELSE 0 END) AS OccupiedCount
		FROM dbo.PitTranSeat pts WITH (NOLOCK)
		INNER JOIN dbo.PitTran pt WITH (NOLOCK)
			ON pt.RowID = pts.PitTranRID
		WHERE 
			pts.RecStatus IN ('A', 'P')
			AND pt.RecStatus = 'A'
			AND pt.CompNo = @pCompNo 
			AND (@pCageCodeIn = '' OR pt.CageCodeIn = @pCageCodeIn)
		GROUP BY pts.TableRID
	)
	INSERT INTO #sTable 
	(	
		RowID,
		CompNo,
		CageCodeIn,
		RoomCName,
		TableCodeIn,
		TableCName,
		TableRemark,
		BookingCount,
		CustomerCount,
		UsagedStatus,
		UsagedStatusCName
	)
	SELECT 
		t.RowID,
		t.wCompNo,
		t.wCageCodeIn,
		t.wRoomCName,
		t.wTableCodeIn,
		t.wTableCName,
		t.wRemark,
		ISNULL(tt.BookingCount, 0) AS wBookingCount, 
		ISNULL(cwt.CustomerCount, 0) AS wCustomerCount,
		CASE 
			WHEN ISNULL(cwt.OccupiedCount, 0) <> 0 THEN 'OCC_TABLE'
			WHEN ISNULL(cwt.CustomerCount, 0) <> 0 THEN 'OCCUPIED'
			WHEN ISNULL(tt.BookingCount, 0) <> 0 THEN 'BOOKED'
			ELSE 'EMPTY' END wUsagedStatus,
		CASE 
			WHEN ISNULL(cwt.OccupiedCount, 0) <> 0 THEN N'包枱'
			WHEN ISNULL(cwt.CustomerCount, 0) <> 0 THEN N'使用中'
			WHEN ISNULL(tt.BookingCount, 0) <> 0 THEN N'已預訂'
			ELSE N'閒置' END wUsagedStatusCName
	FROM RollsMary.dbo.mTable t WITH (NOLOCK)
	LEFT JOIN cteBookingCount tt 
		ON tt.TableCodeIn = t.wTableCodeIn
	LEFT JOIN cteOccupiedCount cwt 
		ON t.RowID = cwt.TableRID
	WHERE 
		(t.wCompNo = @pCompNo OR @pCompNo = 0)
		AND (t.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '' )
		AND t.wStatus = 'O'
	
	;WITH ctePitTran AS (
		SELECT 
			pt.RowID AS PitTranRowID,
			pts.TableRID,
			pts.SeatType,
			pts.OccupiedTable,
			pts.SeatID
		FROM dbo.PitTran pt WITH (NOLOCK)
		INNER JOIN dbo.PitTranSeat pts WITH (NOLOCK)
			ON pts.PitTranRID = pt.RowID
		WHERE 
			pt.RecStatus = 'A'		-- 在場
			AND pts.RecStatus IN ('A', 'P')	-- 最新
			AND (pt.CompNo = @pCompNo OR @pCompNo = 0)
			AND (pt.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
			AND (pts.SeatType = @pSeatType OR @pSeatType = '')
	),
	ctePitCount AS (
		SELECT 
			cpt.TableRID,
			COUNT(*) AS CustCount
		FROM ctePitTran cpt
		GROUP BY 
			cpt.TableRID
	)
	SELECT 
		t.CompNo,
		t.CageCodeIn,
		cg.wCName AS CageCName,
		t.TableCodeIn,
		t.TableRemark,
		t.RoomCName,		
		t.TableCName,
		t.UsagedStatus,			-- 枱 status
		t.UsagedStatusCName,	-- 枱 status中文
		ISNULL(fp.RowID, 0) AS FloorPlanRowID,		
		CASE WHEN ISNULL(fp.wType, '') = '' THEN 'PLACE_TABLE' ELSE fp.wType END AS FloorPlanType,
		CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE' THEN ISNULL(fp.wLeft,0) ELSE 0 END AS FloorPlanLeft,
		CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE' THEN ISNULL(fp.wTop,0) ELSE 0 END AS FloorPlanTop,
		ISNULL(fp.wWidth, 0) AS FloorPlanWidth,
		ISNULL(fp.wHeight, 0) AS FloorPlanHeight,
		ISNULL(fp.wRotation, 0) AS Rotation,
		fp.wObjectId AS SeatObjectId,
		ISNULL(t.BookingCount, 0) AS BookingCount,
		ISNULL(cpc.CustCount, 0) AS CustCount,
		cpt.PitTranRowID
	FROM #sTable t
	INNER JOIN RollsMary.dbo.mFloorPlan fp WITH (NOLOCK)
		ON t.RowID = fp.wRefRID
	INNER JOIN RollsMary.dbo.mCompany c WITH (NOLOCK)
		ON c.wCompNo = t.CompNo
	INNER JOIN RollsMary.dbo.mCage cg WITH (NOLOCK)
		ON cg.wCageCodeIn = t.CageCodeIn
	LEFT JOIN ctePitTran cpt
		ON fp.wRefRID = cpt.TableRID
		AND fp.wObjectId = cpt.SeatID
	LEFT JOIN ctePitCount cpc
		ON t.RowID = cpc.TableRID
	WHERE 
		fp.wStatus = 'O'
	ORDER BY 
		t.TableCodeIn,
		SeatObjectId


	IF OBJECT_ID('tempdb..#sTable') IS NOT NULL 
		DROP TABLE #sTable
END





GO
