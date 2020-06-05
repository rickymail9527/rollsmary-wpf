SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**** REPORT > Poker 上下數月結總表 ****/
CREATE PROCEDURE [spq].[GetRptPokerMthWinLoss]
	(
	--2020-04-17, 修改@pYearMth可以傳空默認當前月
	  @pAgentCodeIn VARCHAR(14)='',
	  @pShowSubLevel VARCHAR(1),	
	  @pLocation	   VARCHAR(50) = 'macau',
	  @pYearMth VARCHAR(6),
	  @pCompNo	int,
	  @pCageCodeIn VARCHAR(14),
	  @pCurrCode VARCHAR(3)=''
	)
AS
	BEGIN

		 DECLARE @pFmDate DATETIME2,
	  			 @pToDate DATETIME2;

		IF ISNULL(@pYearMth,'') = '' 
		   SET @pYearMth = CONVERT(varchar(6),GETDATE(),112)

		SET @pFmDate=(SELECT DATEADD(month, DATEDIFF(month, 0, CONVERT(DATETIME,@pYearMth+'01')), 0) )
		SET @pToDate=	( SELECT DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,CONVERT(DATETIME,@pYearMth+'01'))+1,0)))


		DECLARE @lvAgentLst TABLE (
			AgentCodeIn VARCHAR(14)		
		)

				INSERT INTO @lvAgentLst
				(
					AgentCodeIn
				)			   
			   SELECT DISTINCT par.AgentCodeIn FROM dbo.PokerAgentRoll  par 
			   INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn =par.AgentCodeIn
			   WHERE mal.wLvlAgentCodeIn=@pAgentCodeIn 
			   	AND mal.wExpireYearMth = ''   
			    AND par.StartDT >@pFmDate AND @pToDate>par.EndDT 			
				AND( par.CompNo=@pCompNo OR ISNULL(@pCompNo,0)=0)
				AND( par.CageCodeIn=@pCageCodeIn OR ISNULL(@pCageCodeIn,'')='')
				AND (par.CurrCode=@pCurrCode OR ISNULL(@pCurrCode,'')='')	
				AND (@pShowSubLevel='Y' AND ISNULL(@pAgentCodeIn,'')<>'')
	



		
		;WITH ctePokerAgentRoll AS (
			SELECT  par.RowID AS PokerAgentRollRID,		
					 SUM (ISNULL(CASE WHEN parc.RecType='CAPITAL' THEN parc.Amt  ELSE 0 END,0)) AS CapitalAmt,
					 SUM (ISNULL(CASE WHEN parc.RecType='LEAVE' THEN parc.Amt  ELSE 0 END,0))AS LeaveAmt
			 FROM PokerAgentRoll par
			 INNER JOIN dbo.PokerTranAgentRoll ptar ON par.RowID=ptar.PokerAgentRollRID
			 LEFT JOIN dbo.PokerAgentRollCapital parc ON   parc.PokerAgentRollRID=ptar.PokerAgentRollRID AND parc.PokerTranAgentRollRID=ptar.RowID AND parc.RecStatus='A'			
			 INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn =par.CageCodeIn	
			 INNER JOIN RollsMary.dbo.mCompany mcomp ON mcomp.wCompNo=mc.wCompNo	
			 left JOIN   @lvAgentLst lal ON lal.AgentCodeIn = par.AgentCodeIn             
			 WHERE ptar.RecStatus<>'S'	
				   AND( par.CompNo=@pCompNo OR ISNULL(@pCompNo,0)=0)
				   AND( par.CageCodeIn=@pCageCodeIn OR ISNULL(@pCageCodeIn,'')='')
				   AND( par.AgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='')
				   AND (mcomp.wLocation=@pLocation OR ISNULL(@pLocation,'')='')
				   AND (par.CurrCode=@pCurrCode OR ISNULL(@pCurrCode,'')='')			  
				   AND par.StartDT >@pFmDate AND @pToDate>par.EndDT 	
				   AND (lal.AgentCodeIn IS NOT NULL  OR  @pShowSubLevel ='N' )			
				GROUP BY par.RowID
		) 
		SELECT ctepar.PokerAgentRollRID,
				
				ma.wAgentCode AS wgentCode,
				ma.wAgentCodeIn  AS AgentCodeIn,
				ma.wAgentCode_Display AS AgentCode_Display,
				ma.wCName AS AgentCName, 
               ctepar.CapitalAmt,
               ctepar.LeaveAmt,
			   ISNULL(ctepar.LeaveAmt,0)-ISNULL(ctepar.CapitalAmt,0) AS WinLossAmt,
			   mc.wCageCodeIn AS CageCodeIn,
			   mc.wCName AS CageCName,
			   mcomp.wCompNo AS  CompNo,
			   mcomp.wCName AS CompName,
			   par.UpdDT
		FROM ctePokerAgentRoll ctepar
		INNER JOIN dbo.PokerAgentRoll par ON par.RowID=ctepar.PokerAgentRollRID
		LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
		left JOIN RollsMary.dbo.mcage mc ON mc.wCageCodeIn=par.CageCodeIn	
		left JOIN RollsMary.dbo.mCompany mcomp ON mcomp.wCompNo=mc.wCompNo
		ORDER BY mc.wCName
		 
				

	END;




GO
