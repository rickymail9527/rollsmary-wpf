SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetCreditControlDashboard]

	/*		
		版面: SUNPEOPLE 信貸dashboard

		總信貸額  wCredit_Sum = wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt
		已簽額    wRealOutstanding_Sum = wRealOutstanding_CAPITAL + wRealOutstanding_IO + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER;
				 wRealOutstanding_IO = wRealOutstanding_IOU + wRealOutstanding_CIO
		過期     wRealOutstanding_OD_Sum = wRealOutstanding_CAPITAL_OD + wRealOutstanding_IO_OD + wRealOutstanding_F_OD + wRealOutstanding_Y_OD + wRealOutstanding_POKER_OD

		RecType:
		GROUP - 集團
		GAMBLERS - 玩家
		AGENT - 代理
		SHARE - 股東

		exec apiGet.SUN_GetCreditControlDashboard 

		
		
	*/


AS
BEGIN
	SET NOCOUNT ON;


	/*
	    DECLARE @sRtnLst TABLE
    (
		RecType NVARCHAR(100),
		CreditAmt NUMERIC(22,4) ,--可簽額 wCredit_Sum
		IOUAmt   NUMERIC(22,4),--已簽未過期  wRealOutstanding_Sum
		OverdueAmt NUMERIC(22,4) --已簽已過期 wRealOutstanding_OD_Sum	
	)
	SELECT * FROM @sRtnLst return
	*/
	

	DECLARE @sCurrCode VARCHAR(3) = 'HKD'

	
		CREATE TABLE #sResult (
		AgentType						VARCHAR(15), 
		Credit_Sum						NUMERIC(22,4), --信貸額
		RealOutstanding_Sum				NUMERIC(22,4), --已簽
		RealOutstanding_OD_Sum			NUMERIC(22,4) --過期
		)
		CREATE TABLE #sCreditTran	(
		wAgentCodeIn				VARCHAR(14),
		wAgentType					VARCHAR(15),	
		wCredit_Sum					NUMERIC(22,4),
		wCreditAmt					NUMERIC(18,4),
		wCurrCode					VARCHAR(3)

		)

		CREATE TABLE #sIOUTran (
		wAgentCodeIn						   VARCHAR(14),
		wAgentType							   VARCHAR(15),	
		wRealOutstanding_CAP				   NUMERIC(18,4),
		wRealOutstanding_MTH				   NUMERIC(18,4),
		wRealOutstanding_MASTER				   NUMERIC(18,4),
		wRealOutstanding_CREDIT				   NUMERIC(18,4),
		wRealOutstanding_IOU				   NUMERIC(18,4),
		wRealOutstanding_CIO				   NUMERIC(18,4),
		wRealOutstanding_Y					   NUMERIC(18,4),
		wRealOutstanding_F                     NUMERIC(18,4),
		wRealOutstanding_POKER				   NUMERIC(18,4),
		wRealOutstanding_CAP_OD				   NUMERIC(18,4),
		wRealOutstanding_MTH_OD				   NUMERIC(18,4),
		wRealOutstanding_MASTER_OD			   NUMERIC(18,4),
		wRealOutstanding_CREDIT_OD			   NUMERIC(18,4),
		wRealOutstanding_IOU_OD				   NUMERIC(18,4),
		wRealOutstanding_CIO_OD				   NUMERIC(18,4),
		wRealOutstanding_Y_OD				   NUMERIC(18,4),
		wRealOutstanding_F_OD                  NUMERIC(18,4),
		wRealOutstanding_POKER_OD			   NUMERIC(18,4),
		wCredit_Sum							   NUMERIC(22,4),
		wCreditAmt							   NUMERIC(18,4)
		
		)

		CREATE TABLE #sShareList (
		wAgentCodeIn						   VARCHAR(14),
		wCredit_Sum							   NUMERIC(18,4)	
		)

		
		CREATE TABLE #sTmpIOUSum (
		wAgentCodeIn					VARCHAR(14),
		wAgentType						VARCHAR(15), 
		wRealOutstanding_Sum			NUMERIC(22,4),
		wRealOutstanding_OD_Sum			NUMERIC(22,4)
		)

		
		CREATE TABLE #sTmpCreditSum (
		wAgentCodeIn					VARCHAR(14),
		wAgentType						VARCHAR(15), 
		wCredit_Sum						NUMERIC(22,4),
		wCreditAmt						NUMERIC(18,4)
		)


		-- insert default data to result table 
		INSERT INTO #sResult
		(
		    AgentType,
		    Credit_Sum,
		    RealOutstanding_Sum,
		    RealOutstanding_OD_Sum
		)
		VALUES
		( 'GAMBLERS', 0, 0, 0),
		( 'AGENT' , 0, 0, 0),
		( 'SHARE', 0, 0, 0 )


		--Get Currency Rate------------------------------------------------------
		CREATE TABLE #tmpCurrRate
		(
			wCurrCode VARCHAR(3)
			,wCName NVARCHAR(30)
			,wEName VARCHAR(30)
			,wFxRate DECIMAL(18,6)
			,wFxRateDivide DECIMAL(18,6)
			,wFxRate_Mth DECIMAL(18,6)
			,wFxRateDivide_Mth DECIMAL(18,6)
			,wToCurrCode VARCHAR(3)
			,wCurrCodeAvailable CHAR(1)
		)


		INSERT INTO #tmpCurrRate ( 
		wCurrCode ,
		wCName ,
		wEName ,
		wFxRate ,
		wFxRateDivide ,
		wFxRate_Mth ,
		wFxRateDivide_Mth ,
		wToCurrCode ,
		wCurrCodeAvailable )
		SELECT wCurrCode ,
        wCName ,
        wEName ,
        wFxRate ,
        wFxRateDivide ,
        wFxRate_Mth ,
        wFxRateDivide_Mth ,
        wToCurrCode ,
        wCurrCodeAvailable FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')

	


		INSERT INTO #sIOUTran ( 
		wAgentCodeIn ,
		wAgentType ,
		wRealOutstanding_CAP ,
		wRealOutstanding_MTH ,
		wRealOutstanding_MASTER ,
		wRealOutstanding_CREDIT ,
		wRealOutstanding_IOU ,
		wRealOutstanding_CIO ,
		wRealOutstanding_Y ,
		wRealOutstanding_F ,
		wRealOutstanding_POKER,
		wRealOutstanding_CAP_OD ,
		wRealOutstanding_MTH_OD ,
		wRealOutstanding_MASTER_OD ,
		wRealOutstanding_CREDIT_OD ,
		wRealOutstanding_IOU_OD ,
		wRealOutstanding_CIO_OD ,
		wRealOutstanding_Y_OD ,
		wRealOutstanding_F_OD,
		wRealOutstanding_POKER_OD ,
		wCredit_Sum,
		wCreditAmt
		)
		SELECT	
		ma.wAgentCodeIn, 
		ma.wAgentType,				 
		mac.wRealOutstanding_CAP ,
		mac.wRealOutstanding_MTH ,
		mac.wRealOutstanding_MASTER ,
		mac.wRealOutstanding_CREDIT ,
		mac.wRealOutstanding_IOU ,
		mac.wRealOutstanding_CIO ,
		mac.wRealOutstanding_Y ,
		mac.wRealOutstanding_F ,
		mac.wRealOutstanding_POKER,
		mac.wRealOutstanding_CAP_OD ,
		mac.wRealOutstanding_MTH_OD ,
		mac.wRealOutstanding_MASTER_OD ,
		mac.wRealOutstanding_CREDIT_OD ,
		mac.wRealOutstanding_IOU_OD ,
		mac.wRealOutstanding_CIO_OD ,
		mac.wRealOutstanding_Y_OD ,
		mac.wRealOutstanding_F_OD,
		mac.wRealOutstanding_POKER_OD ,
		mac.wCapitalAmt + mac.wMthInterestAmt + mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wMasterCasinoCreditAmt,
		mac.wCreditAmt
		FROM Rollsmary.dbo.mAgentCredit mac
		INNER JOIN Rollsmary.dbo.mAgent ma ON mac.wAgentCodeIn = ma.wAgentCodeIn
		WHERE mac.wType = 'LIVE'
	

		


		--總信貸額  wCredit_Sum = wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt	
		INSERT INTO #sCreditTran ( wAgentCodeIn ,
		                           wAgentType ,
		                           wCredit_Sum,
								   wCreditAmt,
								   wCurrCode )
		SELECT DISTINCT siou.wAgentCodeIn ,
				siou.wAgentType ,
				siou.wCredit_Sum,
				ISNULL(ect.wCreditAmt, 0),
				ect.wCurrCode			
		FROM   #sIOUTran siou
				INNER JOIN RollsMary.dbo.eCreditTran ect ON ect.wAgentCodeIn = siou.wAgentCodeIn
				WHERE ect.wStatus = 'O'

		INSERT INTO #sShareList ( 
		wAgentCodeIn ,
		wCredit_Sum 
		)
		SELECT DISTINCT 
		sct.wAgentCodeIn, 
		sct.wCredit_Sum
		FROM #sCreditTran sct			
		WHERE sct.wCreditAmt > 0


		/*已簽額 wRealOutstanding_Sum = wRealOutstanding_CAPITAL + wRealOutstanding_IO + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER;
				 wRealOutstanding_IO = wRealOutstanding_IOU + wRealOutstanding_CIO
		  過期   wRealOutstanding_OD_Sum = wRealOutstanding_CAPITAL_OD + wRealOutstanding_IO_OD + wRealOutstanding_F_OD + wRealOutstanding_Y_OD + wRealOutstanding_POKER_OD
				 wRealOutstanding_IO_OD = wRealOutstanding_IOU_OD + wRealOutstanding_CIO_OD
				 */
		

		INSERT INTO #sTmpIOUSum ( wAgentCodeIn ,
		                       wAgentType ,
		                       wRealOutstanding_Sum ,
		                       wRealOutstanding_OD_Sum )
		SELECT iou.wAgentCodeIn ,
               wAgentType ,
			   wRealOutstanding_CAP + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER AS wRealOutstanding_Sum,
			   wRealOutstanding_CAP_OD + ( wRealOutstanding_IOU_OD + wRealOutstanding_CIO_OD) + wRealOutstanding_F_OD + wRealOutstanding_Y_OD + wRealOutstanding_POKER_OD AS wRealOutstanding_OD_Sum
               FROM #sIOUTran iou
	

		;WITH cteTmpAgentIOUResult AS (
		SELECT DISTINCT
               ctious.wAgentType ,			  
               SUM(ctious.wRealOutstanding_Sum) OVER (PARTITION BY ctious.wAgentType) AS RealOutstanding_Sum,
               SUM(ctious.wRealOutstanding_OD_Sum) OVER (PARTITION BY ctious. wAgentType) AS RealOutstanding_OD_Sum
		FROM #sTmpIOUSum ctious
		LEFT JOIN #sShareList sl ON sl.wAgentCodeIn = ctious.wAgentCodeIn
		WHERE ctious.wAgentType IN ('AGENT', 'GAMBLERS')
		AND sl.wAgentCodeIn IS NULL
		),
		cteTmpAgentCreditResult AS (
				SELECT DISTINCT
               sct.wAgentType ,			  
               SUM(sct.wCredit_Sum) OVER (PARTITION BY sct. wAgentType) AS Credit_Sum
		FROM #sCreditTran sct
		),
		--股東
		cteTmpOwnerCreditSumResult AS (
		SELECT DISTINCT 
		'SHARE' AS wAgentType,
		SUM(sl.wCredit_Sum) AS Credit_Sum
		FROM #sShareList sl			
		),
		cteTmpOwnerIOUResult AS (
		SELECT 'SHARE' AS wAgentType,
               SUM(iou.wRealOutstanding_Sum) AS RealOutstanding_Sum ,
               SUM(iou.wRealOutstanding_OD_Sum) AS RealOutstanding_OD_Sum FROM #sShareList sl
		INNER JOIN #sTmpIOUSum iou ON sl.wAgentCodeIn = iou.wAgentCodeIn
		)
	
		--update Agent , Gamblers AND Share data
		UPDATE sr
		SET
        Credit_Sum = CASE WHEN sr.AgentType = 'SHARE' THEN ISNULL(ocred.Credit_Sum, 0) ELSE ISNULL(cred.Credit_Sum,0)  END, 
		RealOutstanding_Sum = CASE WHEN sr.AgentType = 'SHARE' THEN ISNULL(oiou.RealOutstanding_Sum, 0) ELSE ISNULL(iou.RealOutstanding_Sum, 0) END,
		RealOutstanding_OD_Sum = CASE WHEN sr.AgentType = 'SHARE' THEN ISNULL(oiou.RealOutstanding_OD_Sum, 0) ELSE ISNULL(iou.RealOutstanding_OD_Sum, 0) END
		FROM #sResult sr
		LEFT JOIN cteTmpAgentIOUResult iou
					ON sr.AgentType = iou.wAgentType
		LEFT JOIN cteTmpAgentCreditResult cred 
					ON cred.wAgentType = iou.wAgentType 
		LEFT JOIN cteTmpOwnerIOUResult oiou 
					ON sr.AgentType = oiou.wAgentType 
		LEFT JOIN cteTmpOwnerCreditSumResult ocred 
					ON ocred.wAgentType = oiou.wAgentType  



		-- GEN 集團SUM
		INSERT INTO #sResult
		(
		    AgentType,
		    Credit_Sum,
		    RealOutstanding_Sum,
		    RealOutstanding_OD_Sum
		)
		SELECT
		'GROUP' AS  AgentType,
		SUM(ISNULL(sr.Credit_Sum, 0)) AS Credit_Sum,
		SUM(ISNULL(sr.RealOutstanding_Sum, 0)) AS RealOutstanding_Sum,
		SUM(ISNULL(sr.RealOutstanding_OD_Sum, 0)) AS RealOutstanding_OD_Sum
		FROM #sResult sr
	

		SELECT 
		AgentType AS RecType,
        ISNULL(Credit_Sum,0) AS CreditAmt,
        ISNULL(RealOutstanding_Sum, 0) AS IOUAmt,
        ISNULL(RealOutstanding_OD_Sum , 0) AS OverdueAmt
		FROM #sResult



		IF OBJECT_ID('tempdb..#sIOUTran') IS NOT NULL
		DROP TABLE #sIOUTran;

		IF OBJECT_ID('tempdb..#sCreditTran') IS NOT NULL
		DROP TABLE #sCreditTran;

		IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate;
		
		IF OBJECT_ID('tempdb..#sTmpIOUSum') IS NOT NULL
		DROP TABLE #sTmpIOUSum;
				
		IF OBJECT_ID('tempdb..#sTmpCreditSum') IS NOT NULL
		DROP TABLE #sTmpCreditSum;
				
		IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult;
						
		IF OBJECT_ID('tempdb..#sShareList') IS NOT NULL
		DROP TABLE #sShareList;
	
		
END
GO
