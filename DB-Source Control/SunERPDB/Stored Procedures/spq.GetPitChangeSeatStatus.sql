SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitChangeSeatStatus] (
	/*
	版面：iPad場面平面圖

	EXEC [spq].[GetPitChangeSeatStatus] 80, '8000000001', 80000000010137
	*/

	@pCompNo INT ,
	@pCageCodeIn VARCHAR(14),	
	@pPitTranRID BIGINT = 0 
	)
	AS
	BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sCompNo INT = @pCompNo,
	@sCageCodeIn VARCHAR(14) = @pCageCodeIn,	
	@sPitTranRID BIGINT = @pPitTranRID 

	/*
	DECLARE @sResult TABLE (
		ChangeStatus		VARCHAR(4), 
		TableRID			BIGINT
	)
	--*/
		
	DECLARE @sChangeStatus VARCHAR(4) = '',
	@sTableRID BIGINT

	CREATE TABLE #sLastSeatDetail (
		PitTranRID		BIGINT,
		SeatID			INT,
		TableRID		BIGINT,
		SeatType		VARCHAR(5),
		CrtTimestamp	DATETIME2(7)
	)



	CREATE TABLE #sTableAvailable (
		TableRID			BIGINT
	)

		;WITH cteLastSeat AS (
		SELECT 
			pts.PitTranRID,
			MAX(pts.CrtTimestamp) AS CrtTimestamp
		FROM dbo.PitTranSeat pts
		WHERE 
			pts.PitTranRID = @sPitTranRID
			AND pts.RecStatus = 'T'
		GROUP BY 
			pts.PitTranRID
	)



	INSERT INTO #sLastSeatDetail
	(
	    PitTranRID,
	    SeatID,
	    TableRID,
	    SeatType,
		CrtTimestamp
	)

	SELECT 
	 cls.PitTranRID,
	 pts.SeatID,
	 pts.TableRID,
	 pts.SeatType,
	 cls.CrtTimestamp
	FROM dbo.PitTranSeat pts
	INNER JOIN cteLastSeat cls ON cls.CrtTimestamp = pts.CrtTimestamp
	AND cls.PitTranRID = pts.PitTranRID
	AND pts.RecStatus = 'T'

	--Check if the seat is available
	--If TableRID is selected --> Fail ChangeSeatStatus 
	INSERT INTO #sTableAvailable
	(
	    TableRID
	)
	SELECT pts.TableRID 
	FROM dbo.PitTranSeat pts
	INNER JOIN dbo.PitTran pt
		ON pt.RowID = pts.PitTranRID
	INNER JOIN #sLastSeatDetail slsd
		ON slsd.TableRID = pts.TableRID
		AND slsd.SeatID = pts.SeatID
		AND slsd.SeatType <> 'STAND'
	WHERE 
		pts.RecStatus = 'A'
		AND pt.RecStatus IN ('A', 'P')
	


	SELECT @sChangeStatus = 'OK', 
	@sTableRID = 0
	FROM #sTableAvailable cta
	HAVING COUNT(cta.TableRID) = 0

		SELECT @sChangeStatus = 'FAIL', 
	@sTableRID = cta.TableRID 
	FROM #sTableAvailable cta
	GROUP BY cta.TableRID
	HAVING COUNT(cta.TableRID) > 0

	SELECT @sChangeStatus AS ChangeStatus,
      @sTableRID AS TableRID;



	IF OBJECT_ID('tempdb..#sLastSeatDetail') IS NOT NULL 
		DROP TABLE #sLastSeatDetail

		
	IF OBJECT_ID('tempdb..#sTableAvailable') IS NOT NULL 
		DROP TABLE #sTableAvailable

		END




GO
