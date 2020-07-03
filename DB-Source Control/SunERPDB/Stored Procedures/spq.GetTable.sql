SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTable]
/*
  版面：貴賓房配置管理 ->貴賓廳
  EXEC [spq].[GetTable]  '10','1000000001','','','',20,1
*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14) = '',
	@pTableCName NVARCHAR(50),
	@pRoomCName NVARCHAR(30),
	@pStatus VARCHAR(1),
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN

	DECLARE
		@sCompNo INT				= @pCompNo,
		@sCageCodeIn VARCHAR(14)	= @pCageCodeIn,
		@sTableCName NVARCHAR(50)	= @pTableCName,
		@sRoomCName NVARCHAR(30)	= @pRoomCName,
		@sStatus VARCHAR(1)			= @pStatus,
		@sPageSize INT				= @pPageSize,
		@sPageNum INT				= @pPageNum

	--DECLARE @sResult TABLE
	--(
	--	RowID BIGINT,
	--	wCompNo INT,
	--	wCageCodeIn varchar(14),
	--	wTableCodeIn varchar(14),
	--	wRoomCName nvarchar(50),
	--	wRoomEName nvarchar(50),
	--	wTableCName nvarchar(30),
	--	wTableEName nvarchar(40),
	--	wRemark nvarchar(200),
	--	wStatus char(1),
	--	wUpdBy BIGINT,
	--	wUpdDt datetime2(7),
	--	wBookingCount INT,
	--	wCustomerCount INT,
	--	wCompCName nvarchar(30),
	--	wCompEName nvarchar(40),
	--	wCageCName nvarchar(30),
	--	wCompSeq INT,
	--	wUpdCName nvarchar(30),
	--	wUpdEName nvarchar(40),
	--	wUsagedStatus VARCHAR(15),
	--	wGameRid BIGINT,
	--	wGameCName NVARCHAR(50),
	--	wGameName VARCHAR(30),
	--	wFollowBy VARCHAR(1000),
	--	wFollowByCName NVARCHAR(1000),
	--	wCity NVARCHAR(30),
	--	wMinAmt NUMERIC(18,4),
	--	wOccupiedRoom CHAR(1),
	--	wCurrCode	VARCHAR(3),
	--	wMinAmtDisplay  VARCHAR(30),
	--	wRecordCount INT
	--)
		
	--	SELECT * FROM @sResult
	--	RETURN;

	CREATE TABLE #sFollowList (
		TableRID		BIGINT
	)

	CREATE TABLE #sTmpUsrList (
		TableRID		BIGINT,
		FollowBy		BIGINT,
		UsrCName		NVARCHAR(40)
	)

	CREATE TABLE #sTableFollowList (
		wTableRID			BIGINT,
		wFollowBy			VARCHAR(2000),
		wFollowByCName		NVARCHAR(3000)
	)

	SET @sPageSize = ISNULL(@sPageSize, 0);
	SET @sPageNum = ISNULL(@sPageNum, 1);

	;WITH cteCustFollowList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY pttf.TableRID ORDER BY pttf.CrtTimestamp DESC) AS RowNum,
			pttf.CrtTimestamp,
			pttf.TableRID,
			pttf.RecStatus
		FROM dbo.PitTranTableFollow pttf
		WHERE 
			pttf.CompNo = @sCompNo
			AND pttf.CageCodeIn = @sCageCodeIn	
		GROUP BY 
				pttf.CrtTimestamp,
				pttf.TableRID,
				pttf.RecStatus
	)
	INSERT INTO #sFollowList
	(
	    TableRID
	)
	SELECT 
		ccf.TableRID
	FROM cteCustFollowList ccf
	WHERE 
		ccf.RowNum = 1
		AND ccf.RecStatus = 'A'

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
	    wTableRID,
	    wFollowBy,
	    wFollowByCName
	)
	SELECT 
		etfs.TableRID AS wTableRID, 
		STRING_AGG(etfs.FollowBy, ',') AS wFollowBy, 
		STRING_AGG(mu.wCName, ',') AS wFollowByCName
	FROM #sTmpUsrList etfs  WITH (NOLOCK) 
	INNER JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = etfs.FollowBy
	GROUP BY etfs.TableRID
		
	;WITH cteView AS
	(
		SELECT	t.RowID, t.wCompNo, t.wCageCodeIn, t.wTableCodeIn, t.wRoomCName, t.wRoomEName, t.wTableCName, t.wTableEName, t.wRemark, t.wStatus, t.wUpdBy, t.wUpdDt, 
				ISNULL(tt.wBookingCount, 0) AS wBookingCount, ISNULL(cwt.wCustomerCount, 0) AS wCustomerCount,
				c.wCName AS wCompCName, c.wEName AS wCompEName, mc.wCName AS wCageCName, c.wSortSeq AS wCompSeq,
				p.wCName AS wUpdCName, p.wName AS wUpdEName,	  
				CASE 
					WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 THEN 'OCC_TABLE'
					WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN 'OCCUPIED'
					WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN 'BOOKED'
					ELSE 'EMPTY' END wUsagedStatus,
				t.wGameRid,
				--(SELECT game.wCName FROM dbo.mGame game WHERE game.RowID = t.wGameRid) AS wGameCName,
				--(SELECT game.wName FROM dbo.mGame game WHERE game.RowID = t.wGameRid) AS wGameName
				(SELECT wTitle FROM RollsMary.dbo.mLookUp WHERE wSeqNo=t.wGameRid AND  wType = 'GameType' AND wActive = 'Y' ) AS wGameCName,
				(SELECT wCode FROM RollsMary.dbo.mLookUp WHERE wSeqNo=t.wGameRid AND  wType = 'GameType' AND wActive = 'Y' ) AS wGameName,
				ecwlts.wFollowBy,
				ecwlts.wFollowByCName,
				c.wCity ,--OP#16290 [UO API] 貴賓廳返回地區 2018-02-07
				t.wMinAmt,
				t.wOccupiedRoom,
				t.wCurrCode,
				ISNULL(t.wCurrCode, '') + ' ' + CASE WHEN t.wMinAmt IS NULL THEN '' ELSE CONVERT(VARCHAR(30),CAST(t.wMinAmt/10000 AS float)) END AS wMinAmtDisplay
		FROM
			RollsMary.dbo.mTable t 
		LEFT JOIN
			(SELECT	wTableCodeIn, COUNT(*) AS wBookingCount
			 FROM RollsMary.dbo.eTableTran 
			 WHERE	wStatus = 'O'
			 GROUP BY wTableCodeIn
			) AS tt ON tt.wTableCodeIn = t.wTableCodeIn
		LEFT JOIN
			(SELECT	
				pts.TableRID AS wTableCodeIn, 
				COUNT(*) AS wCustomerCount,
				SUM(CASE WHEN pts.OccupiedTable = 'Y' THEN 1 ELSE 0 END) AS wOccupiedCount
			FROM dbo.PitTran pt WITH (NOLOCK)
			INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
			WHERE pt.RecStatus = 'A'
			GROUP BY pts.TableRID
			) AS cwt ON t.wTableCodeIn = cwt.wTableCodeIn
		LEFT JOIN #sTableFollowList AS ecwlts 
			ON ecwlts.wTableRID = t.RowID
		LEFT JOIN RollsMary.dbo.mCompany c 
			ON c.wCompNo = t.wCompNo 
		LEFT JOIN RollsMary.dbo.mUsr p WITH (NOLOCK) 
			ON p.RowId = t.wUpdBy
		LEFT JOIN RollsMary.dbo.mCage mc 
			ON t.wCompNo = mc.wCompNo 
			AND t.wCageCodeIn = mc.wCageCodeIn
	),tResult AS (
		SELECT 
		   cteView.RowID,
           cteView.wCompNo,
           cteView.wCageCodeIn,
           cteView.wTableCodeIn,
           cteView.wRoomCName,
           cteView.wRoomEName,
           cteView.wTableCName,
           cteView.wTableEName,
           cteView.wRemark,
           cteView.wStatus,
           cteView.wUpdBy,
           cteView.wUpdDt,
           cteView.wBookingCount,
           cteView.wCustomerCount,
           cteView.wCompCName,
           cteView.wCompEName,
           cteView.wCageCName,
           cteView.wCompSeq,
           cteView.wUpdCName,
           cteView.wUpdEName,
           cteView.wUsagedStatus,
           cteView.wGameRid,
           cteView.wGameCName,
           cteView.wGameName,
           cteView.wFollowBy,
           cteView.wFollowByCName,
           cteView.wCity,
		   cteView.wMinAmt,
		   cteView.wOccupiedRoom,
		   cteView.wCurrCode,
		   cteView.wMinAmtDisplay
	  FROM cteView 
	  WHERE (ISNULL(@sCompNo, 0) = 0 OR wCompNo = @sCompNo)
		AND (ISNULL(@sCageCodeIn, '') = '' OR wCageCodeIn = @sCageCodeIn)
		AND (ISNULL(@sTableCName,'')='' OR wTableCName = @sTableCName)
		AND (ISNULL(@sRoomCName,'')='' OR wRoomCName = @sRoomCName)
		AND (ISNULL(@sStatus,'')='' OR wStatus = @sStatus)
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	
	SELECT tResult.RowID,
           tResult.wCompNo,
           tResult.wCageCodeIn,
           tResult.wTableCodeIn,
           tResult.wRoomCName,
           tResult.wRoomEName,
           tResult.wTableCName,
           tResult.wTableEName,
           tResult.wRemark,
           tResult.wStatus,
           tResult.wUpdBy,
           tResult.wUpdDt,
           tResult.wBookingCount,
           tResult.wCustomerCount,
           tResult.wCompCName,
           tResult.wCompEName,
           tResult.wCageCName,
           tResult.wCompSeq,
           tResult.wUpdCName,
           tResult.wUpdEName,
           tResult.wUsagedStatus,
           tResult.wGameRid,
           tResult.wGameCName,
           tResult.wGameName,
           tResult.wFollowBy,
           tResult.wFollowByCName,
           tResult.wCity,
		   tResult.wMinAmt,
		   tResult.wOccupiedRoom,
		   tResult.wCurrCode,
		   tResult.wMinAmtDisplay,
		   wRecordCount
		FROM tResult,tCount
		  ORDER BY wStatus DESC ,wTableCName
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;

		
	IF OBJECT_ID('tempdb..#sFollowList') IS NOT NULL 
		DROP TABLE #sFollowList

	IF OBJECT_ID('tempdb..#sTmpUsrList') IS NOT NULL 
		DROP TABLE #sTmpUsrList

	IF OBJECT_ID('tempdb..#sTableFollowList') IS NOT NULL 
		DROP TABLE #sTableFollowList
	
END


GO
