SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlMarkerSum]
--EXEC [spq].[GetCreditControlMarkerSum]
/*
	Date : 2016-07-15
	版面: 信貸監控v2
*/
AS
BEGIN
	SET NOCOUNT ON;

	/*
    DECLARE @sRtnLst TABLE
    (
		wType			VARCHAR(9),
		wCreditAmt		NUMERIC(18,4),
		wExpireAmt		NUMERIC(18,4),
		wOutStandingAmt	NUMERIC(18,4)
	);
	SELECT * FROM @sRtnLst
*/


  CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL
        UNIQUE(wAgentCodeIn, wLvlAgentCodeIn)
    )
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	;WITH cteDirectAgent AS (
			SELECT
				wAgentCodeIn = a.wAgentCodeIn, a.wAgentLevel
			FROM
				mAgent a
			
			WHERE
				ISNULL(a.wIsShareGrp, 'N') != 'Y' AND a.wAgentLevel > 2 AND wType = 'AGENT' AND a.wStatus = 'A'
				AND  ISNULL(wIsDirectCreditAcc, 'N') = 'Y'

			), cteDirectCreditLevel AS (
				SELECT 
					al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
				FROM 
					dbo.mAgentLevel al 
				INNER JOIN
					cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
				WHERE
					al.wExpireYearMth = ''
				GROUP BY 
					al.wAgentCodeIn
			)

			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				dcal.wAgentCodeIn, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
			FROM
				cteDirectCreditLevel dcal
			INNER JOIN
				dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
			WHERE
				al.wExpireYearMth = ''
            GROUP BY
            	dcal.wAgentCodeIn, al.wLvlAgentCodeIn

		;WITH cteAllCreditTran AS (
			SELECT RowID, wCapitalAmt, wForeignCapitalAmt, wMthInterestAmt, wCashLoanAmt, wCreditAmt, wCurrCode, wAgentCodeIn,
			wStatus, wMasterCasinoCreditAmt, wCreditAmtYellow, wCreditAmtForeign
			FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wCapitalAmt, wForeignCapitalAmt, wMthInterestAmt, wCashLoanAmt, wCreditAmt, wCurrCode, wAgentCodeIn,
			-- wStatus, wMasterCasinoCreditAmt, wCreditAmtYellow, wCreditAmtForeign 
			-- FROM arch.vwCreditTran AS vct WITH (nolock)
		), CteCredit AS (
		SELECT 
			wCapitalAmt = SUM(ISNULL(wCapitalAmt,0) + ISNULL(wForeignCapitalAmt,0) * cr.wFxRate),
			wMthInterestAmt = SUM(ISNULL(wMthInterestAmt,0) * cr.wFxRate ),
			wCreditAmt = SUM(CASE WHEN a.wLvlAgentCodeIn IS NOT NULL THEN ISNULL(wCashLoanAmt,0) + ISNULL(wCreditAmt,0) + ISNULL(wMasterCasinoCreditAmt,0) + ISNULL(wCashLoanAmt,0) + ISNULL(wCreditAmtYellow,0) + ISNULL(wCreditAmtForeign,0)  * cr.wFxRate ELSE 0 END )
			
		FROM cteAllCreditTran ec
		INNER JOIN #sCurrRate cr ON ec.wCurrCode = cr.wCurrCode
		LEFT JOIN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn) a ON a.wLvlAgentCodeIn = ec.wAgentCodeIn
		WHERE wStatus = 'O'
		--GROUP BY wAgentCodeIn
		),
		CteIOU AS (
		SELECT wTranType = CASE WHEN wTranType != 'SO' THEN '' ELSE wTranType END ,  
		wRollSource  = CASE WHEN   wRollSource != 'MTHINT' THEN '' ELSE wRollSource END ,
		
		wExpireAmt = SUM(
					CASE WHEN 
						wTranType = 'SO' 
					THEN
						(wAmount - wTotSetAmt) * 
							CASE WHEN 
								eiou.wRateType = 'D' 
							THEN  
								cr.wFxRate 
							ELSE 
								eiou.wFxRate 
							END * 
							CASE WHEN 
								wOverdue = 'Y' 
							THEN 
								1 
							ELSE 
								0 
							END 
					ELSE 
						CASE WHEN 
							a.wAgentCodeIn IS NOT NULL 
						THEN
							(wAmount - wTotSetAmt) * 
								CASE WHEN 
									eiou.wRateType = 'D' 
								THEN  
									cr.wFxRate 
								ELSE 
									eiou.wFxRate 
								END * 
								CASE WHEN 
									wOverdue = 'Y' 
								THEN 
									1 
								ELSE 
									0 
								END 
						ELSE 
							0
						END
					END 
						),
		wOutStandingAmt = SUM(
					CASE WHEN 
						wTranType = 'SO' 
					THEN
						(wAmount - wTotSetAmt) * 
							CASE WHEN	
								eiou.wRateType = 'D' 
							THEN  
								cr.wFxRate 
							ELSE 
								eiou.wFxRate 
							END
					ELSE 
						CASE WHEN 
							a.wAgentCodeIn IS NOT NULL 
						THEN
							(wAmount - wTotSetAmt) * 
							CASE WHEN 
								eiou.wRateType = 'D' 
							THEN  
								cr.wFxRate 
							ELSE 
								eiou.wFxRate 
							END
						ELSE 
							0
						END
					END 	)
		 FROM dbo.mAgentIOU eiou 
		 INNER JOIN #sCurrRate cr ON eiou.wCurrCode = cr.wCurrCode

		 LEFT JOIN (SELECT wAgentCodeIn FROM #sAgentGrouping GROUP BY wAgentCodeIn) a ON a.wAgentCodeIn = eiou.wAgentCodeIn
		  WHERE wBadDebt = 'N'
		 GROUP BY CASE WHEN wTranType != 'SO' THEN '' ELSE wTranType END , CASE WHEN   wRollSource != 'MTHINT' THEN '' ELSE wRollSource END 


		 )
		
		SELECT wType= 'IOU',wCreditAmt = wCreditAmt,wExpireAmt = ISNULL((SELECT SUM(wExpireAmt) FROM CteIOU WHERE wTranType = ''),0),wOutStandingAmt = ISNULL((SELECT SUM(wOutStandingAmt) FROM CteIOU WHERE wTranType = ''),0)
				FROM  CteCredit 
				UNION ALL
				SELECT wType= 'SO',wCreditAmt = wCapitalAmt,wExpireAmt = ISNULL((SELECT SUM(wExpireAmt) FROM CteIOU WHERE wTranType = 'SO' AND wRollSource = ''),0),wOutStandingAmt =ISNULL( (SELECT SUM(wOutStandingAmt) FROM CteIOU WHERE wTranType = 'SO' AND wRollSource = ''),0)
				FROM CteCredit 
				UNION ALL
				SELECT wType= 'MTHINT',wCreditAmt = wMthInterestAmt,wExpireAmt =ISNULL( (SELECT SUM(wExpireAmt) FROM CteIOU WHERE  wTranType = 'SO' AND wRollSource = 'MTHINT'),0),wOutStandingAmt =ISNULL( (SELECT SUM(wOutStandingAmt) FROM CteIOU WHERE  wTranType = 'SO' AND wRollSource = 'MTHINT'),0)
				FROM CteCredit


		IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
		IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping

END


GO
