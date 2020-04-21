SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerSettlementTran]
    (
		@PokaiAppRID VARCHAR(36),
		@PokerTranRid BIGINT=0
    )
AS 
    BEGIN	  
	
	SELECT   pst.AgentCodeIn,
			 ma.wAgentCode_Display AS AgentCode_Display ,
			 ma.wCName AS Agent_CName,
			 ma.wNickName AS Agent_NickName,
			 mae.wPokerNickName AS PokerNickName,		
		     pst.CommissionAmt,
			 pst.InsuranceWLAmt,
			 pst.TotalAmt,
			 pst.UpdBy,
			 mu.wCName AS UpdByCName
	 FROM dbo.PokerSettlementTran pst
		INNER JOIN dbo.PokerTran pt ON pt.RowID=pst.PokerAgentRollRID AND 1 <> 1
		 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pst.AgentCodeIn
		 LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn=ma.wAgentCodeIn
		  LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=pst.UpdBy
	 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=pst.CrtBy
	 WHERE (pst.PokerAgentRollRID=@PokerTranRid OR pst.PokerAgentRollRID=0)	AND
			(pt.PokaiAppRID=@PokaiAppRID OR @PokaiAppRID='')	 
		
    END;
		
GO
