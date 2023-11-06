SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranTableList]
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pFollowBy		BIGINT = 0

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		TableRID		BIGINT,
		RoomCName		NVARCHAR(30),
		TableCName		NVARCHAR(30),
		GameID			BIGINT,
		IsFollow		CHAR(1),
		IsPoker			CHAR(1),
		FollowerCNameDisplay NVARCAHR(2000)
	)
	--*/

	DECLARE
	@sCompNo		INT = @pCompNo,
	@sCageCodeIn	VARCHAR(14) = @pCageCodeIn,
	@sFollowBy		BIGINT = @pFollowBy

	CREATE TABLE #sFollowTable (
		TableRID		BIGINT
	)

	CREATE TABLE #sFollowList (
		RowNum			BIGINT,
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		TableRID		BIGINT,
		FollowBy		BIGINT,
		RecStatus		CHAR(1)
		
	)

	CREATE TABLE #sTableFollowers (
		TableRID		BIGINT,
		FollowerCNameDisplay NVARCHAR(2000)
	)


	INSERT INTO #sFollowList
	(
	    RowNum,
	    CompNo,
	    CageCodeIn,
	    TableRID,
	    FollowBy,
	    RecStatus
	)
	SELECT  	
		ROW_NUMBER() OVER(PARTITION BY pttf.TableRID, pttf.FollowBy ORDER BY pttf.CrtTimestamp DESC) AS RowNum, 	
		pttf.CompNo,
		pttf.CageCodeIn,
		pttf.TableRID,
		pttf.FollowBy,
		pttf.RecStatus	
	FROM dbo.PitTranTableFollow AS pttf
		WHERE 
		(pttf.CompNo = @sCompNo OR @sCompNo = 0)
		AND (pttf.CageCodeIn = @sCageCodeIn OR @sCageCodeIn = '')


	-- 搵番USER FOLLOW 緊既枱
	INSERT INTO #sFollowTable
	(
	    TableRID
	)
	SELECT 
		sfl.TableRID
	FROM #sFollowList sfl
	WHERE
	sfl.RecStatus = 'A' 
	AND 
	sfl.RowNum = 1
	AND
    sfl.FollowBy = @sFollowBy


	-- 搵番 有人FOLLOW 既枱 既人
	INSERT INTO #sTableFollowers
	(
	    TableRID,
	    FollowerCNameDisplay
	)
	SELECT
	sfl.TableRID,
	STRING_AGG(mu.wCName, ',') AS FollowerCNameDisplay
	FROM #sFollowList sfl
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = sfl.FollowBy
	WHERE
	sfl.RecStatus = 'A' 
	AND 
	sfl.RowNum = 1
	GROUP BY
	sfl.TableRID


	SELECT 		
        mt.wCompNo AS CompNo,
        mt.wCageCodeIn AS CageCodeIn,
        mt.RowID AS TableRID,
		mt.wRoomCName AS RoomCName,
        mt.wTableCName AS TableCName,
        mt.wGameRid AS GameID,
		CASE WHEN sft.TableRID IS NULL THEN 'N' ELSE 'Y' END AS IsFollow,
		CASE WHEN mt.wGameRid = 5 THEN 'Y' ELSE 'N' END AS IsPoker,
		ISNULL(stf.FollowerCNameDisplay, N'') AS FollowerCNameDisplay
	FROM RollsMary.dbo.mTable mt
	LEFT JOIN #sFollowTable sft
		ON mt.RowID = sft.TableRID
	LEFT JOIN #sTableFollowers AS stf
		ON mt.RowID = stf.TableRID
	WHERE 
		(mt.wCompNo = @sCompNo OR @sCompNo = 0)
		AND (mt.wCageCodeIn = @sCageCodeIn OR @sCageCodeIn = '')
		AND mt.wStatus = 'O'
	ORDER BY
		mt.wTableCName

	IF OBJECT_ID('tempdb..#sFollowTable') IS NOT NULL 
		DROP TABLE #sFollowTable

	IF OBJECT_ID('tempdb..#sFollowList') IS NOT NULL 
		DROP TABLE #sFollowList

	IF OBJECT_ID('tempdb..#sTableFollowers') IS NOT NULL 
		DROP TABLE #sTableFollowers
	

END

GO
