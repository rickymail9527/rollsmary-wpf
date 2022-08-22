SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranSeat]
	@pPitTranRID	BIGINT = 0,
	@pShowCurrent	CHAR(1) = 'Y',
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sPitTranRID BIGINT = @pPitTranRID,
    @sShowCurrent CHAR(1) = @pShowCurrent,
	@sPageSize INT = @pPageSize,
	@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CrtTimestamp	DATETIME2(7), 
		TableRID		BIGINT, 
		SeatType		VARCHAR(5), 
		OccupiedTable	CHAR(1), 
		SeatID			INT, 
		IsTableUp		CHAR(1), 
		TableUpAmt		NUMERIC(18, 4), 
		FollowBy		BIGINT, 
		RecStatus		CHAR(1), 
		UUID			VARCHAR(30), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordCount		INT
	)
	--*/

	;WITH tResult AS (
	SELECT 
		pts.RowID,
        pts.PitTranRID,
        pts.CrtTimestamp,
        pts.TableRID,
        pts.SeatType,
        pts.OccupiedTable,
        pts.SeatID,
        pts.IsTableUp,
        pts.TableUpAmt,
        pts.FollowBy,
        pts.RecStatus,
        pts.UUID,
        pts.UpdBy,
        pts.UpdDT
	FROM dbo.PitTranSeat pts
	WHERE 
		(@sPitTranRID = 0 OR pts.PitTranRID = @sPitTranRID)
		AND (@sShowCurrent = 'N' OR (@sShowCurrent = 'Y' AND pts.RecStatus = 'A'))
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
	
END


GO
