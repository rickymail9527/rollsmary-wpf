SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEditTableFollowList]
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pUsrId			VARCHAR(15) = ''

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE 
	@sCompNo INT = @pCompNo,
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
	@sUsrId VARCHAR(15) = @pUsrId,
	@sFollowBy BIGINT = 0

	IF @sUsrId <> ''
	BEGIN
		SELECT @sFollowBy = mu.RowID
		FROM RollsMary.dbo.mUsr mu
		WHERE mu.wUsrId = @sUsrId
	END
	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CageName		NVARCHAR(30),
		CrtTimestamp	DATETIME2(7), 
		TableRID		BIGINT, 
		TableCName		NVARCHAR(30),
		UsrId			VARCHAR(15),
		FollowBy		BIGINT,
		RecStatus		CHAR(1), 
		StartDT			DATETIME2(7),
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
	)
	--*/
	;WITH ctePitTranTableFollow AS(
	SELECT 
		ROW_NUMBER() OVER(PARTITION BY pttf.CageCodeIn, pttf.FollowBy, pttf.TableRID ORDER BY pttf.CrtTimestamp DESC) AS RowNum, 
		pttf.RowID,
        pttf.CompNo,
        pttf.CageCodeIn,
        pttf.CrtTimestamp,
        pttf.TableRID,
        pttf.FollowBy,
        pttf.RecStatus,
        pttf.StartDT,
        pttf.UpdBy,
        pttf.UpdDT        
	FROM dbo.PitTranTableFollow pttf
	WHERE 
		(@sCompNo = 0 OR pttf.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR pttf.CageCodeIn = @sCageCodeIn)
		AND (@sFollowBy = 0 OR pttf.FollowBy = @sFollowBy)
		--AND pttf.RecStatus = 'A'
	)
	--SELECT * FROM ctePitTranTableFollow
	SELECT
		cpttf.RowID,
        cpttf.CompNo,
        cpttf.CageCodeIn,
		mc.wCName AS CageName,
        cpttf.CrtTimestamp,
        cpttf.TableRID,
		mt.wTableCName AS TableCName,
        mu.wUsrId AS UsrId,
		cpttf.FollowBy AS FollowBy,
        cpttf.RecStatus,
        cpttf.StartDT,
        cpttf.UpdBy,
        cpttf.UpdDT        
	FROM ctePitTranTableFollow cpttf
	INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = cpttf.FollowBy
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCompNo = cpttf.CompNo
		AND mc.wCageCodeIn = cpttf.CageCodeIn
	INNER JOIN RollsMary.dbo.mTable mt
		ON mt.wCompNo = cpttf.CompNo
		AND mt.wCageCodeIn = cpttf.CageCodeIn
		AND mt.RowID = cpttf.TableRID
	WHERE	
	cpttf.RowNum = 1
	AND
	cpttf.RecStatus = 'A'

END

GO
