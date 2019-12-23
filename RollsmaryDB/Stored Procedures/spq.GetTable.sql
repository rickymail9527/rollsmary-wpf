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
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	;WITH cteView 
	AS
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
				(SELECT wTitle FROM dbo.mLookUp WHERE wSeqNo=t.wGameRid AND  wType = 'GameType' AND wActive = 'Y' ) AS wGameCName,
				(SELECT wCode FROM dbo.mLookUp WHERE wSeqNo=t.wGameRid AND  wType = 'GameType' AND wActive = 'Y' ) AS wGameName,
				ecwlts.wFollowBy,
				ecwlts.wFollowByCName,
				c.wCity --OP#16290 [UO API] 貴賓廳返回地區 2018-02-07
		FROM
			mTable t 
		LEFT JOIN
			(SELECT	wTableCodeIn, COUNT(*) AS wBookingCount
			 FROM eTableTran 
			 WHERE	wStatus = 'O'
			 GROUP BY wTableCodeIn
			) AS tt ON tt.wTableCodeIn = t.wTableCodeIn
		LEFT JOIN
			(SELECT	
				pts.TableRID AS wTableCodeIn, 
				COUNT(*) AS wCustomerCount,
				SUM(CASE WHEN pts.OccupiedTable = 'Y' THEN 1 ELSE 0 END) AS wOccupiedCount
			FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
			INNER JOIN SUNERP.dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
			WHERE pt.RecStatus = 'A'
			GROUP BY pts.TableRID
			) AS cwt ON t.wTableCodeIn = cwt.wTableCodeIn
		LEFT JOIN 
			(
				SELECT 
				ecwlts.wTableRID, ecwlts.wFollowBy, mu.wCName AS wFollowByCName
				FROM dbo.eCustWinLossTableStaff ecwlts  WITH (NOLOCK) 
				INNER JOIN dbo.mUsr mu
					ON mu.RowID = ecwlts.wFollowBy
				WHERE ecwlts.wStatus = ''
			) AS ecwlts ON ecwlts.wTableRID = t.RowID
		LEFT JOIN
			mCompany c ON c.wCompNo = t.wCompNo 
		LEFT JOIN
			mUsr p WITH (NOLOCK) ON p.RowId = t.wUpdBy
		LEFT JOIN 
			dbo.mCage mc ON t.wCompNo = mc.wCompNo AND t.wCageCodeIn = mc.wCageCodeIn
	),tResult AS (
		SELECT 
		   *
	  FROM cteView 
	  WHERE (ISNULL(@pCompNo, 0) = 0 OR wCompNo = @pCompNo)
		AND (ISNULL(@pCageCodeIn, '') = '' OR wCageCodeIn = @pCageCodeIn)
		AND (ISNULL(@pTableCName,'')='' OR wTableCName = @pTableCName)
		AND (ISNULL(@pRoomCName,'')='' OR wRoomCName = @pRoomCName)
		AND (ISNULL(@pStatus,'')='' OR wStatus = @pStatus)
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wStatus DESC ,wTableCName
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END

GO
