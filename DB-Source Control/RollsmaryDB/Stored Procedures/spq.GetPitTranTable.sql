SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranTable]
    /*
		版面: 場面ipad, 顯示所有枱編號 ([房號] + [枱號] + [使用狀態])

		exec [spq].[GetPitTranTable] 10,'1000000001'
	*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14) 
AS
BEGIN

DECLARE
	@sCompNo INT = @pCompNo,
	@sCageCodeIn VARCHAR(14) = @pCageCodeIn
	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		wTableCodeIn	VARCHAR(14), 
		wCompNo			INT,
		wRoomCName		NVARCHAR(50),
		wRoomEName		VARCHAR(50),
		wTableCName		NVARCHAR(30),
		wTableEName		VARCHAR(40),
		wBookingCount	INT
	)
	--*/

	SELECT
		t.RowID,	
		t.wTableCodeIn, 
		t.wCompNo, 
		t.wRoomCName, 
		t.wRoomEName, 
		t.wTableCName, 
		t.wTableEName, 
		ISNULL(tt.wBookingCount, 0) AS wBookingCount
	FROM mTable t 
	LEFT JOIN
		(SELECT	wTableCodeIn, COUNT(*) AS wBookingCount
			FROM eTableTran 
			WHERE	wStatus = 'O'
			GROUP BY wTableCodeIn
		) AS tt ON tt.wTableCodeIn = t.wTableCodeIn		
	LEFT JOIN mCompany c 
		ON c.wCompNo = t.wCompNo 
	WHERE 
		(ISNULL(@sCompNo, 0) = 0 OR t.wCompNo = @sCompNo)
		AND (ISNULL(@sCageCodeIn,'') = '' OR t.wCageCodeIn = @sCageCodeIn)
		AND t.wStatus = 'O'
END



GO
