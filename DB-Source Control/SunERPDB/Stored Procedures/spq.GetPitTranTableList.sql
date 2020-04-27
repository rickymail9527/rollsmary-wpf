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
		IsPoker			CHAR(1)
	)
	--*/

	CREATE TABLE #sFollowTable (
		TableRID		BIGINT
	)

	;WITH cteMaxRec AS (
		SELECT 		
			pttf.CompNo,
			pttf.CageCodeIn,
			pttf.TableRID,
			MAX(pttf.CrtTimestamp) AS CrtTimestamp        
		FROM dbo.PitTranTableFollow pttf
		WHERE 
			(pttf.CompNo = @pCompNo OR @pCompNo = 0)
			AND (pttf.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
			AND @pFollowBy = pttf.FollowBy
		GROUP BY 
			pttf.CompNo,
            pttf.CageCodeIn,
            pttf.TableRID
	)
	INSERT INTO #sFollowTable
	(
	    TableRID
	)
	SELECT pttf.TableRID
	FROM dbo.PitTranTableFollow pttf
	INNER JOIN cteMaxRec cmr
		ON cmr.CompNo = pttf.CompNo
		AND cmr.CageCodeIn = pttf.CageCodeIn
		AND cmr.TableRID = pttf.TableRID
		AND cmr.CrtTimestamp = pttf.CrtTimestamp
	WHERE 
		pttf.RecStatus = 'A'


	SELECT 		
        mt.wCompNo AS CompNo,
        mt.wCageCodeIn AS CageCodeIn,
        mt.RowID AS TableRID,
		mt.wRoomCName AS RoomCName,
        mt.wTableCName AS TableCName,
        mt.wGameRid AS GameID,
		CASE WHEN sft.TableRID IS NULL THEN 'N' ELSE 'Y' END AS IsFollow,
		CASE WHEN mt.wGameRid = 5 THEN 'Y' ELSE 'N' END AS IsPoker
	FROM RollsMary.dbo.mTable mt
	LEFT JOIN #sFollowTable sft
		ON mt.RowID = sft.TableRID
	WHERE 
		(mt.wCompNo = @pCompNo OR @pCompNo = 0)
		AND (mt.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
		AND mt.wStatus = 'O'

	IF OBJECT_ID('tempdb..#sFollowTable') IS NOT NULL 
		DROP TABLE #sFollowTable
END

GO
