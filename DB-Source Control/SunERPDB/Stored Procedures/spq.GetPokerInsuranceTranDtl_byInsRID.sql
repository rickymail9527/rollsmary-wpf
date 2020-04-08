SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerInsuranceTranDtl_byInsRID]
    (	
		@pPokerInsTranRID BIGINT
    )
AS 
    BEGIN	  		
	
		SELECT	pitd.RowID,
		        pt.PokaiAppRID,
				pitd.PokerInsTranRID,
				pit.RecStatus AS PokerInsTranRecStatus,
				ma.wAgentCodeIn AS AgentCodeIn,
				pitd.RecType,
				pitd.InsuranceAmt,
				pitd.InsuranceRate,
				pitd.Outs,
				pitd.RecStatus,
				pitd.RecStage,
				pitd.Amount,
				pitd.UpdBy,
				pitd.UpdDT,
				pitd.CardDetail,
				pitd.CrtBy,
				pitd.CrtTimestamp,
				ma.wAgentCode_Display  AS AgentCodeDisplay,
				ma.wCName AS AgentCName,
				ma.wNickName AS AgentNickName,
				mae.wPokerNickName AS PokerNickName				
		 FROM dbo.PokerInsuranceTranDtl  pitd
		 INNER JOIN dbo.PokerInsuranceTran pit ON pit.RowID=pitd.PokerInsTranRID
		 INNER JOIN dbo.PokerTran pt ON pt.RowID=pit.PokerTranRID
		 INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pitd.AgentCodeIn
		 LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		 WHERE PokerInsTranRID=@pPokerInsTranRID AND pitd.RecStatus='T'

		
    END;


GO
