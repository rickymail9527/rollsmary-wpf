SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerInsuranceTranDtl]
    (	@pPokaiAppRID VARCHAR(36)='',
		@pPokerTranRID BIGINT=0,
		@pAgentCodeIn VARCHAR(14)='',	
		@pRecStatus VARCHAR(1)='A'
	
    )
AS 
    BEGIN	  

	--CREATE TABLE #temp_Outs(
	--	Outs INT,
	--	InsuranceRate numeric(12,6)
	--)

	--INSERT INTO #temp_Outs 
	--VALUES
	--	(1,31),
	--	(2,16),
	--	(3,10),
	--	(4,8),
	--	(5,6),
	--	(6,5),
	--	(7,4),
	--	(8,3.5),
	--	(9,3),
	--	(10,2.5),
	--	(11,2.3),
	--	(12,2),
	--	(13,1.8),
	--	(14,1.6),
	--	(15,1.4),
	--	(16,1.3),
	--	(17,1.2),
	--	(18,1.1),
	--	(19,1),
	--	(20,0.8);


			
			
		SELECT	pitd.RowID,
		        pt.PokaiAppRID,
				pitd.PokerInsTranRID,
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
				mae.wPokerNickName AS PokerNickName,
				'' AS RecordState
		 FROM dbo.PokerInsuranceTranDtl  pitd
		 INNER JOIN dbo.PokerInsuranceTran pit ON pit.RowID=pitd.PokerInsTranRID
		 INNER JOIN dbo.PokerTran pt ON pt.RowID=pit.PokerTranRID
		 INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pitd.AgentCodeIn
		 LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		 WHERE pitd.RecStatus = @pRecStatus 
		 AND (pt.PokaiAppRID=@pPokaiAppRID OR ISNULL(@pPokaiAppRID,'')='')
		 AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0) AND
         (pitd.AgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='')
			
			       



		
    END;





GO
