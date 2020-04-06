SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAgentType]
	/*
	版面:報表 戶口資料表 戶口身份判定報表 
	 exec [spq].[GetRptAgentType] '','2015','10','2','N'
	 exec [spq].[GetRptAgentType] '','2015','02','2','N'
	*/
	@pAgentCodeIn varchar(14) = '',
	@pEndYear varchar(4) = '2015',
	@pEndMonth varchar(2) = '02',
	@pNumOfMonth int = 2,
	@pIncludeInactiveAccount AS			VARCHAR(1) ='N'
AS
BEGIN
	SET NOCOUNT ON;

	--For dbml
	
     /*   DECLARE @sRtn TABLE(
		[wAgentCodeIn] varchar(14), 
		[wAgentCode_Display] nvarchar(30), 
		[wAgentCName] nvarchar(50), 
		[wAuto_AgentType] varchar(15), 
		[wAgentType] varchar(15), 
		[wPSAgentType] nvarchar(50), 
		[wPlace_AgentCount] int, 
		[wPlace_GamblersCount] int, 
		[wPlace_Capital] decimal(22,4), 
		[wGamblersCapital] decimal(22,4), 
		[wIsManualSetAgentType] char(1), 
		[wHaveDownLine] varchar(1), 
		[wMarketLevelType] varchar(4)
	)

	SELECT * FROM @sRtn sr RETURN
	--*/

	CREATE TABLE #tmpAgentLst(
		wAgentCodeIn varchar(14)
	)

	CREATE TABLE #tmpAgentTypeResult(
		wAgentCodeIn varchar(14),
		wAgentType varchar(15),
		wIsUpdateType char(1)
	)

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
	DECLARE @sNow datetime2 = dbo.fnUTC8Now();
	DECLARE @sSystemUsr bigint;
	DECLARE
		@sBeginTranCount		INT = 0
	SET @sYear = CONVERT(INT, @pEndYear);
	SET @sMonth = CONVERT(INT, @pEndMonth);
	SET @sNumOfMonth = @pNumOfMonth

--	SELECT @sSystemUsr = cast(ISNULL(mst.wValue,'0') AS bigint) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYSTEM_USER_RID'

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

	INSERT INTO #tmpAgentLst
	(
		wAgentCodeIn
	)
	SELECT matr.wAgentCodeIn
	FROM dbo.mAgentTypeRatio matr
	INNER JOIN @tmpPeriodList tpl ON matr.wYearMonth = tpl.wYear+tpl.wMonth
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = matr.wAgentCodeIn
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
		(ISNULL(@pAgentCodeIn,'') = '' OR matr.wAgentCodeIn = @pAgentCodeIn)
--		matr.wType = 'P'
--	AND 
--		ma.wAgentType <> 'AGENT'
	--AND 
	--	mae.wIsManualAgentType <> 'Y'
	GROUP BY matr.wAgentCodeIn
	/*
	Rules 1 : mAgentExt wIsManualAgentType = 'Y' then use mAgent.wAgentType
	Rules 2 : 有下線戶口定為 代理   >>>> ref @sAgentLevelCount
	Rules 3 : 星級身份戶口定為 玩家  >>>> mAgentIdentity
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
	FROM #tmpAgentLst tal
	LEFT JOIN mAgentTypeRatio matr ON tal.wAgentCodeIn = matr.wAgentCodeIn
	WHERE 
		matr.wType = 'P'
	GROUP BY matr.wAgentCodeIn

	-----------下線戶口 COUNT----------
	--SELECT @sAgentLevelCount = COUNT(1) FROM dbo.mAgentLevel mal WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn AND ISNULL(mal.wExpireYearMth,'') = ''

	INSERT INTO #tmpAgentDownLevelCount
	(
	    wAgentCodeIn,
	    wAgentCount
	)
	SELECT tal.wAgentCodeIn, count(1)
	FROM #tmpAgentLst tal
	INNER JOIN dbo.mAgentLevel mal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
	WHERE ma.wType = 'AGENT' AND ma.wStatus <> 'T'
	AND ISNULL(mal.wExpireYearMth,'') = ''
	GROUP BY tal.wAgentCodeIn;

	CREATE TABLE #sTmpGrpLevelList (
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14)
        PRIMARY KEY (wAgentCodeIn, wLvlAgentCodeIn)
	)

	--get 本戶連下線
			Declare @sCurYearMth varchar(7) = RIGHT(REPLICATE('0', 4) + CAST(YEAR(GETDATE()) as VARCHAR), 4) +
											  RIGHT(REPLICATE('0', 2) + CAST(MONTH(GETDATE()) as VARCHAR), 2)
			INSERT 
				#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				mal.wAgentCodeIn, mal.wLvlAgentCodeIn
			FROM 
				mAgentLevel mal
			WHERE 
				wEffectYearMth <= @sCurYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sCurYearMth
					)
				AND 
					(ISNULL(@pAgentCodeIn,'') = '' OR mal.wLvlAgentCodeIn = @pAgentCodeIn)
            GROUP BY
                mal.wAgentCodeIn, mal.wLvlAgentCodeIn;

	-----------Cast Agent Type Ratio---------
--	SELECT @sCastRatio = cast(ISNULL(mst.wValue,'70') AS numeric(16,4)) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'AGENT_TYPE_RATIO'

	--INSERT INTO #tmpAgentTypeResult
	--(
	--    wAgentCodeIn,
	--    wAgentType,
	--	wIsUpdateType
	--)

	--SELECT TOP 50 * FROM dbo.eMDContactNotes

	--WITH cteRollTranMDContact as(
	--	SELECT rt.wAgentCodeIn,rt.wTranNo, n.wMDAgentType,n.wUpdDt, ROW_NUMBER() OVER(PARTITION BY rt.wAgentCodeIn ORDER BY n.wUpdDt DESC) AS wAgentOrder
	--	FROM dbo.eRollTran rt INNER JOIN dbo.eMDContactNotes n ON rt.wTranNo = n.wRollTranNo 
	--),
	--cteRollTranMDContactFilter as(
	--	SELECT cteRollTranMDContact.wAgentCodeIn ,
 --              cteRollTranMDContact.wTranNo ,
 --              cteRollTranMDContact.wMDAgentType ,
 --              cteRollTranMDContact.wUpdDt ,
 --              cteRollTranMDContact.wAgentOrder FROM cteRollTranMDContact WHERE wAgentOrder = 1
	--)

	--WITH cteAgentTypeRatio AS (
	--	SELECT gl.wAgentCodeIn AS wAgentCodeIn, SUM(wAgentCount) AS wAgentCount, SUM(wGamblersCount) AS wGamblersCount, 
	--			SUM(wAgentCapital) AS wAgentCapital, SUM(wGamblersCapital) AS wGamblersCapital, wYearMonth  
	--	FROM  #sTmpGrpLevelList gl 
	--	INNER JOIN mAgentTypeRatio atr ON gl.wAgentCodeIn = atr.wAgentCodeIn
	--	INNER JOIN @tmpPeriodList tpl ON atr.wYearMonth = tpl.wYear+tpl.wMonth
	--	GROUP BY gl.wAgentCodeIn,wYearMonth
	--)
	--SELECT * FROM cteAgentTypeRatio ORDER BY wYearMonth DESC;



	WITH cteAgentTypeRatio AS (
		SELECT gl.wAgentCodeIn AS wAgentCodeIn, SUM(wAgentCount) AS wAgentCount, SUM(wGamblersCount) AS wGamblersCount, 
				SUM(wAgentCapital) AS wAgentCapital, SUM(wGamblersCapital) AS wGamblersCapital  
		FROM  #sTmpGrpLevelList gl 
		INNER JOIN mAgentTypeRatio atr
		ON gl.wAgentCodeIn = atr.wAgentCodeIn
		GROUP BY gl.wAgentCodeIn
	)
	SELECT ma.wAgentCodeIn,ma.wAgentCode_Display,ma.wCName AS wAgentCName, /*ISNULL(tat.wAgentCount,0) AS wAgentCount, ISNULL(tat.wGamblersCount,0) AS wGamblersCount, ISNULL(tat.wAgentCapital,0) AS wAgentCapital, ISNULL(tat.wGamblersCapital,0) AS wGamblersCapital,*/
		(CASE WHEN mae.wIsManualAgentType = 'Y' THEN ma.wAgentType ELSE --Rules 1
			CASE WHEN tac.wAgentCount > 1 THEN 'AGENT' ELSE  --Rules 2
				CASE WHEN ma.wAccountType = 'G03' THEN 'GAMBLERS' ELSE --Rules 3
					CASE WHEN (ISNULL(tat.wAgentCount,0) + ISNULL(tat.wGamblersCount,0)) = 0 THEN 'GAMBLERS' ELSE --Rules 4
						CASE WHEN ((ISNULL(tat.wAgentCount,0) / (CAST(ISNULL(tat.wAgentCount,0) AS numeric(14,6)) + CAST(ISNULL(tat.wGamblersCount,0)AS numeric(14,6)))) * 100) > @sCastRatio and 
								((ISNULL(tat.wAgentCapital,0) / CASE WHEN (ISNULL(tat.wAgentCapital,0) + ISNULL(tat.wGamblersCapital,0)) = 0 THEN 1 ELSE (ISNULL(tat.wAgentCapital,0) + ISNULL(tat.wGamblersCapital,0))END)  * 100) > @sCastRatio
								THEN 'AGENT' ELSE 'GAMBLERS'  --Rules 5
						END
					END
				END
			END
		END) as wAuto_AgentType,
		ISNULL(ma.wAgentType,'') AS wAgentType,
		--mdcontact.wMDAgentType AS wPSAgentType,
		N'玩' + CONVERT(VARCHAR, CONVERT(DECIMAL(10,2),((ratio.wGamblersCount / CONVERT(DECIMAL(10,2),(ratio.wAgentCount + ratio.wGamblersCount)) * 100)))) + '%' + ' | ' + CONVERT(VARCHAR, CONVERT(DECIMAL(10,2),((ratio.wAgentCount / CONVERT(DECIMAL(10,2),(ratio.wAgentCount + ratio.wGamblersCount)) * 100)))) +'%' + N'代' AS wPSAgentType,
		tat.wAgentCount as wPlace_AgentCount, 
		tat.wGamblersCount as wPlace_GamblersCount,
		tat.wAgentCapital as wPlace_Capital,
		tat.wGamblersCapital,
		ISNULL(mae.wIsManualAgentType,'') as wIsManualSetAgentType,
		(CASE WHEN tac.wAgentCount >1 THEN 'Y' ELSE '' END) as wHaveDownLine,
		(CASE WHEN ma.wAccountType = 'G03' THEN 'STAR' ELSE '' END) as wMarketLevelType -- mAgentIdentity (Star)
	FROM #tmpAgentLst tal
	INNER JOIN dbo.mAgent ma ON tal.wAgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN cteRollTranMDContactFilter mdcontact ON tal.wAgentCodeIn = mdcontact.wAgentCodeIn
	LEFT JOIN cteAgentTypeRatio ratio ON ma.wAgentCodeIn = ratio.wAgentCodeIn
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #tmpAgentType tat ON tat.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #tmpAgentDownLevelCount tac ON ma.wAgentCodeIn = tac.wAgentCodeIn
	WHERE (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
	--GROUP BY ma.wAgentCodeIn

	--SELECT * FROM #tmpAgentTypeResult

	IF OBJECT_ID('tempdb..#tmpAgentLst') IS NOT NULL
	DROP TABLE #tmpAgentLst

	IF OBJECT_ID('tempdb..#tmpAgentType') IS NOT NULL
	DROP TABLE #tmpAgentType

	IF OBJECT_ID('tempdb..#tmpAgentDownLevelCount') IS NOT NULL
	DROP TABLE #tmpAgentDownLevelCount

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#tmpAgentTypeResult') IS NOT NULL
	DROP TABLE #tmpAgentTypeResult
END

GO
