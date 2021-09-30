SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPokerTranAgentLstWithProvisionalbyFilter]
    (	
		@pAgentCodeIn VARCHAR(14)='',
		@pTranAgentRecStatus VARCHAR(10)='',
		@pCompNo  INT=0,
		@pStartDateTime DATE,
		@pEndDateTime DATE,
		@pCurrCode VARCHAR(3)='',	
		@pRecStatus VARCHAR(10)='',
		@pTableCodeIn VARCHAR(14)
    )
AS 

    BEGIN

	;WITH  ctePokerTranAgentRoll AS (
		SELECT DISTINCT ptar.RowID  AS PokerTranAgentRollRID ,ptar.PokerAgentRollRID ,ptar.PokerTranRID,ptar.RecStatus FROM dbo.PokerTran pt		
		INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID = pt.RowID 
		INNER JOIN SUNERP.dbo.PokerAgentRoll par ON
			 par.RowID=ptar.PokerAgentRollRID 
			 AND (par.AgentCodeIn=ISNULL(@pAgentCodeIn,'') 	OR ISNULL(@pAgentCodeIn,'')='')
			 AND (par.RecStage=@pTranAgentRecStatus OR @pTranAgentRecStatus='')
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
		 WHERE (pt.CompNo = @pCompNo OR @pCompNo = 0 )
		   AND (pt.RecStage=@pRecStatus OR @pRecStatus = '') AND
		   (pt.CurrCode=@pCurrCode OR @pCurrCode='')
		   AND ((pt.PokerDate >= @pStartDateTime AND pt.PokerDate <= @pEndDateTime) OR
		   (pt.PokerDate >= @pStartDateTime AND @pEndDateTime IS NULL) OR
		   (@pStartDateTime IS NULL AND pt.PokerDate <= @pEndDateTime) OR
		   (@pStartDateTime IS NULL AND @pEndDateTime IS NULL)) AND
		   (pt.TableRID=@pTableCodeIn OR ISNULL(@pTableCodeIn,'')='')
	   )
    SELECT   pt.RowID AS PokerTranRID,
	         0 AS PokerProvisionalAgentRID,
	         0 AS PokerBetLimitRID,
	         pt.PokerDate AS PokerDate,
			 par.AgentCodeIn,			
			 ma.wAgentCode_Display AS AgentCode_Display ,
			 ma.wCName AS Agent_CName,
			 ma.wNickName AS Agent_NickName,
			 ISNULL(pa.PokerNickName,'') AS PokerNickName,	
		   	ptar.RecStatus AS PokerTranAgentRollStatus,
			CASE WHEN ptar.RecStatus='A' THEN 'ACTIVE' ELSE 'TERM' END AS RecStage,
			N'德州' AS PokerGameType
	 FROM dbo.PokerTran pt
	 INNER JOIN ctePokerTranRid ctept ON ctept.PokerTranRID=pt.RowID
	 INNER JOIN ctePokerTranAgentRoll ptar ON ptar.PokerTranRID=ctept.PokerTranRID	
	 INNER JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID = par.RowID  
	 LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
	 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
	 LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=ma.wAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=par.UpdBy
	 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
	 UNION ALL
	 SELECT 
	         0 AS PokerTranRID,
			 ppa.RowID AS PokerProvisionalAgent,
			 ppa.PokerBetLimitRID,
	         ppa.ProvisionalDate AS PokerDate,
             ppa.AgentCodeIn,			
			 ma.wAgentCode_Display AS AgentCode_Display ,
			 ma.wCName AS Agent_CName,
			 ma.wNickName AS Agent_NickName,
			 ISNULL(pa.PokerNickName,'') AS PokerNickName,	
		   	'' AS PokerTranAgentRollStatus,
			'DEMAND' AS RecStage,
			N'德州' AS PokerGameType 


	 FROM dbo.PokerProvisionalAgent ppa
	 LEFT JOIN dbo.PokerBetLimitSet pbs ON ppa.PokerBetLimitRID = pbs.RowID
	 LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pbs.CompNo
	 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=ppa.AgentCodeIn
	 LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=ma.wAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ppa.UpdBy
	 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=ppa.CrtBy
	 LEFT JOIN dbo.LookUpLang lul ON lul.RecType = ppa.PokerGameType 
	  WHERE (pbs.CompNo = @pCompNo OR @pCompNo = 0 )
		   AND (@pRecStatus = '') 
		   AND (pbs.CurrCode=@pCurrCode OR @pCurrCode='')
		   AND ((ppa.ProvisionalDate >= @pStartDateTime AND ppa.ProvisionalDate <= @pEndDateTime) OR
		   (ppa.ProvisionalDate >= @pStartDateTime AND @pEndDateTime IS NULL) OR
		   (@pStartDateTime IS NULL AND ppa.ProvisionalDate <= @pEndDateTime) OR
		   (@pStartDateTime IS NULL AND @pEndDateTime IS NULL)) 
		   AND (ISNULL(@pTableCodeIn,'')='')
		   AND ppa.RecStatus = 'A'
	--	   AND lul.RecType = 'POKER_GAME_TYPE' AND lul.Lang = 'zh-TW'
	 

	 /*
	 
	ORDER BY (CASE WHEN par.RecStage = 'ACTIVE' THEN 1 
				  WHEN par.RecStage = 'PENDING' THEN 2
				  WHEN par.RecStage = 'INVITE' THEN 3
				  WHEN par.RecStage = 'TERM' THEN 4 ELSE 5 END)
				  	 */

		
    END;


	






GO
