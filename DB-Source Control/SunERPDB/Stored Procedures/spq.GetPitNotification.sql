SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitNotification]
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pFollowBy			BIGINT,
	@pPitDate			DATE,		
	@pIsRead			CHAR(1) = 'A',			-- A - All / Y - Show 已讀 / N - Show 未讀
	@pPageSize			INT = 999,
	@pPageNum			INT = 1
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo INT = @pCompNo,
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
    @sFollowBy BIGINT = @pFollowBy,
	@sPitDate DATE = @pPitDate,
	@sIsRead CHAR(1) = @pIsRead,
	@sPageSize INT = @pPageSize,
	@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 		
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CrtTimestamp	DATETIME2(7), 
		PitDate			DATE, 
		ReferRID		BIGINT, 
		TableRID		BIGINT, 
		FollowBy		BIGINT, 
		RecType			VARCHAR(30), 
		ContentMsg		NVARCHAR(500),
		RecStatus		CHAR(1), 
		IsRead			CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordCount		INT
	)
	--*/

   
	;WITH tResult AS (
	SELECT 
		pn.RowID,        
        pn.CompNo,
        pn.CageCodeIn,
        pn.CrtTimestamp,
        pn.PitDate,
        pn.ReferRID,
		pn.TableRID,
        pn.FollowBy,
        pn.RecType,
		pn.ContentMsg,
        pn.RecStatus,
        pn.IsRead,
        pn.UpdBy,
        pn.UpdDT
	FROM dbo.PitNotification pn
	WHERE 
		pn.CompNo = @sCompNo
		AND pn.CageCodeIn = @sCageCodeIn
		AND (@sFollowBy = 0 OR (pn.FollowBy = @sFollowBy OR pn.FollowBy = 0))
		AND pn.PitDate = @sPitDate
		AND (@sIsRead = 'A' OR pn.IsRead = @sIsRead)
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.UpdDT DESC, tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
	
END



GO
