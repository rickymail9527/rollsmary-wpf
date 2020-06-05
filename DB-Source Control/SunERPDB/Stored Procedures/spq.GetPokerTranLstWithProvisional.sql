SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerTranLstWithProvisional]
   (
		--@pAgentCodeIn VARCHAR(14)='',
		--@pTranAgentRecStatus VARCHAR(10)='',
		@pCompNo  INT=10,
		@pStartDateTime DATE= '2019-03-27',
		@pEndDateTime DATE ='2019-07-23',
		@pCurrCode VARCHAR(3)='',	
		@pRecStatus VARCHAR(100)='',
		@pTableCodeIn VARCHAR(14)=''
    )
AS 
    BEGIN

	    ;WITH ctePokerProvisionalAgent AS (
	     SELECT MAX(RowID) AS RowID
		 FROM PokerProvisionalAgent
		 GROUP BY PokerBetLimitRID, ProvisionalDate,PokerGameType
	   )
     SELECT  pt.RowID AS PokerTranRID,
	         0 AS PokerBetLimitSetRID,
			 pt.GameType,
			 pt.CompNo,
			 mCage.wCName AS CompCName,
			 mCage.wEName AS CompEName,
			 pt.CageCodeIn,			
			 pt.TableRID,
			 mt.wTableCName AS TableCName,
			 pt.CurrCode,
			 pt.PokerDate,
			 pt.BigBlind,
			 pt.SmallBlind,
			 pt.RecStage
	 FROM dbo.PokerTran pt
	 INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pt.CompNo
	 INNER JOIN RollsMary.dbo.mTable mt ON mt.RowID = pt.TableRID
	 INNER JOIN RollsMary.dbo.mCage mCage ON mCage.wCageCodeIn = pt.CageCodeIn	 
	 WHERE (pt.CompNo = @pCompNo OR @pCompNo = 0 ) AND
	 (pt.RecStage=@pRecStatus OR @pRecStatus = '') AND
       (pt.CurrCode=@pCurrCode OR @pCurrCode='')
	   AND ((pt.PokerDate >= @pStartDateTime AND pt.PokerDate <= @pEndDateTime) OR
	   (pt.PokerDate >= @pStartDateTime AND @pEndDateTime IS NULL) OR
	   (@pStartDateTime IS NULL AND pt.PokerDate <= @pEndDateTime) OR
       (@pStartDateTime IS NULL AND @pEndDateTime IS NULL)
	   )AND
       (pt.TableRID=@pTableCodeIn OR ISNULL(@pTableCodeIn,'')='')
	
	UNION ALL
	    
    SELECT   0 AS PokerTranRID,
	         pbs.RowID  AS PokerBetLimitSetRID,
			 '' AS GameType,
			 pbs.CompNo,
			 mCage.wCName AS CompCName,
			 mCage.wEName AS CompEName,
			 pbs.CageCodeIn,			
			 0 AS TableRID,
			 '' AS TableCName,
			 pbs.CurrCode,
			 ppa.ProvisionalDate AS  PokerDate,
			 pbs.BigBlind,
			 pbs.SmallBlind,
			 'DEMAND' AS RecStage
	FROM    PokerProvisionalAgent ppa    
	 INNER JOIN ctePokerProvisionalAgent cppa ON cppa.RowID = ppa.RowID
	 INNER join PokerBetLimitSet pbs ON ppa.PokerBetLimitRID = pbs.RowID
     INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pbs.CompNo
	 INNER JOIN RollsMary.dbo.mCage mCage ON mCage.wCageCodeIn = pbs.CageCodeIn	
	WHERE (pbs.CompNo = @pCompNo OR @pCompNo = 0 ) AND
	 (@pRecStatus='DEMAND' OR @pRecStatus = '') AND
	--  ( rst.RecStage IS NOT NULL OR ISNULL(@pRecStatus,'') = '') AND 
       (pbs.CurrCode=@pCurrCode OR @pCurrCode='')
	   AND (( ppa.ProvisionalDate >= @pStartDateTime AND  ppa.ProvisionalDate <= @pEndDateTime) OR
	   ( ppa.ProvisionalDate >= @pStartDateTime AND @pEndDateTime IS NULL) OR
	   (@pStartDateTime IS NULL AND  ppa.ProvisionalDate <= @pEndDateTime) OR
       (@pStartDateTime IS NULL AND @pEndDateTime IS NULL)
	   )AND
       (ISNULL(@pTableCodeIn,'')='')
	   AND
       ppa.RecStatus = 'A'

    END;
				







GO
