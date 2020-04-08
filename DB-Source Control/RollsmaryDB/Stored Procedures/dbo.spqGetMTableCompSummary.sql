SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetMTableCompSummary]
(
	@pLineGrp			NVARCHAR(10)
)
AS
BEGIN
SET NOCOUNT ON

;WITH cteBooked AS
(
	SELECT
    	wTableCodeIn,
        COUNT(*) AS wBookingCount
    FROM
		eTableTran 
    WHERE
    	wStatus = 'O'
    GROUP BY
    	wTableCodeIn
),
cteOccupied AS
(
	SELECT
    	wTableCodeIn,
        COUNT(*) AS wCustomerCount
    FROM
		eCustWinLossTran WITH (NOLOCK)
    WHERE
    	wStatus = 'O'
    GROUP BY
    	wTableCodeIn
),
cteRoomOccupied AS
(
SELECT
	wCompNo,
    COUNT(DISTINCT(wRoomCName)) AS wRoomOccupied
FROM
	mTable t
LEFT JOIN
	cteBooked tt ON t.wTableCodeIn = tt.wTableCodeIn
LEFT JOIN
	cteOccupied cwt ON t.wTableCodeIn = cwt.wTableCodeIn
WHERE
	tt.wTableCodeIn IS NOT NULL
OR
	cwt.wTableCodeIn IS NOT NULL
GROUP BY
	t.wCompNo
)

	SELECT
		t.wCompNo, c.wCName AS wCompCName, COUNT(DISTINCT(wRoomCName)) AS wRoomCount, COUNT(*) AS wTableCount,
        SUM(CASE WHEN tt.wBookingCount IS NULL AND cwt.wCustomerCount IS NULL THEN 1 ELSE 0 END) AS wTableIdle,
        ISNULL(ro.wRoomOccupied,0) AS wRoomOccupied
	FROM
		mTable t
    LEFT JOIN
    	cteRoomOccupied ro ON t.wCompNo = ro.wCompNo
	LEFT JOIN
		cteBooked tt ON t.wTableCodeIn = tt.wTableCodeIn
	LEFT JOIN
		cteOccupied cwt ON t.wTableCodeIn = cwt.wTableCodeIn
	LEFT JOIN
		mCompany c ON c.wCompNo = t.wCompNo 
	WHERE
		t.wStatus='O'
	GROUP BY
		t.wCompNo, c.wCName, ro.wRoomOccupied
    
END



GO
