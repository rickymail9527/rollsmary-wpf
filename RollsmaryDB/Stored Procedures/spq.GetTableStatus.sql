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
		FROM dbo.mTable t WITH (NOLOCK)
		WHERE t.wStatus = 'O'
		),
	cteTableTran
	AS (
		SELECT tt.wTableCodeIn,
			COUNT(*) AS wBookingCount
		FROM eTableTran tt
		WHERE tt.wStatus = 'O'
		GROUP BY tt.wTableCodeIn
		),
	cteWinLoss
	AS (
		SELECT cwlt.wTableCodeIn,
			count(*) AS wCustCount
		FROM dbo.eCustWinLossTran cwlt WITH (NOLOCK)
		LEFT JOIN dbo.eCustWinLossDtl cwld WITH (NOLOCK)
			ON cwlt.RowID = cwld.wCustWinLossTranRID
			AND ISNULL(cwlt.wTableCodeIn , '') <> ''
		WHERE cwlt.wStatus = 'O'		
		GROUP BY cwlt.wTableCodeIn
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
	LEFT JOIN dbo.mFloorPlan fp
		ON fp.wType = 'PLACE_TABLE'
			AND t.wTableCodeIn = fp.wRefRID
	LEFT JOIN cteTableTran tt
		ON tt.wTableCodeIn = t.wTableCodeIn
	LEFT JOIN cteWinLoss ctwWL
		ON t.wTableCodeIn = ctwWL.wTableCodeIn
	LEFT JOIN mCompany c WITH (NOLOCK)
		ON c.wCompNo = t.wCompNo
	LEFT JOIN mCage cg WITH(NOLOCK)
		ON  cg.wCompNo = t.wCompNo AND cg.wCageCodeIn = t.wCageCodeIn
	LEFT JOIN mUsr p WITH (NOLOCK)
		ON p.RowId = t.wUpdBy
	GROUP BY t.wCompNo,
		c.wCName,
		cg.wCName,
		t.wRoomCName
END
GO
