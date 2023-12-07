
CREATE PROCEDURE [CRMspq].[GetAgentIOU]
(
	@pAgentCodeIn varchar(14),
	@pYaerMonth varchar(6),
	@pShowSubLevel char(1)
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wOutstanding numeric(18,4),
		wFxRate numeric(12,6),
		wCurDateTime datetime2(7),
		wCheckOutDateTime datetime2(7),
		wCreditDay int,
		wMType varchar(5),
		wTranType varchar(5),
		wOverdue char(1),
		wBadDebt char(1),
		wFreezeAmt numeric(18,4),
		wRateType char(1),
		wDayOverDue int
	)
	SELECT * FROM @sRtn sr RETURN
	*/

	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)

	Insert into #sTmpLevelList
	Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
	From dbo.fnGetLevelListWithFilter(null, @pYaerMonth, 'N', 'N','',@pAgentCodeIn,'0','Y')
	WHERE
		--wLvlAgentCodeIn = @pAgentCodeIn
		((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
		(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	SELECT mai.wAgentCodeIn, mai.wCurrCode, mai.wOutstanding * (CASE WHEN mai.wRateType = 'D' THEN scr.wFxRate ELSE mai.wFxRate END) AS wOutstanding,
		 mai.wFxRate, mai.wCurDateTime, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime) AS wCheckOutDateTime, 
		mai.wCreditDay, mai.wMType, mai.wTranType, mai.wOverdue, mai.wBadDebt, mai.wFreezeAmt, mai.wRateType,
		DATEDIFF(dd, DATEADD(dd,mai.wCreditDay, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime)), dbo.fnUTC8Now()) AS wDayOverDue
	FROM dbo.mAgentIOU mai
	LEFT JOIN #sCurrRate scr ON mai.wCurrCode = scr.wCurrCode
	WHERE --ert.wAgentCodeIn = @pAgentCodeIn
		     (@pAgentCodeIn = '' or mai.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList))

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
	DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate

END