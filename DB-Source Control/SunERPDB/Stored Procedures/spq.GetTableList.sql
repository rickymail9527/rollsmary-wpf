SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTableList]
/*
	Description:
	************
	查數易APPS連接PitPad帳房排隊功能 -> 賭枱管理 list 

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetTableList] 10, '1000000001', '2020-02-21 09:30:00.0000000'
	*/
    
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14) = '',
	@pBookDateTime	DATETIME2(7)

AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		TableCodeIn			VARCHAR(14), -- for calling [spa].[SetTableTran]
		TableCName			NVARCHAR(30), -- 枱號
		FollowByCName		NVARCHAR(500), --跟進人 
		UsageStatus			CHAR(1), -- 狀態  OCC_TABLE : 包枱 | OCCUPIED: 使用中 | BOOKED: 已預訂 | EMPTY: 空枱
		AgentCodeDisplay	NVARCHAR(500), -- 戶口 , e.g.: (AA) 001組 9999 | 陳大文(陳總) 
		BookDateTime		DATETIME2(7), 留枱時間 from
		BookDateTimeTo		DATETIME2(7), 留枱時間 To -- null
		Remark				NVARCHAR(200) -- 備註
		RoomCName			NVARCHAR(50) -- 賭房
	)
	*/
	DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sBookDateTime	DATETIME2(7) = ISNULL(@pBookDateTime, dbo.fnUTC8Now());


	CREATE TABLE #sTmpUsrList (
		TableRID		BIGINT,
		FollowBy		BIGINT,
		UsrCName		NVARCHAR(40)
	)

	CREATE TABLE #sTableFollowList (
		TableRID			BIGINT,
		FollowBy			VARCHAR(4000),
		FollowByCName		NVARCHAR(4000)
	)


	;WITH cteFollowList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY pttf.TableRID, pttf.FollowBy ORDER BY pttf.CrtTimestamp DESC) AS RowNum,
			pttf.TableRID, pttf.FollowBy, mu.wCName, pttf.RecStatus
		FROM dbo.PitTranTableFollow pttf
		INNER JOIN Rollsmary.dbo.mTable mt
			ON mt.wCompNo = pttf.CompNo
			AND mt.wCageCodeIn = pttf.CageCodeIn
			AND mt.RowID = pttf.TableRID
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = pttf.FollowBy
		WHERE
			pttf.CompNo = @sCompNo
			AND pttf.CageCodeIn = @sCageCodeIn
			AND mt.wStatus = 'O'	
	)
	INSERT INTO #sTmpUsrList
	(
	    TableRID,
	    FollowBy,
	    UsrCName
	)
	SELECT 
		cfl.TableRID, cfl.FollowBy, cfl.wCName
	FROM cteFollowList cfl
	WHERE 
		cfl.RowNum = 1
		AND cfl.RecStatus = 'A'

	INSERT INTO #sTableFollowList
	(
	    TableRID,
	    FollowBy,
	    FollowByCName
	)
	SELECT 
		etfs.TableRID AS TableRID, 
		STRING_AGG(etfs.FollowBy, ',') AS FollowBy, 
		STRING_AGG(mu.wCName, ',') AS FollowByCName
	FROM #sTmpUsrList etfs  WITH (NOLOCK) 
	INNER JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = etfs.FollowBy
	GROUP BY etfs.TableRID

	
	;WITH cteCustomerCount AS (
		SELECT	
		pts.TableRID AS TableCodeIn, 
		COUNT(*) AS CustomerCount,
		SUM(CASE WHEN pts.OccupiedTable = 'Y' THEN 1 ELSE 0 END) AS OccupiedCount
		FROM dbo.PitTran pt WITH (NOLOCK)
		INNER JOIN dbo.PitTranSeat pts 
			ON pts.PitTranRID = pt.RowID AND pts.RecStatus = 'A'
		WHERE 
		pt.RecStatus = 'A' 
		AND
        pt.CompNo = @sCompNo
		AND
        pt.CageCodeIn = @sCageCodeIn
		GROUP BY pts.TableRID
	), 
	cteBookingCount AS (
		SELECT	
		ett.wTableCodeIn AS TableCodeIn, 
		COUNT(*) AS BookingCount
		FROM RollsMary.dbo.eTableTran ett
		INNER JOIN RollsMary.dbo.mTable mt
			ON mt.wTableCodeIn = ett.wTableCodeIn
		WHERE
		ett.wStatus = 'O'
		AND 
		mt.wStatus = 'O'
		AND
        mt.wCompNo = @sCompNo
		AND
		(ett.wBookDateTime >= @SBookDateTime -- 最近個次有效BOOKING
		 OR 
		 ett.wBookDateTimeTo IS NULL
		 OR
		 @SBookDateTime BETWEEN ett.wBookDateTime AND ett.wBookDateTimeTo
		 )
		GROUP BY ett.wTableCodeIn

	),
	-- table status
	cteTmpTableList AS (
		SELECT
        t.RowID,
		t.wTableCodeIn AS TableCodeIn,
		t.wTableCName AS TableCName,
		t.wRoomCName AS RoomCName,
		CASE 
			WHEN ISNULL(ccc.OccupiedCount, 0) <> 0 THEN 'OCC_TABLE'
			WHEN ISNULL(ccc.CustomerCount, 0) <> 0 THEN 'OCCUPIED'
			WHEN ISNULL(cbc.BookingCount, 0) <> 0 THEN 'BOOKED'
			ELSE 'EMPTY' 
		END AS UsageStatus

		FROM RollsMary.dbo.mTable t 
		LEFT JOIN cteCustomerCount ccc
			ON t.wTableCodeIn = ccc.TableCodeIn
		LEFT JOIN cteBookingCount cbc
			ON t.wTableCodeIn = cbc.TableCodeIn
		WHERE 
		t.wCompNo = @sCompNo
		AND
		t.wStatus = 'O'
		
	),
	-- get from eTableTran 
	cteTableTran AS (
		SELECT 
		ROW_NUMBER() OVER (PARTITION BY tt.wCompNo, tt.wTableCodeIn ORDER BY tt.wBookDateTime) AS RowNum,
		tt.wTableCodeIn AS TableCodeIn,
		tt.wAgentCodeIn AS AgentCodeIn,
		tt.wBookDateTime AS BookDateTime,
		tt.wBookDateTimeTo AS BookDateTimeTo,
		tt.wRemark AS Remark,
		tt.wStatus AS RecStatus
		FROM RollsMary.dbo.eTableTran tt
		INNER JOIN RollsMary.dbo.mTable mt
			ON mt.wTableCodeIn = tt.wTableCodeIn
		WHERE 
		tt.wStatus = 'O'
		AND 
		mt.wStatus = 'O'
		AND
        mt.wCompNo = @sCompNo
		AND
		(tt.wBookDateTime >= @SBookDateTime -- 最近個次有效BOOKING
		 OR 
		 tt.wBookDateTimeTo IS NULL 
		 OR
		 @SBookDateTime BETWEEN tt.wBookDateTime AND tt.wBookDateTimeTo
		 )
		
	),
	cteLastestTableTran AS (
		SELECT
		ctt.TableCodeIn,
		ctt.AgentCodeIn,
		ctt.BookDateTime,
		ctt.BookDateTimeTo,
		ctt.Remark
		FROM cteTableTran ctt
		WHERE
		ctt.RowNum = 1 
		AND 
		ctt.RecStatus = 'O'
	)
	SELECT
	cttl.TableCodeIn,
	cttl.TableCName,
	ISNULL(ecwlts.FollowByCName, N'') AS FollowByCName,
	cttl.UsageStatus,
	CASE WHEN ma.wShareGrp <> '' THEN '(' + ISNULL(ma.wShareGrp, '') + ') ' ELSE '' END +  
	CASE WHEN ma.wAgentCode <> N'' THEN ISNULL(ma.wAgentCode, '') + ' | ' ELSE '' END+ 
	ISNULL(ma.wCName, N'')  +
	CASE WHEN ma.wNickName <> '' AND ma.wNickName IS NOT NULL THEN ' (' + ma.wNickName + ')' ELSE '' 
	END AS AgentCodeDisplay,
	cltt.BookDateTime,
	cltt.BookDateTimeTo,
	ISNULL(cltt.Remark, N'') AS Remark,
	cttl.RoomCName

	FROM cteTmpTableList cttl
	LEFT JOIN #sTableFollowList AS ecwlts 
			ON ecwlts.TableRID = cttl.RowID
	LEFT JOIN cteLastestTableTran cltt
		ON cttl.TableCodeIn = cltt.TableCodeIn
	LEFT JOIN RollsMary.dbo.mAgent ma
		ON cltt.AgentCodeIn = ma.wAgentCodeIn
	ORDER BY cttl.TableCName
	



	IF OBJECT_ID('tempdb..#sTmpUsrList') IS NOT NULL 
		DROP TABLE #sTmpUsrList

	IF OBJECT_ID('tempdb..#sTableFollowList') IS NOT NULL 
		DROP TABLE #sTableFollowList
	
	




END
GO
