SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlDailyFollowTips] (
	@pType VARCHAR(10)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sNow DATE = CONVERT(date, dbo.fnUTC8Now()) 

	;WITH cteCurrList AS (
	SELECT 
		wCurr AS wCurrCode, 
		wToCurr AS wToCurrCode, 
		wFxRate, 
		'D' AS wRateType
	FROM dbo.fnGetCurrListByDate('','HKD', @sNow)
	),
	cteDayCount AS (
	SELECT 
		wAgentCodeIn = ma.wAgentCodeIn,
		wOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN  scr.wFxRate ELSE miou.wFxRate END ELSE 0 END),
		wDayPassed = MAX(CASE WHEN miou.wMType IN ('Y','F')
						THEN  
							DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						ELSE
							DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						END)
	FROM 
		dbo.mAgent ma
	INNER JOIN mAgentIOU miou
		ON miou.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteCurrList scr 
		ON miou.wCurrCode = scr.wCurrCode
	WHERE 
		miou.wCheckOutDateTime IS NOT NULL AND ISNULL(miou.wBadDebt, 'N') = 'N'
	GROUP BY ma.wAgentCodeIn
	),
	cteAllCreditControlContact AS (
		SELECT RowID, wAgentCodeIn, wSeq, wResponse, wSolutionExpDate, wFollowDateTime, wIsNotice 
		FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSeq, wResponse, wSolutionExpDate, wFollowDateTime, wIsNotice  
		FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	),
	cteLastSeq AS(
		SELECT wAgentCodeIn, wSeq = MAX(wSeq)
		FROM cteAllCreditControlContact		
		GROUP BY wAgentCodeIn
	)
	SELECT 
		ma.wAgentCode_Display, 
		ma.wCName, 
		cdc.wOverdueHKD,
		cdc.wDayPassed, 
		ccc.wResponse
	FROM cteAllCreditControlContact ccc
	INNER JOIN cteLastSeq cls 
		ON ccc.wSeq = cls.wSeq
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ccc.wAgentCodeIn
	LEFT JOIN cteDayCount cdc
		ON cdc.wAgentCodeIn = ccc.wAgentCodeIn
	WHERE 
		(@pType = 'S' AND ccc.wSolutionExpDate = @sNow)
		OR
		(@pType = 'F' AND CONVERT(date, ccc.wFollowDateTime) = @sNow AND ccc.wIsNotice = 1)
END
GO
