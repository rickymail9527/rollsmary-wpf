SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCurrSeatList] (
	/*
		exec [spq].[GetCurrSeatList] 80, '8000000001', 1000020029
	*/

    @pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pTableRID		BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		SeatID	INT,
		NextBookiDateTime DATETIME2(7) -- added on 17/02/2020 , null
	)
	*/

	DECLARE
    @sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sTableRID			BIGINT = @pTableRID,
	@sNow				DATETIME2(7) = dbo.fnUTC8Now(),
	@sNextBookDateTime	DATETIME2(7)

    CREATE TABLE #sSeatNo (
		SeatID	INT	
	);

	INSERT INTO #sSeatNo ( SeatID )
	VALUES ( 1 ), ( 2 ), ( 3 ), ( 5 ), ( 6 ), ( 7 ), ( 8 ), ( 9 )


	-- Get NextBookiDateTime 
	-- 出返下次booking時間
	SELECT
	@sNextBookDateTime = MIN(tt.wBookDateTime)
	FROM RollsMary.dbo.eTableTran tt
	INNER JOIN RollsMary.dbo.mTable t 
		ON tt.wTableCodeIn = t.wTableCodeIn
	WHERE
	t.RowID = @sTableRID 
	AND
    tt.wCompNo = @sCompNo
	AND 
	tt.wBookDateTime >= @sNow
	AND 
	tt.wStatus = 'O'
	GROUP BY tt.wCompNo, tt.wTableCodeIn

	;WITH cteCurrSeat AS (
		SELECT pts.SeatID FROM dbo.PitTran pt
		INNER JOIN dbo.PitTranSeat pts
			ON pts.PitTranRID = pt.RowID
		WHERE 
			pt.RecStatus = 'A'
			AND pts.RecStatus IN ('A', 'P')
			AND pt.CompNo = @sCompNo
			AND pt.CageCodeIn = @sCageCodeIn
			AND pts.TableRID = @sTableRID
			AND pts.SeatType = 'SIT'
	)
	SELECT 
		ssn.SeatID,
		@sNextBookDateTime AS NextBookDateTime
	FROM #sSeatNo ssn
	LEFT JOIN cteCurrSeat ccs
		ON ccs.SeatID = ssn.SeatID
	WHERE 
		ccs.SeatID IS NULL
	ORDER BY 
		ssn.SeatID

	IF OBJECT_ID('tempdb..#sSeatNo') IS NOT NULL 
		DROP TABLE #sSeatNo
END;






























GO
