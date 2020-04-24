SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranCapital]
	@pPitTranRID	BIGINT = 0,
	@pRecType		VARCHAR(10) = '',	-- CAPITAL / LEAVE
	@pRecStatus		CHAR(1) = '', -- '' - All / 'A' - Active / 'T' - Del
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sPitTranRID BIGINT = @pPitTranRID,
		@sRecType VARCHAR(10) = @pRecType,
		@sRecStatus CHAR(1) = @pRecStatus,
		@sPageSize INT = @pPageSize,
		@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		SeqNo			INT, 
		PitDate			DATE, 
		PitYear			VARCHAR(4), 
		PitMonth		VARCHAR(2), 
		CrtTimestamp	DATETIME2(7), 
		RecType			VARCHAR(10), 
		LeaveAction		VARCHAR(10), 
		Amt				NUMERIC(18,4), 
		AmtType			VARCHAR(10), 
		IsAddCapital	CHAR(1), 
		UUID			VARCHAR(30), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecStatus		CHAR(1),
		VoidUUID		VARCHAR(30),
		VoidBy			BIGINT,
		VoidDT			DATETIME2(7), -- null
		RecordCount		INT
	)
	--*/

	;WITH tResult AS (
	SELECT 
		ptc.RowID,
        ptc.PitTranRID,
        ptc.SeqNo,
        ptc.PitDate,
        ptc.PitYear,
        ptc.PitMonth,
        ptc.CrtTimestamp,
        ptc.RecType,
        ptc.LeaveAction,
        ptc.Amt,
        ptc.AmtType,
        ptc.IsAddCapital,
        ptc.UUID,
        ptc.UpdBy,
        ptc.UpdDT,
		ptc.RecStatus,
		ptc.VoidUUID,
		ptc.VoidBy,
		ptc.VoidDT
	FROM dbo.PitTranCapital ptc
	WHERE 
		(@sPitTranRID = 0 OR ptc.PitTranRID = @sPitTranRID)
		AND (@sRecType = '' OR ptc.RecType = @sRecType)
		AND (@sRecStatus = '' OR ptc.RecStatus = @sRecStatus)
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
