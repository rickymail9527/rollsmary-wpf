SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetTableTranList] ( 
	/*
		SunFinance Apps API
		14.1 Get Table Tran List 實時包房-獲取貴賓廳賭枱列表

		EXEC [apiGet].[Finance_GetTableTranList] 10, 'O'
		EXEC [apiGet].[Finance_GetTableTranList] 40, ''
	*/
	@pCompNo	INT,
	@pSizeType  NVARCHAR(1) = 'M'
)
AS
BEGIN
    SET NOCOUNT ON;

	SELECT 
		mc.wCName, 
		mt.wCompNo, 
		mt.wCageCodeIn, 
		mt.wTableCodeIn, 
		mt.wRoomCName, 
		mt.wTableCName, 
		ISNULL(mt.wMinAmt,0) AS wMinAmt,
		(CASE 
			WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 THEN 'OCC_TABLE'
			WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN 'OCCUPIED'
			WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN 'BOOKED'
			ELSE 'EMPTY' END) AS wUsagedStatus,
		ISNULL(ed.RowID,0) AS wImageKey
	FROM RollsMary.dbo.mTable mt
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = mt.wCompNo
	LEFT JOIN RollsMary_Doc.dbo.eDocument ed
		ON ed.wRefTable = 'mTable'
			AND ed.wSizeType = ISNULL(@pSizeType,'M') 
			AND ed.wStatus = 'A'
			AND mt.wTableCodeIn = ed.wRefRID
	LEFT JOIN
			(
				SELECT wTableCodeIn, 
					   COUNT(*) AS wBookingCount
				FROM RollsMary.dbo.eTableTran 
				WHERE wStatus = 'O'
				GROUP BY wTableCodeIn
			) AS tt ON tt.wTableCodeIn = mt.wTableCodeIn
	LEFT JOIN
			(
				SELECT	pts.TableRID AS wTableCodeIn, 
						COUNT(*) AS wCustomerCount,
						SUM(CASE WHEN pts.OccupiedTable = 'Y' THEN 1 ELSE 0 END) AS wOccupiedCount
				FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
				INNER JOIN SUNERP.dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
				WHERE pt.RecStatus = 'A'
				GROUP BY pts.TableRID
			 ) AS cwt ON mt.wTableCodeIn = cwt.wTableCodeIn
	WHERE  mt.wStatus <> 'C'
--	AND mt.wOccupiedRoom = 'Y'
	AND mt.wCompNo	= @pCompNo
	ORDER BY (CASE 
				WHEN ISNULL(cwt.wOccupiedCount, 0) <> 0 THEN 1
				WHEN ISNULL(cwt.wCustomerCount, 0) <> 0 THEN 2
				WHEN ISNULL(tt.wBookingCount, 0) <> 0 THEN 3
				ELSE 0 END
			  )
END


GO
