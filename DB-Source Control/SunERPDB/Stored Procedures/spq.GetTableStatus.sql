SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetTableStatus]
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteTable
	AS (
		SELECT t.RowID,
			t.wCompNo,
			t.wCageCodeIn,
			t.wRoomCName,
			t.wRoomEName,
			t.wTableCodeIn,
			t.wTableCName,
			t.wTableEName,
			t.wRemark,
			t.wStatus,
			t.wUpdBy
		FROM RollsMary.dbo.mTable t WITH (NOLOCK)
		WHERE t.wStatus = 'O'
		),
	cteTableTran
	AS (
		SELECT tt.wTableCodeIn,
			COUNT(*) AS wBookingCount
		FROM RollsMary.dbo.eTableTran tt
		WHERE tt.wStatus = 'O'
		GROUP BY tt.wTableCodeIn
		),
	cteWinLoss
	AS (
		SELECT pts.TableRID AS wTableCodeIn,
			count(*) AS wCustCount
		FROM dbo.PitTran pt WITH (NOLOCK)
		INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
	--	LEFT JOIN RollsMary.dbo.eCustWinLossDtl cwld WITH (NOLOCK)
	--		ON pt.RowID = cwld.wCustWinLossTranRID
			AND ISNULL(pts.TableRID , '') <> ''
		WHERE pt.RecStatus = 'A'		
		GROUP BY pts.TableRID
		)
	SELECT		
		c.wCName AS wCompCName,
		cg.wCName AS wCageCName,
		t.wRoomCName AS wRoomCName,
		COUNT(t.wTableCodeIn) AS wNumberOfTable,
		SUM(CASE WHEN (ISNULL(tt.wBookingCount, 0) + ISNULL(ctwWL.wCustCount, 0)) 
					<= 0 THEN 1 ELSE 0 END) AS wNumberOfTableAvailable,
		COUNT(DISTINCT t.wRoomCName) AS wNumberOfRoom,
		SUM(ISNULL(ctwWL.wCustCount, 0)) AS wCustCount
	FROM cteTable t
	LEFT JOIN RollsMary.dbo.mFloorPlan fp
		ON fp.wType = 'PLACE_TABLE'
			AND t.wTableCodeIn = fp.wRefRID
	LEFT JOIN cteTableTran tt
		ON tt.wTableCodeIn = t.wTableCodeIn
	LEFT JOIN cteWinLoss ctwWL
		ON t.wTableCodeIn = ctwWL.wTableCodeIn
	LEFT JOIN RollsMary.dbo.mCompany c WITH (NOLOCK)
		ON c.wCompNo = t.wCompNo
	LEFT JOIN RollsMary.dbo.mCage cg WITH(NOLOCK)
		ON  cg.wCompNo = t.wCompNo AND cg.wCageCodeIn = t.wCageCodeIn
	LEFT JOIN RollsMary.dbo.mUsr p WITH (NOLOCK)
		ON p.RowId = t.wUpdBy
	GROUP BY t.wCompNo,
		c.wCName,
		cg.wCName,
		t.wRoomCName
END


GO
