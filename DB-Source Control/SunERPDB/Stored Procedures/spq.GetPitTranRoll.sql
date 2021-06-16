SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranRoll]
	@pPitTranRID	BIGINT = 0,
	@pShowCurrent	CHAR(1) = 'Y',
	@pIsShiftSum	CHAR(1) = 'N', -- A - All / Y - 截更數 / N - 普通入數
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sPitTranRID BIGINT = @pPitTranRID,
    @sShowCurrent CHAR(1) = @pShowCurrent,
    @sIsShiftSum CHAR(1) = @pIsShiftSum,
	@sPageSize INT = @pPageSize,
	@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		PitDate			DATE, 
		PitYear			VARCHAR(4), 
		PitMonth		VARCHAR(2), 
		CrtTimestamp	DATETIME2(7), 
		Rolling			NUMERIC(18,4), 
		WinLoss			NUMERIC(18,4), 
		TableAmt		NUMERIC(18,4), 
		TmpTableAmt		NUMERIC(18,4), 
		UUID			VARCHAR(30), 
		RecStatus		CHAR(1), 
		IsShiftSum		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordCount		INT
	)
	--*/

	;WITH tResult AS (
	SELECT 
		ptr.RowID,
        ptr.PitTranRID,
        ptr.PitDate,
        ptr.PitYear,
        ptr.PitMonth,
        ptr.CrtTimestamp,
        ptr.Rolling,
        ptr.WinLoss,
		ptr.TableAmt,
		ptr.TmpTableAmt,
        ptr.UUID,
        ptr.RecStatus,
        ptr.IsShiftSum,
        ptr.UpdBy,
        ptr.UpdDT
	FROM dbo.PitTranRoll ptr
	WHERE 
		(@sPitTranRID = 0 OR ptr.PitTranRID = @sPitTranRID)
		AND (@sShowCurrent = 'N' OR (@sShowCurrent = 'Y' AND ptr.RecStatus = 'A'))
		AND (@sIsShiftSum = 'A' OR ptr.IsShiftSum = @sIsShiftSum)
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.RowID,
           tResult.PitTranRID,
           tResult.PitDate,
           tResult.PitYear,
           tResult.PitMonth,
           tResult.CrtTimestamp,
           tResult.Rolling,
           tResult.WinLoss,
           tResult.TableAmt,
           tResult.TmpTableAmt,
           tResult.UUID,
           tResult.RecStatus,
           tResult.IsShiftSum,
           tResult.UpdBy,
           tResult.UpdDT, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
	
END


GO
