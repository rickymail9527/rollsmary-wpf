SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSStopMCreditTran]
(
	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE 
		@sNow                    DATETIME2(7) = dbo.fnUTC8Now()
		
	--DECLARE @tmpRtn TABLE(
	--	TotalCreditAmt					DECIMAL(22, 4),
	--	CurrCode						VARCHAR(3),
	--	URemark							NVARCHAR(50),
	--	AgentCodeIn						VARCHAR(14), 
	--	AgentCName						NVARCHAR(50),
	--	AgentNickName					NVARCHAR(40),
	--	AgentCode_Display				NVARCHAR(30),
 --       IOUAmtHKD						DECIMAL(38, 4),
 --       OverdueHKD						DECIMAL(38, 4),
 --       FreezeAmtHKD					DECIMAL(38, 4),
 --       DayPassed						INT
	--)
	--SELECT * FROM @tmpRtn RETURN 


		SELECT 
			wToCurr                AS wCurrCode,
			wCurr                  AS wToCurrCode,
			1 / ISNULL(wFxRate, 1) AS wFxRate,
			'D'                    AS wRateType
		INTO #sCurrRate
		FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', @sNow);
		;WITH cteIOUList AS
		(
			SELECT ma.wAgentCodeIn,
				   ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1) AS AmountHKD,
				   CASE
					   WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END
					   ELSE 0
				   END                                                                                                             AS OverdueHKD,
				   (ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.wFxRate ELSE miou.wFxRate END, 1)) AS FreezeAmtHKD,
				   CASE
					   WHEN miou.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
					   ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
				   END                                                                                                             AS DayPassed
			FROM RollsMary.dbo.mAgent         AS ma
			LEFT JOIN RollsMary.dbo.mAgentIOU AS miou
				ON miou.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN #sCurrRate              AS scr
				ON miou.wCurrCode = scr.wCurrCode
			WHERE (
					  miou.wCheckOutDateTime IS NOT NULL
					  OR miou.wAgentCodeIn IS NULL
				  )
				  AND miou.wMType <> 'CH'
				  AND ma.wAgentCodeIn  = @pAgentCodeIn
		)
		, cteIOUALL AS
		(
			SELECT cil.wAgentCodeIn,
				   SUM(cil.AmountHKD)    AS AmountHKD,
				   SUM(cil.OverdueHKD)   AS OverdueHKD,
				   SUM(cil.FreezeAmtHKD) AS FreezeAmtHKD,
				   MAX(cil.DayPassed)    AS DayPassed
			FROM cteIOUList AS cil
			GROUP BY cil.wAgentCodeIn
		)
		SELECT 
			(ct.wCreditAmt + ct.wCreditCapitalAmt + ct.wCapitalAmt + ct.wForeignCapitalAmt + ct.wMasterCasinoCreditAmt + ct.wMthInterestAmt) AS TotalCreditAmt,
			ISNULL(cu.wCName, ct.wCurrCode) AS CurrCode,
			CASE WHEN ct.wURemark LIKE '%PAUSE%' THEN ISNULL(uRemark.Title, ct.wURemark) ELSE NULL END AS URemark,
			a.wCName AS AgentCName,
			a.wNickName AS AgentNickName,
			a.wAgentCode_Display AS AgentCode_Display,
			agentIOU.AmountHKD           AS IOUAmtHKD,
            agentIOU.OverdueHKD          AS OverdueHKD,
            agentIOU.FreezeAmtHKD        AS FreezeAmtHKD,
            agentIOU.DayPassed          AS DayPassed
		FROM
			RollsMary.dbo.eCreditTran AS ct WITH (NOLOCK)
		LEFT JOIN
			RollsMary.dbo.mCurrency AS cu WITH (NOLOCK) ON ct.wCurrCode = cu.wCurrCode		
		LEFT JOIN
			dbo.LookUpItem AS uRemark WITH (NOLOCK) ON uRemark.RecType = 'CREDIT_TRAN_UREMARK' AND ct.wURemark = uRemark.RecCode AND uRemark.RecStatus = 'A' AND uRemark.RecCode LIKE '%PAUSE%'
		LEFT JOIN
			RollsMary.dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN 
			cteIOUALL AS agentIOU ON agentIOU.wAgentCodeIn = ct.wAgentCodeIn
		WHERE
			ct.wAgentCodeIn = @pAgentCodeIn
		AND
			ct.wStatus = 'O'
		GROUP BY 
			ct.wCreditAmt, 
			ct.wCreditCapitalAmt, 
			ct.wCapitalAmt, 
			ct.wForeignCapitalAmt, 
			ct.wMasterCasinoCreditAmt, 
			ct.wMthInterestAmt,
			cu.wCName,
			ct.wCurrCode,
			ct.wURemark,
			uRemark.Title,
			a.wCName,
			a.wNickName,
			a.wAgentCode_Display,
			agentIOU.AmountHKD,
            agentIOU.OverdueHKD,
            agentIOU.FreezeAmtHKD,
            agentIOU.DayPassed
	
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
   END



GO
