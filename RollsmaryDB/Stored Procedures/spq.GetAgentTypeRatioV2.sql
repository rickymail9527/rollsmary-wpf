SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentTypeRatioV2]
(
	/*查數易*/
	@pAgentCodeIn varchar(14),
	@pEndMonth varchar(2) = '',
	@pEndYear varchar(4) = '',
	@pNumOfMonth int = 0
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)
	SELECT * FROM @sRtn sr RETURN
	--*/

	CREATE TABLE #tmpAgentType(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)

	CREATE TABLE #tmpAgentDownLevelCount(
		wAgentCodeIn varchar(14),
		wAgentCount int
	)

	DECLARE @tmpPeriodList TABLE(
		wYear varchar(4),
		wMonth varchar(2)
	)

	DECLARE @sYear int, @sMonth int, @sNumOfMonth int
	DECLARE @sMonthDigits INT = 2
	DECLARE @sYearDigits INT = 4
	DECLARE @sAgentLevelCount INT = 0
	DECLARE @sCastRatio numeric(16,4) = 70;
	SET @sYear = CONVERT(INT, @pEndYear);
	SET @sMonth = CONVERT(INT, @pEndMonth);
	SET @sNumOfMonth = @pNumOfMonth

	WHILE(@sNumOfMonth > 0) BEGIN
		IF @sMonth < 1 BEGIN
			Set @sYear = @sYear -1
			SET @sMonth = 12
		END

		INSERT INTO @tmpPeriodList
		(
		    wYear,
		    wMonth
		)
		VALUES
		(
		    RIGHT(REPLICATE('0', @sYearDigits) + CAST(@sYear as VARCHAR), @sYearDigits), -- wYear - varchar
		    RIGHT(REPLICATE('0', @sMonthDigits) + CAST(@sMonth as VARCHAR), @sMonthDigits) -- wMonth - varchar
		)
			
		SET @sNumOfMonth = @sNumOfMonth - 1
		SET @sMonth = @sMonth -1
	END

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	/*
	Rules 1 : mAgentExt wIsManualAgentType = 'Y' then use mAgent.wAgentType
	Rules 2 : 有下線戶口定為 代理   >>>> ref @sAgentLevelCount
	Rules 3 : 星級身份戶口定為 玩家  >>>> mAgentExt.wMarketLevelType
	Rules 4 : 新開戶没有轉碼或沒有手動定義戶口定為 玩家 
	Rules 5 : 按系統中 代理場次比例 及 代理本金比例 同時達到(或大於)70% 定為 代理  (只計本戶)
	*/
	
	-------------SUM mAgentTypeRatio Table Data
	INSERT INTO #tmpAgentType
	(
	    wAgentCodeIn,
	    wAgentCount,
	    wGamblersCount,
	    wAgentCapital,
	    wGamblersCapital,
	    wAgentType
	)
	SELECT matr.wAgentCodeIn, SUM(matr.wAgentCount), SUM(matr.wGamblersCount), SUM(matr.wAgentCapital), SUM(matr.wGamblersCapital), ''
	FROM dbo.mAgentTypeRatio matr
	LEFT JOIN @tmpPeriodList tpl ON matr.wYearMonth = tpl.wYear+tpl.wMonth
	WHERE 
		(matr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	AND 
		(@pNumOfMonth = 0 or (matr.wYearMonth = tpl.wYear+tpl.wMonth))
	AND 
		matr.wType = 'P'
	AND 
		(matr.wYearMonth <= @pEndYear + @pEndMonth OR (@pEndYear = '' AND @pEndMonth = ''))
	GROUP BY matr.wAgentCodeIn

	-----------下線戶口 COUNT----------
	SELECT @sAgentLevelCount = COUNT(1) FROM dbo.mAgentLevel mal WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn AND ISNULL(mal.wExpireYearMth,'') = ''

	INSERT INTO #tmpAgentDownLevelCount
	(
	    wAgentCodeIn,
	    wAgentCount
	)
	SELECT ma.wAgentCodeIn, count(1)
	FROM dbo.mAgent ma
	INNER JOIN dbo.mAgentLevel mal ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE ma.wType = 'AGENT' AND ma.wStatus <> 'T'
	AND (ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	AND ISNULL(mal.wExpireYearMth,'') = ''
	GROUP BY ma.wAgentCodeIn

	-----------Cast Agent Type Ratio---------
	SELECT @sCastRatio = cast(ISNULL(mst.wValue,'70') AS numeric(16,4)) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'AGENT_TYPE_RATIO'

	SELECT ma.wAgentCodeIn, ISNULL(tat.wAgentCount,0) AS wAgentCount, ISNULL(tat.wGamblersCount,0) AS wGamblersCount, ISNULL(tat.wAgentCapital,0) AS wAgentCapital, ISNULL(tat.wGamblersCapital,0) AS wGamblersCapital, 
		(CASE WHEN mae.wIsManualAgentType = 'Y' THEN ma.wAgentType ELSE --Rules 1
			CASE WHEN tac.wAgentCount > 1 THEN 'AGENT' ELSE  --Rules 2
				CASE WHEN (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' then 'STAR' else 'EMPTY' end) = 'STAR' THEN 'GAMBLERS' ELSE --Rules 3
					CASE WHEN (ISNULL(tat.wAgentCount,0) + ISNULL(tat.wGamblersCount,0)) = 0 THEN 'GAMBLERS' ELSE --Rules 4
						CASE WHEN ((ISNULL(tat.wAgentCount,0) / (CAST(ISNULL(tat.wAgentCount,0) AS numeric(14,6)) + CAST(ISNULL(tat.wGamblersCount,0)AS numeric(14,6)))) * 100) > @sCastRatio and 
								((ISNULL(tat.wAgentCapital,0) / CASE WHEN (ISNULL(tat.wAgentCapital,0) + ISNULL(tat.wGamblersCapital,0)) = 0 THEN 1 ELSE (ISNULL(tat.wAgentCapital,0) + ISNULL(tat.wGamblersCapital,0))END)  * 100) > @sCastRatio
								THEN 'AGENT' ELSE 'GAMBLERS'  --Rules 5
						END
					END
				END
			END
		END) as wAgentType
		--tat.wAgentType 
	FROM dbo.mAgent ma
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
	LEFT JOIN #tmpAgentType tat ON tat.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #tmpAgentDownLevelCount tac ON ma.wAgentCodeIn = tac.wAgentCodeIn
	WHERE (ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	--GROUP BY ma.wAgentCodeIn

	IF OBJECT_ID('tempdb..#tmpAgentType') IS NOT NULL
	DROP TABLE #tmpAgentType

	IF OBJECT_ID('tempdb..#tmpAgentDownLevelCount') IS NOT NULL
	DROP TABLE #tmpAgentDownLevelCount

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate
END
GO
