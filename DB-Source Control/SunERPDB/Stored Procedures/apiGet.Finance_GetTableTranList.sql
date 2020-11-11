SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetTableTranList] ( 
	/*
		
		EXEC [apiGet].[Finance_GetTableTranList] 10
	*/
	@pCompNo	INT
)
AS
BEGIN
    SET NOCOUNT ON;
	
	; WITH cteCageImage AS
	(
		SELECT TOP 1 '10000000010373' AS RefRID, doc.FileData 
		FROM SUNERP_Doc.dbo.Document doc
		WHERE doc.Category = 'AGENT' AND doc.DocType = 'ID'
		GROUP BY doc.FileData, doc.RefRID
	)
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
		doc.FileData
	FROM RollsMary.dbo.mTable mt
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = mt.wCompNo
	LEFT JOIN  cteCageImage doc ON mt.wTableCodeIn = doc.RefRID
	LEFT JOIN
			(SELECT	wTableCodeIn, COUNT(*) AS wBookingCount
			 FROM RollsMary.dbo.eTableTran 
			 WHERE	wStatus = 'O'
			 GROUP BY wTableCodeIn
			) AS tt ON tt.wTableCodeIn = mt.wTableCodeIn
		LEFT JOIN
			(SELECT	
				pts.TableRID AS wTableCodeIn, 
				COUNT(*) AS wCustomerCount,
				SUM(CASE WHEN pts.OccupiedTable = 'Y' THEN 1 ELSE 0 END) AS wOccupiedCount
			FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
			INNER JOIN SUNERP.dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
			WHERE pt.RecStatus = 'A'
			GROUP BY pts.TableRID
			) AS cwt ON mt.wTableCodeIn = cwt.wTableCodeIn
	WHERE  mt.wStatus <> 'C'
	AND mt.wOccupiedRoom = 'Y'
	AND mt.wCompNo	= @pCompNo

END

GO
