SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwTable]
AS
SELECT 
	t.RowID, t.wCompNo, t.wTableCodeIn, t.wRoomCName, t.wRoomEName, t.wTableCName, t.wTableEName, t.wRemark, t.wStatus, t.wUpdBy, t.wUpdDt, 
    ISNULL(tt.wBookingCount, 0) AS wBookingCount, ISNULL(cwt.wCustomerCount, 0) AS wCustomerCount,
    c.wCName AS wCompCName, c.wEName AS wCompEName, c.wSortSeq AS wCompSeq,
	p.wCName AS wUpdCName, p.wName AS wUpdEName,
	CASE WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN 'OCCUPIED'
	WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN 'BOOKED'
	ELSE 'EMPTY' END wUsagedStatus
FROM
	mTable t 
LEFT JOIN
	(SELECT
    	wTableCodeIn,
        COUNT(*) AS wBookingCount
    FROM
		eTableTran 
    WHERE
    	wStatus = 'O'
    GROUP BY
    	wTableCodeIn
    ) AS tt ON tt.wTableCodeIn = t.wTableCodeIn
LEFT JOIN
	(SELECT
    	wTableCodeIn,
        COUNT(*) AS wCustomerCount
    FROM
		eCustWinLossTran WITH (NOLOCK)
    WHERE
    	wStatus = 'O'
    GROUP BY
    	wTableCodeIn
    ) AS cwt ON t.wTableCodeIn = cwt.wTableCodeIn
LEFT JOIN
	mCompany c ON c.wCompNo = t.wCompNo 
LEFT JOIN
	mUsr p WITH (NOLOCK) ON p.RowId = t.wUpdBy


GO
