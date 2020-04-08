SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerInsuranceRatio]
    (
		@pPokaiAppRID VARCHAR(36),
		@pPokerTranRid BIGINT=0,
		@pPokerInsTranRID BIGINT,
		@pStatus VARCHAR(1)
    )
AS 
    BEGIN	  
	
	SELECT pir.PokerInsTranRID,
		   pir.AgentCodeIn,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS Agent_CName,
		   ma.wNickName AS Agent_NickName,
		   mae.wPokerNickName AS PokerNickName,
		   pir.Ratio,
		   pir.UpdBy,
		   pir.UpdDT		   		   		
	FROM PokerTran pt 
	INNER JOIN dbo.PokerInsuranceTran pit ON pit.PokerTranRID=pt.RowID
	INNER JOIN dbo.PokerInsuranceRatio pir ON pir.PokerInsTranRID=pit.RowID
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pir.AgentCodeIn
	INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn=ma.wAgentCodeIn     
	WHERE (pt.RowID=@pPokerTranRid OR @pPokerTranRid=0) AND (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='') AND (pit.RowID = @pPokerInsTranRID OR @pPokerInsTranRID = 0)
	AND (pit.RecStatus = 'A' OR @pStatus = '')

	 
		
    END;
	
GO
