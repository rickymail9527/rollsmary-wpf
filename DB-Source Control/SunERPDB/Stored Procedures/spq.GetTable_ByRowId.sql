SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTable_ByRowId]
	@pRowId BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	
			
	 SELECT t.RowID, t.wCompNo, t.wCageCodeIn, t.wTableCodeIn, t.wRoomCName, t.wRoomEName, t.wTableCName, t.wTableEName, t.wRemark, t.wStatus, t.wUpdBy, t.wUpdDt, 
			ISNULL(tt.wBookingCount, 0) AS wBookingCount, ISNULL(cwt.wCustomerCount, 0) AS wCustomerCount,
			c.wCName AS wCompCName, c.wEName AS wCompEName, mc.wCName AS wCageCName, c.wSortSeq AS wCompSeq,
			p.wCName AS wUpdCName, p.wName AS wUpdEName,	  
			CASE WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN 'OCCUPIED'
					WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN 'BOOKED'
					ELSE 'EMPTY' END wUsagedStatus,
				t.wGameRid,
				--(SELECT game.wCName FROM dbo.mGame game WHERE game.RowID = t.wGameRid) AS wGameCName,
				--(SELECT game.wName FROM dbo.mGame game WHERE game.RowID = t.wGameRid) AS wGameName
				
				(SELECT wTitle FROM RollsMary.dbo.mLookUp WHERE wSeqNo=t.wGameRid AND  wType = 'GameType' AND wActive = 'Y' ) AS wGameCName,
				(SELECT wCode FROM RollsMary.dbo.mLookUp WHERE wSeqNo=t.wGameRid AND  wType = 'GameType' AND wActive = 'Y' ) AS wGameName,
				t.wMinAmt,
				t.wOccupiedRoom,
				t.wCurrCode
	FROM
		RollsMary.dbo.mTable t 
	LEFT JOIN
		(SELECT
    		wTableCodeIn,
			COUNT(*) AS wBookingCount
		FROM
			RollsMary.dbo.eTableTran 
		WHERE
    		wStatus = 'O'
		GROUP BY
    		wTableCodeIn
		) AS tt ON tt.wTableCodeIn = t.wTableCodeIn
	LEFT JOIN
		(SELECT
    		pts.TableRID AS wTableCodeIn,
			COUNT(*) AS wCustomerCount
		FROM
			dbo.PitTran pt WITH (NOLOCK)
			INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
		WHERE
    		pt.RecStatus = 'O'
		GROUP BY
    		pts.TableRID
		) AS cwt ON t.wTableCodeIn = cwt.wTableCodeIn
	LEFT JOIN
		RollsMary.dbo.mCompany c ON c.wCompNo = t.wCompNo 
	LEFT JOIN
		RollsMary.dbo.mUsr p WITH (NOLOCK) ON p.RowId = t.wUpdBy
	LEFT JOIN 
		RollsMary.dbo.mCage mc ON t.wCompNo = mc.wCompNo AND t.wCageCodeIn = mc.wCageCodeIn
	WHERE t.RowID = @pRowId OR @pRowId IS NULL;

		
END


GO
