SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetCurrTableList] (
	/*
		exec [apiGet].[GetCurrTableList] 80, null
	*/

    @pCompNo		INT,
	@pBookingDT		DATETIME2(2)
)
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		CompNo				INT, 
		TableRID			BIGINT,
		RoomName			NVARCHAR(50),
		TableName			NVARCHAR(30),
		CustCount			INT,
		BookingCount		INT,
		SeatAvailable		INT
	)
	--*/

	DECLARE
		@sCompNo			BIGINT = @pCompNo,
		@sBookingDT			DATETIME2(2) = ISNULL(@pBookingDT, dbo.fnUTC8Now())

	;WITH cteCurrCustCount AS (
		SELECT 
			pt.CompNo,
			pts.TableRID,
			COUNT(pt.RowID) AS CustCount
		FROM dbo.PitTran pt
		INNER JOIN dbo.PitTranSeat pts
			ON pts.PitTranRID = pt.RowID
		WHERE 
			pt.CompNo = @sCompNo
			AND pt.RecStatus = 'A'
			AND pts.RecStatus = 'A'
			AND pts.SeatType = 'SIT'
		GROUP BY 
			pt.CompNo,
			pts.TableRID	
	), cteBookingList AS (
		SELECT 
			ett.wCompNo AS CompNo,
			CAST(ett.wTableCodeIn AS BIGINT) AS TableRID,
			COUNT(ett.RowID) AS BookingCount
		FROM Rollsmary.dbo.eTableTran ett
		WHERE 
			ett.wCompNo = @sCompNo
			AND ett.wStatus = 'O'
			AND ett.wBookDateTime <= @sBookingDT
			AND (ett.wBookDateTimeTo IS NULL OR ett.wBookDateTimeTo >= @sBookingDT)
		GROUP BY 
			ett.wTableCodeIn,
			ett.wCompNo
	)
	SELECT 
		mt.wCompNo AS CompNo,
		mt.RowID AS TableRID,
		mt.wRoomCName AS RoomName,
		mt.wTableCName AS TableName,
		ISNULL(cccc.CustCount, 0) AS CustCount,
		ISNULL(cbl.BookingCount, 0) AS BookingCount,
		8 - ISNULL(cccc.CustCount, 0) - ISNULL(cbl.BookingCount, 0) AS SeatAvailable
	FROM Rollsmary.dbo.mTable mt
	LEFT JOIN cteCurrCustCount cccc
		ON cccc.CompNo = mt.wCompNo
		AND cccc.TableRID = mt.RowID
	LEFT JOIN cteBookingList cbl
		ON cbl.CompNo = mt.wCompNo
		AND cbl.TableRID = mt.RowID
	WHERE 
		mt.wCompNo = @sCompNo
		AND mt.wStatus = 'O'

END
GO
