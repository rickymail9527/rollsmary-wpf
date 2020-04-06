SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerTranAgentCapitalLst]
    (	
		
		@pPokaiAppRID VARCHAR(36)='',
		@pPokerTranRID BIGINT=0,
		@pTableRID  BIGINT=0,
		@pCompNo INT=0
    )
AS 
    BEGIN

	
	
		
	;WITH ctePokerTranAgentRoll AS (
		 SELECT ROW_NUMBER() OVER (PARTITION BY PokerAgentRollRID ORDER BY StartDT ) AS RowNum,
						RowID,
						PokerTranRID,
						PokerAgentRollRID,
						AgentCodeIn,
						ptar.SeatID,
						ptar.SeatType,
						ptar.StartDT,
						ptar.EndDT,
					    RecStatus		 
		  FROM  dbo.PokerTranAgentRoll ptar
	),ctePokerTranAgentRollV2 AS (
		 SELECT ROW_NUMBER() OVER (PARTITION BY ptar.PokerAgentRollRID ORDER BY ptar.StartDT DESC) AS RowNum,
						ptar.RowID,
						ptar.PokerTranRID,
						ptar.PokerAgentRollRID,
						ptar.AgentCodeIn,
						ptar.SeatID,
						ptar.SeatType,
						cteptar.StartDT,
						ptar.EndDT,
					    ptar. RecStatus		 
		  FROM  dbo.PokerTranAgentRoll ptar
		  LEFT JOIN ctePokerTranAgentRoll cteptar ON cteptar.PokerAgentRollRID = ptar.PokerAgentRollRID AND cteptar.RowNum=1 
	)
	SELECT  ptar.RowID AS PokerTranAgentRollRID,
	        par.RowID AS PokerAgentRollRID,
			par.AgentCodeIn,
			ptc.RowID AS PokerAgentRollCapitalRID,
			ptc.SeqNo,
			CONVERT(DATE,ptc.CrtTimestamp) AS CrtDate,
			ptc.RecType,
			ptc.LeaveAction,
			ptc.Amt,
			ptc.AmtType,
			ptc.IsAddCapital,
			ptc.VoidBy,
			ptc.VoidDT,
			ptc.RowID
	FROM dbo.PokerTran pt
	INNER JOIN ctePokerTranAgentRollV2 ptar ON ptar.PokerTranRID = pt.RowID  --AND ptar.RecStatus='A'
	INNER JOIN dbo.PokerAgentRoll par ON par.RowID=ptar.PokerAgentRollRID
	INNER JOIN dbo.PokerAgentRollCapital ptc ON par.RowID=ptc.PokerAgentRollRID AND  ptar.RowID=ptc.PokerTranAgentRollRID
		WHERE  ((pt.TableRID=@pTableRID AND pt.RecStage='OPEN' AND pt.RecStatus='A') OR ISNULL(@pTableRID,0)=0)
			 AND (pt.PokaiAppRID=@pPokaiAppRID  OR ISNULL(@pPokaiAppRID,'')='')
			  AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)
			  AND (pt.CompNo=@pCompNo OR ISNULL(@pCompNo,0)=0)
			  AND  ptc.RecStatus='A'
			 

	/*

	;WITH cteTableActivePokerTran as(
		SELECT TOP 1 pt.TableRID, pt.RowID,pt.CompNo,pt.PokaiAppRID,RecStage,pt.RecStatus FROM dbo.PokerTran pt 
		WHERE  ((pt.TableRID=@pTableRID AND pt.RecStage='OPEN' AND pt.RecStatus='A') OR ISNULL(@pTableRID,0)=0)
			 AND (pt.PokaiAppRID=@pPokaiAppRID  OR ISNULL(@pPokaiAppRID,'')='')
			  AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)
			  AND (pt.CompNo=@pCompNo OR ISNULL(@pCompNo,0)=0)
			 
		ORDER BY pt.CrtTimestamp desc
	)
	SELECT  ptar.RowID AS PokerTranAgentRollRID,
	        par.RowID AS PokerAgentRollRID,
			par.AgentCodeIn,
			ptc.RowID AS PokerAgentRollCapitalRID,
			ptc.SeqNo,
			CONVERT(DATE,ptc.CrtTimestamp) AS CrtDate,
			ptc.RecType,
			ptc.LeaveAction,
			ptc.Amt,
			ptc.AmtType,
			ptc.IsAddCapital,
			ptc.VoidBy,
			ptc.VoidDT
	FROM cteTableActivePokerTran pt
	INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID = pt.RowID  --AND ptar.RecStatus='A'
	INNER JOIN dbo.PokerAgentRoll par ON par.RowID=ptar.PokerAgentRollRID
	INNER JOIN dbo.PokerAgentRollCapital ptc ON par.RowID=ptc.PokerAgentRollRID 
	WHERE ptc.RecStatus='A'
	*/
		
    END;
	








GO
