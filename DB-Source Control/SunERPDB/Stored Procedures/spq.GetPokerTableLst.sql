SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerTableLst]
    (		
		@pCompNo INT=0,
		@pCageCodeIn VARCHAR(14)=''
    )
AS 

	--DECLARE		@pCompNo INT=90,
	--	@pCageCodeIn VARCHAR(14)=''
BEGIN	

	;WITH cteGameType AS (
		SELECT wSeqNo AS RowID,wTitle AS wCName,wCode AS wName,wActive AS wStatus,wUpdDt AS wCreateTime,wUpdDt,wUpdBy
		FROM RollsMary.dbo.mLookUp WHERE wType = 'GameType' AND wActive = 'Y' AND wTitle='POKER' 
	), ctePokerTranAgentCount AS (
		SELECT COUNT(1) AS PokerAgentCount, pt.RowID AS PokerTranRID
		FROM cteGameType cgt
		INNER JOIN RollsMary.dbo.mTable AS mt ON mt.wGameRid = cgt.RowID
		INNER JOIN dbo.PokerTran AS pt ON pt.TableRID = mt.RowID
		INNER JOIN dbo.PokerTranAgentRoll AS ptar ON ptar.PokerTranRID = pt.RowID AND ptar.RecStatus = 'A'
		GROUP BY pt.RowID
	), ctePokerReserveAgentCount AS (
		SELECT  COUNT(1) AS PokerReserveCount, pt.RowID AS PokerTranRID
		FROM cteGameType cgt
		INNER JOIN RollsMary.dbo.mTable AS mt ON mt.wGameRid = cgt.RowID
		INNER JOIN dbo.PokerTran AS pt ON pt.TableRID = mt.RowID
		INNER JOIN dbo.PokerReserve AS pr ON pr.PokerTranRID = pt.RowID AND pr.RecStatus = 'T' AND pr.RecStage = 'ACTIVE'
		GROUP BY pt.RowID
	)
	SELECT mt.RowID AS TableRID,
	       mt.wRoomCName AS RoomCName,
	  	   ISNULL(mt.wRoomEName,'') AS RoomEName,			
		   mt.wTableCName AS TableCName ,
		   ISNULL( mt.wTableEName,'') AS TableEName,
		   mt.wCompNo AS CompNo,
		   mt.wCageCodeIn  AS CageCodeIn,
		   ISNULL( lul.Title,'')  AS PokerGameType,
		   pt.SmallBlind,
		   pt.BigBlind,
		   pt.CurrCode,
		   ISNULL(cptac.PokerAgentCount,0) + ISNULL(cprac.PokerReserveCount,0) AS TotalPlayerCount,
		   --ISNULL(cptac.PokerAgentCount,0) AS PokerTranAgentCount,
		   --ISNULL(cprac.PokerReserveCount,0) AS PokerReserveCount,
		   pt.MaxPlayer
	FROM PokerTran pt 
	INNER JOIN RollsMary.dbo.mTable mt ON pt.TableRID = mt.RowID
	INNER JOIN cteGameType ctegt ON ctegt.RowID=mt.wGameRid	
	LEFT JOIN dbo.LookUpLang lul ON RecType='POKER_GAME_TYPE' AND RecCode = pt.TableType AND lul.Lang='zh-TW'
	LEFT JOIN ctePokerTranAgentCount cptac ON cptac.PokerTranRID = pt.RowID
	LEFT JOIN ctePokerReserveAgentCount cprac ON cprac.PokerTranRID = pt.RowID
	WHERE (mt.wCompNo=@pCompNo OR @pCompNo=0)
	  AND (mt.wCageCodeIn=@pCageCodeIn OR @pCageCodeIn='')	
	  AND mt.wStatus = 'O' --AND mt.wTableCName <> 'pk2623'
	  --AND pt.GameType = 'open_area' 
	  AND pt.RecStatus = 'A' AND pt.RecStage = 'OPEN'
		

END        

GO
