SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranSMS]
	@pPitTranRID	BIGINT = 0,
	@pInputType		VARCHAR(10) = '',
	@pShowCurrent	CHAR(1) = 'Y',
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sPitTranRID BIGINT = @pPitTranRID,
    @sInputType VARCHAR(10) = @pInputType,
    @sShowCurrent CHAR(1) = @pShowCurrent,
	@sPageSize INT = @pPageSize,
	@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CrtTimestamp	DATETIME2(7), 
		InputType		VARCHAR(10), 
		CheckInSMS		CHAR(1), 
		CheckOutSMS		CHAR(1), 
		EditSMS			CHAR(1), 
		AddCapitalSMS	CHAR(1), 
		PotentialSMS	CHAR(1), 
		FollowSMS		CHAR(1), 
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
        pts.InputType,
        pts.CheckInSMS,
        pts.CheckOutSMS,
        pts.EditSMS,
        pts.AddCapitalSMS,
        pts.PotentialSMS,
        pts.FollowSMS,
        pts.RecStatus,
        pts.UUID,
        pts.UpdBy,
        pts.UpdDT
	FROM dbo.PitTranSMS pts
	WHERE 
		(@sPitTranRID = 0 OR pts.PitTranRID = @sPitTranRID)
		AND (@sInputType = 0 OR pts.InputType = @sInputType)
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
