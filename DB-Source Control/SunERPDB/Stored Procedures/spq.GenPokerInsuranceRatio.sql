SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GenPokerInsuranceRatio]
    (	
		@PokerTranRid BIGINT=0,
		@PokaiAppRID VARCHAR(36)=''	
    )
AS 
BEGIN
	--DECLARE @PokerTranRid BIGINT=0,
	--	@PokaiAppRID VARCHAR(36) = '01D5DK2ZJ59G7YEXWFES2EKDTN'

	DECLARE @sPokerInsRID BIGINT=0;

	WITH cteLastPokerInsRID AS (
		SELECT TOP 1 pit.RowID FROM PokerTran pt
		INNER JOIN  dbo.PokerInsuranceTran pit  ON pt.RowID=pit.PokerTranRID 
		 WHERE 
			  pt.RowID=@PokerTranRid 
		 or  pt.PokaiAppRID=@PokaiAppRID 
		 AND  (@PokaiAppRID='' OR @PokerTranRid=0)
		 ORDER BY pit.SeqNo DESC
	)
	SELECT @sPokerInsRID=cteLastPokerInsRID.RowID FROM cteLastPokerInsRID

	--for dbml
	DECLARE @rtn TABLE(
		AgentCodeIn　VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AgentNickName NVARCHAR(40),
		AgentPokerNickName NVARCHAR(50),
		Ratio NUMERIC(12,6),
		RecordState VARCHAR(1)
	)
	
	--SELECT * FROM @rtn
--	RETURN
	--*/            	
	IF (SELECT COUNT(1) FROM dbo.PokerInsuranceRatio WHERE PokerInsTranRID = @sPokerInsRID) > 0 BEGIN
		;WITH  ctePokerInsRatioAgentList AS (
			SELECT AgentCodeIn,
					Ratio				
			FROM dbo.PokerInsuranceRatio WHERE PokerInsTranRID=@sPokerInsRID				
		),ctePokerTranAgentList AS (
			SELECT DISTINCT  mal.wLvlAgentCodeIn AS AgentCodeIn ,
							 0 AS Ratio
			FROM dbo.PokerTran pt
			INNER JOIN dbo.PokerTranAgent pta ON pta.PokerTranRID=pt.RowID  AND  pta.RecStatus='A' AND pta.RecStage='ACTIVE' 
			INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn=pta.AgentCodeIn AND mal.wAgentLevel=4
			left JOIN ctePokerInsRatioAgentList ctePiral ON mal.wLvlAgentCodeIn = ctePiral.AgentCodeIn
			WHERE 	  (pt.RowID=@PokerTranRid   OR @PokerTranRid=0)
				 AND  (pt.PokaiAppRID=@PokaiAppRID  OR @PokaiAppRID='')
				 AND ctePiral.AgentCodeIn IS NULL		
		),cteResult AS(
			SELECT AgentCodeIn,
				   Ratio,
				   'N' AS RecordState
			FROM ctePokerInsRatioAgentList
			UNION ALL 
			SELECT AgentCodeIn,
				   Ratio,
				   'I' AS RecordState
			FROM ctePokerTranAgentList				
		)
		INSERT into  @rtn
		SELECT cr.AgentCodeIn,
			   ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS AgentCName,
			   ma.wNickName AS AgentNickName,
			   mae.wPokerNickName AS AgentPokerNickName,
			   cr.Ratio,
			   cr.RecordState
	    FROM cteResult cr
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = cr.AgentCodeIn	
		INNER JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn

			 SELECT AgentCodeIn,
                AgentCode_Display,
                AgentCName,
                AgentNickName,
                AgentPokerNickName,
                Ratio,
                RecordState FROM @rtn
	END ELSE
	BEGIN		         	
	  ;WITH ctePokerTranAgentList AS (
			SELECT pta.AgentCodeIn,
				   mal.wLvlAgentCodeIn 
			FROM dbo.PokerTran pt
			INNER JOIN dbo.PokerTranAgent pta ON pta.PokerTranRID=pt.RowID 
			INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn=pta.AgentCodeIn AND mal.wAgentLevel=4 AND  pta.RecStatus='A' AND pta.RecStage='ACTIVE' 
			WHERE 	  pt.RowID=@PokerTranRid 
					 or  pt.PokaiAppRID=@PokaiAppRID 
					 AND  (@PokaiAppRID='' OR @PokerTranRid=0)
		)                 
		INSERT into  @rtn
		SELECT wLvlAgentCodeIn AS AgentCodeIn,
			   ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS AgentCName,
			   ma.wNickName AS AgentNickName,
			   mae.wPokerNickName AS AgentPokerNickName,
			--   COUNT(wLvlAgentCodeIn) * CAST(5 AS NUMERIC(12,6)) AS Ratio
			   0 AS Ratio,
			   'I' AS RecordState
		 FROM ctePokerTranAgentList
		 INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = wLvlAgentCodeIn
		 INNER JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		 GROUP BY wLvlAgentCodeIn,ma.wAgentCode_Display,ma.wCName,ma.wNickName,mae.wPokerNickName



		 SELECT AgentCodeIn,
                AgentCode_Display,
                AgentCName,
                AgentNickName,
                AgentPokerNickName,
                Ratio,
                RecordState FROM @rtn
	END            
END








GO
