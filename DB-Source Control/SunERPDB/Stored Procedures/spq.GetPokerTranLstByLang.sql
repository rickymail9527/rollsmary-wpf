SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerTranLstByLang]
   (
		@pAgentCodeIn VARCHAR(14)='',
		@pTranAgentRecStatus VARCHAR(10)='',
		@pCompNo  INT=0,
		@pCageCodeIn  VARCHAR(14)='',
		@pStartDateTime DATE= null,
		@pEndDateTime DATE =null,
		@pCurrCode varchar(3)='',	
		@pRecStatus VARCHAR(100)='',
		@pTableCodeIn VARCHAR(14),
		@pLanguage  VARCHAR(10),
		@pGameType  VARCHAR(15),
		@pPokerTranRID BIGINT
    )
AS 
    BEGIN


	DECLARE @RecStageTable TABLE(
		RecStage VARCHAR(10)
	)
	INSERT INTO @RecStageTable
	SELECT	  item FROM dbo.fnSplit(@pRecStatus,',')

	

	;WITH ctePokerTranAgent AS (
		SELECT DISTINCT pt.RowID  FROM dbo.PokerTran pt
		LEFT JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID
		LEFT JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID=par.RowID	
		where (par.AgentCodeIn=ISNULL(@pAgentCodeIn,'')  OR ISNULL(@pAgentCodeIn,'')='') 
				AND (par.RecStage=@pTranAgentRecStatus OR @pTranAgentRecStatus='')
	),ctePokerTranAgentRoll AS (
					 SELECT ROW_NUMBER() OVER (PARTITION BY ptar.PokerTranRID ORDER BY ptar.StartDT DESC) AS RowNum,
									ptar.RowID,
									ptar.PokerTranRID,
									ptar.PokerAgentRollRID,
									ptar.AgentCodeIn,
									ptar.SeatID,
									ptar.SeatType,
									ptar.StartDT,
									ptar.EndDT,
									ptar. RecStatus		 
					  FROM  dbo.PokerTranAgentRoll ptar	
					  WHERE ptar.RecStatus<>'S' AND ptar.AgentCodeIn=@pAgentCodeIn
     ),	cteAgentlastestRecStage AS (
		SELECT ptar.RowID AS PokerTranAgentRollRID,	
			   par.RowID AS PokerAgentRollRID,
			   ptar.PokerTranRID,
			   ptar.AgentCodeIn,
			   ISNULL(pr.RecStage,par.RecStage) AS RecStage,
			   CASE WHEN pr.RecStage IS NULL THEN ptar.RecStatus ELSE NULL end AS PokerTranAgentRollStatus
		FROM dbo.PokerAgentRoll par
		INNER JOIN ctePokerTranAgentRoll ptar ON ptar.PokerAgentRollRID=par.RowID AND ptar.RowNum=1
		LEFT JOIN dbo.PokerReserve pr ON pr.PokerTranRID=ptar.PokerTranRID AND pr.AgentCodeIn=ptar.AgentCodeIn AND pr.RecStatus='A' 
		WHERE par.AgentCodeIn=@pAgentCodeIn

	  )
     SELECT  pt.RowID AS PokerTranRID,
			 pt.RefNo,
			 pt.PokaiAppRID,
			 pt.GameType,
			 pt.CompetitionRID,
			 pt.CompNo,
			 mul.wTitle AS CompName,
			 mCage.wCName AS CompCName,
			 mCage.wEName AS CompEName,
			 pt.CageCodeIn,			
			 pt.TableRID,
			 pt.TableType,
			 mt.wTableCName AS TableCName,
			 pt.CurrCode,
			 pt.PokerDate,
			 pt.StartDT ,
			 pt.EndDT ,
			 pt.BigBlind,
			 pt.SmallBlind,
			 pt.MinCapital,
			 pt.EntryFee,
			 pt.RecStage,
			 pt.MinPlayer,
			 pt.MaxPlayer,
			 pt.PrivacyJoin,
			 pt.PrivacyView,
			 pt.Remark,
			 pt.CrtBy,
			 mu2.wCName AS CrtByCName,
			 pt.CrtTimestamp,
			 pt.UpdBy,
			 pt.UpdDT,
			 mu.wCName AS UpdByCName,
			 mc.wLocation AS Location,
			 8 AS TimeZone,		
			 ctealr.AgentCodeIn,	
             ctealr.RecStage AS AgentRecStage,
			 ctealr.PokerTranAgentRollStatus
	 FROM dbo.PokerTran pt
	 INNER JOIN ctePokerTranAgent ctepta ON ctepta.RowID = pt.RowID
	 INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pt.CompNo
	 INNER JOIN RollsMary.dbo.mTable mt ON mt.RowID = pt.TableRID
	 INNER JOIN RollsMary.dbo.mCage mCage ON mCage.wCageCodeIn = pt.CageCodeIn	
	 LEFT JOIN RollsMary.dbo.mLookUpLang mul ON mul.wCode=mc.wCompNo AND  mul.wType='TT_COMPANY' AND  mul.wLang= ISNULL(@pLanguage,'zh-TW')
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = pt.UpdBy
	 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID = pt.CrtBy
	 LEFT JOIN  cteAgentlastestRecStage ctealr ON pt.RowID=ctealr.PokerTranRID
	 LEFT JOIN @RecStageTable rst ON rst.RecStage=pt.RecStage 
	 WHERE (pt.CompNo = @pCompNo OR @pCompNo = 0 ) AND
		 (pt.CageCodeIn=@pCageCodeIn OR ISNULL(@pCageCodeIn,'')='') AND 
 	--   AND (pt.RecStage=@RecStatus OR @RecStatus = '') 
	  ( rst.RecStage IS NOT NULL OR ISNULL(@pRecStatus,'') = '') AND 
       (pt.CurrCode=@pCurrCode OR @pCurrCode='')
	   AND ((pt.PokerDate >= @pStartDateTime AND pt.PokerDate <= @pEndDateTime) or
	   (pt.PokerDate >= @pStartDateTime AND @pEndDateTime IS NULL) or
	   (@pStartDateTime IS NULL AND pt.PokerDate <= @pEndDateTime) OR
       (@pStartDateTime IS NULL AND @pEndDateTime IS NULL)
	   )AND
       (pt.TableRID=@pTableCodeIn OR ISNULL(@pTableCodeIn,'')='')AND 
	   (pt.GameType =@pGameType OR ISNULL(@pGameType,'')='') AND
       (pt.RowID = @pPokerTranRID OR ISNULL(@pPokerTranRID, '')='')
	ORDER BY (CASE WHEN pt.RecStage = 'OPEN' THEN 1 
				  WHEN pt.RecStage = 'PENDING' THEN 2
				  WHEN pt.RecStage = 'FINISHED' THEN 3
				  ELSE 4 END),pt.StartDT DESC, pt.RefNo desc
    END;
				







GO
