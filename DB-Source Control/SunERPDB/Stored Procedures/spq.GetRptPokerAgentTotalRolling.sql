SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**** REPORT > Poker 出碼總數表 ****/

CREATE PROCEDURE [spq].[GetRptPokerAgentTotalRolling] (

	  @pAgentCodeIn VARCHAR(14)='',
	  @pIncludeDownLvl VARCHAR(1),	
	  @pLocation	   VARCHAR(50) = 'macau',
	  @pYearMth VARCHAR(6),
	  @pCompNo	int,
	  @pCageCodeIn VARCHAR(14),
	  @pCurrCode VARCHAR(3)=''
	
	)
AS
--DECLARE   @pAgentCodeIn VARCHAR(14)='',
--	  @pIncludeDownLvl VARCHAR(1) = 'N',	
--	  @pLocation	   VARCHAR(50) = 'macau',
--	  @pYearMth VARCHAR(6) = '201907',
--	  @pCompNo	INT = 90,
--	  @pCageCodeIn VARCHAR(14) = '9000000001',
--	  @pCurrCode VARCHAR(3)='HKD'
BEGIN
	-------------------------------------------------------------------------------------------------
	DECLARE @sStartDateTime DATETIME2(7),
			@sEndDatetime DATETIME2(7),
			@sNow DATETIME2(7) = dbo.fnUTC8Now()
	
	DECLARE @sCashCommRate NUMERIC(12,6) = 0	
	DECLARE @sIOUCommRate NUMERIC(12,6) = 0

	SELECT @sStartDateTime = wStartDateTime,@sEndDateTime = ISNULL(wEndDateTime,@sNow)
	FROM RollsMary.dbo.mSettlePeriod
	WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
		AND LEFT(@pYearMth,4) = wYear AND RIGHT(@pYearMth,2) = wMonth

	SELECT @sCashCommRate = CAST(mst.wValue AS NUMERIC(12,6)) FROM RollsMary.dbo.mSysTable AS mst WHERE mst.wItemCode = 'POKER_CASH_COMMRATE'
	SELECT @sIOUCommRate = CAST(mst.wValue AS NUMERIC(12,6)) FROM RollsMary.dbo.mSysTable AS mst WHERE mst.wItemCode = 'POKER_IOU_COMMRATE'

     ;WITH cteFilterAgent
	AS (
		SELECT wAgentCodeIn
		FROM Rollsmary.dbo.mAgentLevel
		WHERE (wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND wExpireYearMth = ''
			AND ((@pIncludeDownLvl = 'Y')
			OR (@pIncludeDownLvl = 'N' AND (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')))
		GROUP BY wAgentCodeIn
	   ), ctePokerAgentRollKey AS (
	     SELECT SUM(CASE WHEN RollTypeCode='C' THEN RollKey  ELSE 0 END) AS CashRolling, 
		 SUM(CASE WHEN RollTypeCode='I' THEN RollKey  ELSE 0 END) AS PokerMarker,
		 PokerAgentRollRID
		 FROM dbo.PokerAgentRollRatio parr
		 GROUP BY PokerAgentRollRID
	   ),ctePokerAgentRollKeyByAgent AS (
	     SELECT SUM(cpark.CashRolling) AS CashRolling,SUM(cpark.PokerMarker) AS PokerMarker, par.AgentCodeIn,par.CompNo,par.CageCodeIn
		 FROM  dbo.PokerAgentRoll par
		 INNER JOIN ctePokerAgentRollKey cpark ON par.RowID = cpark.PokerAgentRollRID
		 INNER JOIN RollsMary.dbo.mCompany mc ON par.CompNo = mc.wCompNo
		 WHERE (par.CompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)
		  AND (par.CageCodeIn = @pCageCodeIn OR ISNULL(@pCageCodeIn,'') = '')
	      AND ((par.StartDT >= @sStartDateTime AND ISNULL(par.EndDT,@sNow) <= @sEndDatetime) OR ISNULL(@pYearMth,'')='')
	      AND (par.CurrCode = @pCurrCode OR ISNULL(@pCurrCode,'')='')
	      AND (mc.wLocation=@pLocation OR ISNULL(@pLocation,'')='')
		 GROUP BY par.CompNo,par.CageCodeIn,par.AgentCodeIn
	   )

	   SELECT --DISTINCT
	   cparkba.AgentCodeIn AS AgentCodeIn,
	   ma.wAgentCode_Display AS AgentCode_Display,
	   ma.wAgentCodeIn AS AgentCodeIn,
	   mc.wCompNo AS CompNo,
	   mc.wCName AS CompCName,
	   ma.wCName AS AgentCName,
	   mca.wCName AS CageCName,
	   cparkba.CashRolling AS CashRolling,
	   cparkba.PokerMarker AS PokerMarker,
	   (cparkba.CashRolling * @sCashCommRate/100) + (cparkba.PokerMarker * @sIOUCommRate/100) as CommAmt
	   FROM ctePokerAgentRollKeyByAgent cparkba
	   INNER JOIN cteFilterAgent cfa ON cparkba.AgentCodeIn = cfa.wAgentCodeIn
	   INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = cparkba.AgentCodeIn
	   LEFT JOIN RollsMary.dbo.mCompany mc ON cparkba.CompNo = mc.wCompNo
	   LEFT JOIN RollsMary.dbo.mCage mca ON mca.wCageCodeIn = cparkba.CageCodeIn
	   
	END

	

GO
