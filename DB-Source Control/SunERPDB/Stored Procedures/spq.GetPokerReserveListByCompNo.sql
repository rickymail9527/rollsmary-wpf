SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerReserveListByCompNo]
    (		
		@pCompNo INT=0,
		@pCageCodeIn VARCHAR(14)='',
		@pTableRID BIGINT=0
    )
AS 
    BEGIN	

	SELECT ROW_NUMBER() OVER(PARTITION BY  pt.TableRID	  ORDER BY pr.ReservedDT, pr.CrtTimestamp)  SeqNo,
           pt.GameType,       
           pr.AgentCodeIn,	
		   ISNULL(pa.PokerNickName,'') AS PokerNickName,
		   ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,		  
           pr.CompNo,
		   ISNULL(pr.CageCodeIn,'') AS CageCodeIn,
           pr.PokerTranRID,
           pr.PokerDate,
           pr.ReservedDT,          
           pr.RecStage,        
           ISNULL(mt.wRoomCName,'') AS RoomCName,
		   ISNULL(mt.wRoomEName,'') AS RoomEName,			
		   ISNULL(mt.wTableCName,'') AS TableCName ,
		   ISNULL(mt.wTableEName,'') AS TableEName,
		   pt.TableRID,
		   pr.CustPhoto,
		   pr.CustNickName,
		   pt.CurrCode     
	 FROM dbo.PokerReserve pr
	 INNER JOIN dbo.PokerTran pt ON pt.RowID=pr.PokerTranRID AND pt.RecStage='OPEN'
	 INNER JOIN RollsMary.dbo.mTable  mt ON pt.TableRID=mt.RowID
	 left JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=pr.AgentCodeIn
	 left JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pr.AgentCodeIn
	 WHERE (pr.CompNo=@pCompNo OR ISNULL(@pCompNo,0)=0) AND
			(pr.CageCodeIn=@pCageCodeIn OR ISNULL(@pCageCodeIn,'')='') AND
            (pt.TableRID=@pTableRID OR ISNULL(@pTableRID,0)=0) AND			
            pr.RecStage IN('PENDING','WAITING')
			


	END        







GO
