SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranTableFollow]
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pTableRID		BIGINT = 0,
	@pFollowBy		BIGINT = 0

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo INT = @pCompNo,
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
    @sTableRID BIGINT = @pTableRID,
	@sFollowBy BIGINT = @pFollowBy

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CageName		NVARCHAR(30),
		CrtTimestamp	DATETIME2(7), 
		TableRID		BIGINT, 
		TableCName		NVARCHAR(30),
		FollowBy		BIGINT, 
		FollowByCName   NVARCHAR(30),
		RecStatus		CHAR(1), 
		StartDT			DATETIME2(7),
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
	)
	--*/

	CREATE TABLE #sPitTranTableFollow (
		RowNum			BIGINT,
		RowID			BIGINT, 
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CageName		NVARCHAR(30),
		CrtTimestamp	DATETIME2(7), 
		TableRID		BIGINT, 
		TableCName		NVARCHAR(30),
		FollowBy		BIGINT, 
		FollowByCName   NVARCHAR(30),
		RecStatus		CHAR(1), 
		StartDT			DATETIME2(7),
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
	)

	INSERT INTO #sPitTranTableFollow
	(
	    RowNum,
	    RowID,
	    CompNo,
	    CageCodeIn,
	    CageName,
	    CrtTimestamp,
	    TableRID,
	    TableCName,
	    FollowBy,
	    FollowByCName,
	    RecStatus,
	    StartDT,
	    UpdBy,
	    UpdDT
	)
	SELECT 
		ROW_NUMBER() OVER (PARTITION BY pttf.CageCodeIn, pttf.TableRID, pttf.FollowBy ORDER BY pttf.CrtTimestamp DESC) AS RowNum,
		pttf.RowID,
        pttf.CompNo,
        pttf.CageCodeIn,
		mc.wCName AS CageName,
        pttf.CrtTimestamp,
        pttf.TableRID,
		mt.wTableCName AS TableCName,
        pttf.FollowBy,
		mu.wCName AS FollowByCName,
        pttf.RecStatus,
        pttf.StartDT,
        pttf.UpdBy,
        pttf.UpdDT        
	FROM dbo.PitTranTableFollow pttf
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCompNo = pttf.CompNo
		AND mc.wCageCodeIn = pttf.CageCodeIn
	INNER JOIN RollsMary.dbo.mTable mt
		ON mt.wCompNo = pttf.CompNo
		AND mt.wCageCodeIn = pttf.CageCodeIn
		AND mt.RowID = pttf.TableRID
	INNER JOIN RollsMary.dbo.mUsr mu 
		ON mu.RowID = pttf.FollowBy
	WHERE 
	(@sCompNo = 0 OR pttf.CompNo = @sCompNo)
	AND (@sCageCodeIn = '' OR pttf.CageCodeIn = @sCageCodeIn)
	AND (@sTableRID = 0 OR pttf.TableRID = @sTableRID)
	AND (@sFollowBy = 0 OR pttf.FollowBy = @sFollowBy)
	
	SELECT
    spttf.RowID,
    spttf.CompNo,
    spttf.CageCodeIn,
    spttf.CageName,
    spttf.CrtTimestamp,
    spttf.TableRID,
    spttf.TableCName,
    spttf.FollowBy,
    spttf.FollowByCName,
    spttf.RecStatus,
    spttf.StartDT,
    spttf.UpdBy,
    spttf.UpdDT
	FROM #sPitTranTableFollow spttf
	WHERE
	spttf.RowNum = 1 
	AND 
	spttf.RecStatus = 'A'


	IF OBJECT_ID('tempdb..#sPitTranTableFollow') IS NOT NULL
		DROP TABLE #sPitTranTableFollow
END


GO
