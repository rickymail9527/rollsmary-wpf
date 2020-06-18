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

	DECLARE 
		@sCompNo INT = @pCompNo,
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


	;WITH cteTableFollow AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY pttf.CageCodeIn, pttf.TableRID, pttf.FollowBy ORDER BY pttf.CrtTimestamp DESC) AS RowNum,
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
			AND (@sTableRID = 0 OR pttf.TableRID = @sTableRID)
			AND (@sFollowBy = 0 OR pttf.FollowBy = @sFollowBy)
	)
	SELECT
		spttf.RowID,
		spttf.CompNo,
		spttf.CageCodeIn,
		mc.wCName AS CageName,
		spttf.CrtTimestamp,
		spttf.TableRID,
		mt.wTableCName AS TableCName,
		spttf.FollowBy,
		mu.wCName AS FollowByCName,
		spttf.RecStatus,
		spttf.StartDT,
		spttf.UpdBy,
		spttf.UpdDT
	FROM cteTableFollow spttf
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCompNo = spttf.CompNo
		AND mc.wCageCodeIn = spttf.CageCodeIn
	INNER JOIN RollsMary.dbo.mTable mt
		ON mt.wCompNo = spttf.CompNo
		AND mt.wCageCodeIn = spttf.CageCodeIn
		AND mt.RowID = spttf.TableRID
	INNER JOIN RollsMary.dbo.mUsr mu 
		ON mu.RowID = spttf.FollowBy
	WHERE
		spttf.RowNum = 1 
		AND spttf.RecStatus = 'A'
END
GO
