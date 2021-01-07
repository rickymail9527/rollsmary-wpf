SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPokerReserveLst]
    (
		@pPokaiAppRID VARCHAR(36)='',
		@pPokerTranRID BIGINT=0,
		@pAgentCodeIn  VARCHAR(14)='',
		@pCompNo INT=0,
		@pCageCodeIn VARCHAR(14)='',
		@pGameType VARCHAR(15)='',
		@pPokerDate DATE,
		@pPokerTranRecStage varchar(10)='',
		@pTableCodeIn VARCHAR(14)=''
    )
AS 
    BEGIN

	SELECT pr.RowID AS PokerReserveRID,
	       pr.GameType,
		   pr.PokerAgentRollRID,
		   pr.AgentCodeIn,
		   ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,
		   ISNULL(ma.wCName,pa.PokerNickName) AS AgentCName,
		   pr.CompNo,
		   pr.CageCodeIn,
		   pt.TableRID,
	       mt.wTableCName AS TableCName,
		   mc.wCName AS CompCName,
		   mc.wEName AS CompEName,
		   pr.PokerTranRID,
		   pt.RefNo,
		   pr.PokerDate,
		   pr.ReservedDT,
		   pr.ReservedCount,
		   pr.RecStatus,
		   pr.RecStage,
		   pr.CrtBy,
		   pr.CrtTimestamp,
		   ISNULL(mu.wCName,'') AS  UpdByCName,
		   pr.UpdDT,
		   ISNULL(pa.PokerNickName,'') AS PokerNickName,
		   ISNULL(pa.AgentCodeIn,'') AS PokerAgentCodeIn,
		   (CASE WHEN pr.RecStage IN ('WAITING')  THEN ROW_NUMBER() OVER(PARTITION BY pr.PokerTranRID,(CASE WHEN pr.RecStage IN ('WAITING') THEN 1 ELSE 0  END )ORDER BY pr.ReservedDT,pr.CrtTimestamp) ELSE '' END) AS RankingOrder,
		   pr.CustPhoto,
		   pr.CustName,
		   pr.CustNickName,
		   pr.CustID,
		   pr.PokerCentreRID
	FROM PokerReserve pr
	INNER JOIN dbo.PokerTran pt ON pt.RowID = pr.PokerTranRID
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pr.AgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany mc ON pr.CompNo = mc.wCompNo
	INNER JOIN RollsMary.dbo.mTable mt ON mt.RowID = pt.TableRID
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = pr.UpdBy
	LEFT JOIN dbo.PokerAgent pa ON pr.AgentCodeIn = pa.AgentCodeIn OR pr.AgentCodeIn = pa.RowID
	 WHERE 
	  (pr.PokerTranRID = @pPokerTranRID OR ISNULL(@pPokerTranRID,0) = 0 ) 
	  AND (pt.PokaiAppRID=@pPokaiAppRID  OR ISNULL(@pPokaiAppRID,'')='')
	   AND (pr.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '' )
	   AND(pr.CompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0 )
	   AND(pr.CageCodeIn = @pCageCodeIn  OR ISNULL(@pCageCodeIn,'') = '' )
	   AND (pt.GameType = @pGameType OR ISNULL(@pGameType,'') = '')
	   AND pr.RecStatus = 'A'
	   AND (pt.PokerDate=@pPokerDate OR ISNULL(@pPokerDate,'')='')
	   AND (pt.RecStage =@pPokerTranRecStage OR ISNULL(@pPokerTranRecStage,'')='')
	   AND (pt.TableRID=@pTableCodeIn OR ISNULL(@pTableCodeIn,'')='')
	ORDER BY mt.wTableCName,pt.RefNo ASC,
	pr.ReservedDT,pr.CrtTimestamp
	
    END;
				




GO
