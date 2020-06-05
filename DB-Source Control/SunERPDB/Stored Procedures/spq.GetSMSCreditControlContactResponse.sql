SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCreditControlContactResponse]
(
	@pRowID AS				BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE 
    	@sAgentCodeIn		VARCHAR(14),
		@sNow                    DATETIME2(7) = dbo.fnUTC8Now()

		SELECT 
    		@sAgentCodeIn = AgentCodeIn
		FROM 
			dbo.CreditControlContact WITH (NOLOCK)
		WHERE 
    		RowID = @pRowID
		
	--DECLARE @tmpRtn TABLE(
	--	Response						NVARCHAR(1000),
	--	UpdDT							DATETIME2(7),
	--	AgentCodeIn						VARCHAR(14), 
	--	AgentCName						NVARCHAR(50),
	--	AgentNickName					NVARCHAR(40),
	--	AgentCode_Display				NVARCHAR(30),
 --       IOUAmtHKD						DECIMAL(38, 4),
 --       OverdueHKD						DECIMAL(38, 4),
 --       FreezeAmtHKD					DECIMAL(38, 4),
 --       DayPassed						INT,
	--	NextFollowDate					DATETIME2(7),
	--	UpdByName						NVARCHAR(30)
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
				  AND ma.wAgentCodeIn  = @sAgentCodeIn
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
			ccc.Response,
			ccc.UpdDT,
			@sAgentCodeIn AS AgentCodeIn, 
			a.wCName AS AgentCName,
			a.wNickName AS AgentNickName,
			a.wAgentCode_Display AS AgentCode_Display,
			agentIOU.AmountHKD           AS IOUAmtHKD,
            agentIOU.OverdueHKD          AS OverdueHKD,
            agentIOU.FreezeAmtHKD        AS FreezeAmtHKD,
            agentIOU.DayPassed          AS DayPassed,
			ccc.NextFollowDate,
			updBy.wCName AS UpdByName
		FROM
			dbo.CreditControlContact AS ccc WITH (NOLOCK)
			--select wtelebetrid,* from eIOUTran where wtelebetrid in (select rowid from telb.eTelebetAgentWalletTran)
		LEFT JOIN
			RollsMary.dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = ccc.AgentCodeIn
		LEFT JOIN 
			cteIOUALL AS agentIOU ON agentIOU.wAgentCodeIn = ccc.AgentCodeIn
		LEFT JOIN
			RollsMary.dbo.mUsr AS updBy WITH (NOLOCK) ON ccc.UpdBy = updBy.RowID
		WHERE
			ccc.RowID = @pRowID
		GROUP BY 
			ccc.Response,
			ccc.UpdDT,
			a.wCName,
			a.wNickName,
			a.wAgentCode_Display,
			agentIOU.AmountHKD,
            agentIOU.OverdueHKD,
            agentIOU.FreezeAmtHKD,
            agentIOU.DayPassed,
			ccc.NextFollowDate,
			updBy.RowID,
			updBy.wCName
	
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
   END



GO
