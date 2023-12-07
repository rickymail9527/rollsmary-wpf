SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTableSummary]
/*
	版面：貴賓房配置管理 ->所有Table
	EXEC  [spq].[GetTableSummary]
*/
AS
BEGIN
	WITH cteView
	AS
	(
		SELECT 	t.RowID, t.wCompNo, t.wCageCodeIn, t.wTableCodeIn, t.wRoomCName, t.wRoomEName, t.wTableCName, t.wTableEName, t.wRemark, t.wStatus, t.wUpdBy, t.wUpdDt, 
				ISNULL(tt.wBookingCount, 0) AS wBookingCount, ISNULL(cwt.wCustomerCount, 0) AS wCustomerCount,
				c.wCName AS wCompCName, c.wEName AS wCompEName, mc.wCName AS wCageCName, c.wSortSeq AS wCompSeq,
				p.wCName AS wUpdCName, p.wName AS wUpdEName,	  
				CASE WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN 'OCCUPIED'
						WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN 'BOOKED'
						ELSE 'EMPTY' END wUsagedStatus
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
    			pt.RecStatus = 'A'
			GROUP BY
    			pts.TableRID 
			) AS cwt ON t.wTableCodeIn = cwt.wTableCodeIn
		LEFT JOIN
			RollsMary.dbo.mCompany c ON c.wCompNo = t.wCompNo 
		LEFT JOIN
			RollsMary.dbo.mUsr p WITH (NOLOCK) ON p.RowId = t.wUpdBy
		LEFT JOIN 
			RollsMary.dbo.mCage mc ON t.wCompNo = mc.wCompNo AND t.wCageCodeIn = mc.wCageCodeIn
	)
	SELECT 
		wCompNo,
		wCageCodeIn,
		wCompCName,
		wCageCName,
		wOccupied = SUM(CASE WHEN wCustomerCount <> 0 THEN 1 ELSE 0 END),
		wBooked = SUM(CASE WHEN wBookingCount <> 0 THEN 1 ELSE 0 END),
		wAvailable = SUM(CASE WHEN wCustomerCount <> 0 OR wBookingCount <> 0 THEN 0 ELSE 1 END)
	FROM cteView
	WHERE wStatus = 'O'
	GROUP BY wCompNo,wCageCodeIn,wCompCName,wCageCName,wCompSeq
	ORDER BY wCompSeq
END


GO
