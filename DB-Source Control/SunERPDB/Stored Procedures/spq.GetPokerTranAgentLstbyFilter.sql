SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerTranAgentLstbyFilter]
    (	
		@AgentCodeIn VARCHAR(14)='',
		@TranAgentRecStatus VARCHAR(10)='',
		@CompNo  INT=0,
		@StartDateTime DATE,
		@EndDateTime DATE,
		@CurrCode varchar(3)='',	
		@RecStatus VARCHAR(10)='',
		@TableCodeIn VARCHAR(14)
    )
AS 

    BEGIN

	;WITH  ctePokerTranAgentRoll AS (
		SELECT DISTINCT ptar.RowID  AS PokerTranAgentRollRID ,ptar.PokerAgentRollRID ,ptar.PokerTranRID,ptar.RecStatus,ptar.CustCName FROM dbo.PokerTran pt		
		INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID = pt.RowID 
		INNER JOIN SUNERP.dbo.PokerAgentRoll par ON
			 par.RowID=ptar.PokerAgentRollRID 
			 AND (par.AgentCodeIn=ISNULL(@AgentCodeIn,'') 	OR ISNULL(@AgentCodeIn,'')='')
			 AND (par.RecStage=@TranAgentRecStatus OR @TranAgentRecStatus='')
	),ctePokerTranRid AS(
		 SELECT  DISTINCT pt.RowID AS PokerTranRID
		 FROM dbo.PokerTran pt
		 INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID
		 INNER JOIN ctePokerTranAgentRoll ctePta ON ctePta.PokerTranAgentRollRID = ptar.RowID
		 LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pt.CompNo
		 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = pt.UpdBy
		 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID = pt.CrtBy
		 LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID = pt.TableRID
		 LEFT JOIN RollsMary.dbo.mCage mCage ON mCage.wCageCodeIn = pt.CageCodeIn
		 WHERE (pt.CompNo = @CompNo OR @CompNo = 0 )
		   AND (pt.RecStage=@RecStatus OR @RecStatus = '') AND
		   (pt.CurrCode=@CurrCode OR @CurrCode='')
		   AND ((pt.PokerDate >= @StartDateTime AND pt.PokerDate <= @EndDateTime) or
		   (pt.PokerDate >= @StartDateTime AND @EndDateTime IS NULL) or
		   (@StartDateTime IS NULL AND pt.PokerDate <= @EndDateTime) OR
		   (@StartDateTime IS NULL AND @EndDateTime IS NULL)) AND
		   (pt.TableRID=@TableCodeIn OR ISNULL(@TableCodeIn,'')='')
	   )
    SELECT   pt.RowID AS PokerTranRID,
			 pt.PokaiAppRID ,
			-- par.RowID AS PokerAgentRollRID,
			 par.AgentCodeIn,			
			 ma.wAgentCode_Display AS AgentCode_Display ,
			 ma.wCName AS Agent_CName,
			 ma.wNickName AS Agent_NickName,
			 ISNULL(pa.PokerNickName,'') AS PokerNickName,	
		--	 pta.CapitalAmt,
		--	 pta.ChipAmt,
		--	 cptcp.PendingAmount,
		--	 pta.TableChipAmt,
		--	 pta.WinLossAmt,
		--	 pta.StartDT ,
		--	 pta.EndDT ,
		   	ptar.RecStatus AS PokerTranAgentRollStatus,
			CASE WHEN ptar.RecStatus='A' THEN 'ACTIVE' ELSE 'TERM' END AS RecStage,
			ptar.CustCName
		--	 par.RecStage
		--	 pta.UpdBy,
		--	 mu.wCName AS UpdByCName,
		--	 pta.UpdDT,
		--	 pta.CompCommRate,
		--	 pta.AgentCommRate,
		--	 pta.IsOwner,
		--	 pta.CrtTimestamp,
		--	 pta.CrtBy,
		--	 mu2.wCName AS CrtByCName
	 FROM dbo.PokerTran pt
	 INNER JOIN ctePokerTranRid ctept ON ctept.PokerTranRID=pt.RowID
	 INNER JOIN ctePokerTranAgentRoll ptar ON ptar.PokerTranRID=ctept.PokerTranRID	
	 INNER JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID = par.RowID  
	 LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
	 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
	 LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=ma.wAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=par.UpdBy
	 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
	 	 	ORDER BY (CASE WHEN ptar.RecStatus = 'A' THEN 1 
				  WHEN ptar.RecStatus = 'T' THEN 2 ELSE 3 END)
	 /*
	 
	ORDER BY (CASE WHEN par.RecStage = 'ACTIVE' THEN 1 
				  WHEN par.RecStage = 'PENDING' THEN 2
				  WHEN par.RecStage = 'INVITE' THEN 3
				  WHEN par.RecStage = 'TERM' THEN 4 ELSE 5 END)
				  	 */

		
    END;


	






GO
