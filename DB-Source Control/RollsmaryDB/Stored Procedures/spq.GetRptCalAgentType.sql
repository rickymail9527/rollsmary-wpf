SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCalAgentType]
	@pAgentCodeIn varchar(14) = '',
	@pFromYear varchar(4),
	@pFromMonth varchar(2),
	@pToYear varchar(4),
	@pToMonth varchar(2),
	@pIncludeInactiveAccount AS			VARCHAR(1)
AS
BEGIN
	SET NOCOUNT ON;

	-- 報表 
	-- - 身份重計報表

	--DECLARE
	/*Recal AgentType, 查數易*/
	--@pAgentCodeIn varchar(14) = '',
	--@pStartYear varchar(4) = '2016',
	--@pStartYear varchar(2) = '02'
	--@pEndYear varchar(4) = '2017',
	--@pEndMonth varchar(2) = '05'

	
	/*DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),  
		wAgentCode_Display varchar(20), --戶口
		wCName varchar(50), --戶口姓名
		wAgentType varchar(20), --系統建議身份
		wOrg_AgentType varchar(20), --目前身份
		wPlace_AgentCount int, --代理進場(次數)(本戶) 
		wPlace_GamblersCount int, --玩家進場(次數)(本戶) 
		wPlace_AgentCapital numeric(22,4),--代理進場(本金)(本戶) 
		wPlace_GamblersCapital numeric(22,4),--玩家進場(本金)(本戶) 
		wMarketLevelType varchar(15), --星級戶口
		wIsManualAgentType varchar(15), --手動設定身份
		wPlace_DownAgentCount int, --代理進場(次數)（連下線）
		wPlace_DownGamblersCount int, --玩家進場(次數)（連下線）
		wPlace_DownAgentCapital numeric(22,4),--代理進場(本金)（連下線）
		wPlace_DownGamblersCapital numeric(22,4),--玩家進場(本金)（連下線）
		wStatus char(1),--戶口狀態
		wAgentCount int, --有下線
		wIsShareAgent char (1), --股東(是/否)
		wCreateDate DATETIME2, --開戶日期
		wMDBossCName varchar(50),--幕後老闆
		wCreditAmt numeric(22,4),--批額
		wCapitalAmt numeric(22,4),--股本
		wStopM char (1), --停M
		wRolling_A numeric(22,4), --A數轉碼（連下線）
		wRolling_B numeric(22,4), --B數轉碼（連下線）
		wTeleBet numeric(22,4), --聯盟E城轉碼（連下線）
		wAccountTypeName NVARCHAR(100)  --等級
	)
	SELECT * FROM @sRtn sr RETURN    --*/
	
	/*每2個月計算一次 agentType已經是AGENT的可以忽視*/

	CREATE TABLE #tmpAgentLst(
		wAgentCodeIn varchar(14)
	)

	CREATE TABLE #tmpAgentTypeResult(
		wAgentCodeIn varchar(14),
		wAgentType varchar(15),
		wIsUpdateType char(1)
	)

	CREATE TABLE #tmpShareAgent(
		wAgentCodeIn varchar(14),
		wIsShareAgent char(1)
	)

	CREATE TABLE #tmpAgentType(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)

	CREATE TABLE #tmpAgentBalRolling(
	    wAgentCodeIn VARCHAR(14),
		wRolling_A numeric(22,4),
		wRolling_B numeric(22,4),
		wTeleBet numeric(22,4),
		wCreditAmt numeric(22,4),
		wCapitalAmt numeric(22,4),
	)

	CREATE TABLE #tmpAgentCapitalAmt(
	    wAgentCodeIn VARCHAR(14),
		wCapitalAmt numeric(22,4),
	)

	CREATE TABLE #tmpAgentCreditAmt(
	    wAgentCodeIn VARCHAR(14),
		wCreditAmt numeric(22,4)
	)

	CREATE TABLE #tmpDownAgentType(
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

	DECLARE @sFromYear int, @sFromMonth int, @sToYear int, @sToMonth int
	DECLARE @sMonthDigits INT = 2
	DECLARE @sYearDigits INT = 4
	DECLARE @sAgentLevelCount INT = 0
	DECLARE @sCastRatio numeric(16,4) = 70;
	DECLARE @sNow datetime2 = dbo.fnUTC8Now();
	DECLARE @sSystemUsr bigint;

	DECLARE
		@sBeginTranCount		INT = 0
	SET @sFromYear = CONVERT(INT, @pFromYear);
	SET @sFromMonth = CONVERT(INT, @pFromMonth);
	SET @sToYear = CONVERT(INT, @pToYear);
	SET @sToMonth = CONVERT(INT, @pToMonth);

	SELECT @sSystemUsr = cast(ISNULL(mst.wValue,'0') AS bigint) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYSTEM_USER_RID'

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	INSERT INTO #tmpAgentLst
	(
		wAgentCodeIn
	)
	SELECT ma.wAgentCodeIn
	FROM dbo.mAgent ma
	LEFT JOIN dbo.mAgentTypeRatio matr ON ma.wAgentCodeIn = matr.wAgentCodeIn AND matr.wType = 'P' AND 
		CONVERT(date, matr.wYearMonth + '01') BETWEEN CONVERT(date, @pFromYear + @pFromMonth + '01') AND CONVERT(date, @pToYear + @pToMonth + '01')
	INNER JOIN RollsMary.dbo.mAgentFollow af WITH(NOLOCK) ON af.wAgentCodeIn = ma.wAgentCodeIn AND af.wStatus = 'A' 
    INNER JOIN RollsMary.dbo.mAgentFollowDtl afd WITH(NOLOCK) ON afd.wAgentFollowRid = af.wOrgRID AND afd.wStatus = 'A' AND af.wYearMth = afd.wYearMth
    INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.RowID = af.wDeptRid AND md.wActive = 'A' AND md.wCode = 'DEVELOP'
    INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = afd.wUsrRid
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
	--	matr.wType = 'P'
	----AND 
	----	ma.wAgentType <> 'AGENT'
	--AND 
		mae.wIsManualAgentType <> 'Y'
	--AND 
	--	CONVERT(date, matr.wYearMonth + '01') BETWEEN CONVERT(date, @pFromYear + @pFromMonth + '01') AND CONVERT(date, @pToYear + @pToMonth + '01')
    AND
       af.wYearMth = ''
	AND ma.wAgentLevel = 3
	GROUP BY ma.wAgentCodeIn
	/*
	Rules 1 : mAgentExt wIsManualAgentType = 'Y' then use mAgent.wAgentType
	Rules 2 : 有下線戶口定為 代理   >>>> ref @sAgentLevelCount
	Rules 3 : 星級身份戶口定為 玩家  >>>> mAgentExt.wMarketLevelType
	Rules 4 : 新開戶没有轉碼或沒有手動定義戶口定為 玩家 
	Rules 5 : 按系統中 代理場次比例 及 代理本金比例 同時達到(或大於)70% 定為 代理  (只計本戶)
	*/

	/*OP#35922
	Rules 1 : 新開戶沒有轉碼或沒有手動定義戶口定為 玩家    
	Rules 2 : 有B數轉碼定義為代理    
	Rules 3 : 代理進場比率(次數)(連下線)(大於70% 為代理)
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
	AND 
		CONVERT(date, matr.wYearMonth + '01') BETWEEN CONVERT(date, @pFromYear + @pFromMonth + '01') AND CONVERT(date, @pToYear + @pToMonth + '01')
	GROUP BY matr.wAgentCodeIn

	------------SUM mAgentBalRollingMonth Table Data
	INSERT INTO #tmpAgentBalRolling
	(
	    wAgentCodeIn,
		wRolling_A,
		wRolling_B,
		wTeleBet
	)
	SELECT tal.wAgentCodeIn, SUM(mabr.wRollingAPlayHKD_WithoutInstant ), SUM(mabr.wRollingBPlayHKD_WithoutInstant ), SUM(mabr.wTelAPlayHKD_WithoutInstant + mabr.wTelBPlayHKD_WithoutInstant + mabr.wEasyBetSettledAPlayHKD_WithoutInstant + mabr.wEasyBetSettledBPlayHKD_WithoutInstant)
	FROM #tmpAgentLst tal
	INNER JOIN mAgentLevel mal ON mal.wLvlAgentCodeIn = tal.wAgentCodeIn and mal.wExpireYearMth = ''
	LEFT JOIN mAgentBalRollingMonth mabr ON mal.wAgentCodeIn = mabr.wAgentCodeIn AND mabr.wYearMth BETWEEN @pFromYear + @pFromMonth AND @pToYear + @pToMonth
	GROUP BY tal.wAgentCodeIn

	-------------SUM wCapitalAmt from mAgentBal
	INSERT INTO  #tmpAgentCapitalAmt
	(
	    wAgentCodeIn,
		wCapitalAmt
	)
	SELECT tal.wAgentCodeIn,SUM(ISNULL(AB.wCapitalAmt,0)*ISNULL(CR.wFxRate, 1))
	FROM #tmpAgentLst tal
	LEFT JOIN dbo.mAgentBal AB ON AB.wAgentCodeIn = tal.wAgentCodeIn
	LEFT JOIN #sCurrRate CR
	ON AB.wCurrCode = CR.wCurrCode AND CR.wToCurrCode = 'HKD'
	GROUP BY tal.wAgentCodeIn 

    -------------SUM wCreditAmt from eCreditTran
	INSERT INTO #tmpAgentCreditAmt(
	    wAgentCodeIn ,
		wCreditAmt 
	)
	SELECT tal.wAgentCodeIn,SUM(ISNULL(ect.wCreditAmt,0)*ISNULL(CR.wFxRate, 1)  +ISNULL(ect.wCreditAmtYellow,0)*ISNULL(CR.wFxRate, 1) + ISNULL(ect.wCreditCapitalAmt,0)*ISNULL(CR.wFxRate, 1) 
	                                                      + ISNULL(ect.wCreditAmtForeign, 0)*ISNULL(CR.wFxRate, 1) + ISNULL(ect.wMasterCasinoCreditAmt,0)*ISNULL(CR.wFxRate, 1))
	FROM #tmpAgentLst tal
    LEFT Join dbo.eCreditTran ect ON ect.wAgentCodeIn = tal.wAgentCodeIn
	LEFT JOIN #sCurrRate CR
	ON ect.wCurrCode = CR.wCurrCode AND CR.wToCurrCode = 'HKD'
	WHERE ect.wStatus = 'O'
    GROUP BY tal.wAgentCodeIn

	-- 下線戶口 Ratio Table Data

	INSERT INTO #tmpDownAgentType
	(
	   wAgentCodeIn,
	    wAgentCount,
	    wGamblersCount,
	    wAgentCapital,
	    wGamblersCapital,
	    wAgentType
	)
	SELECT tal.wAgentCodeIn, SUM(ISNULL(matr.wAgentCount,0)), SUM(ISNULL(matr.wGamblersCount,0)), SUM(ISNULL(matr.wAgentCapital,0)), SUM(ISNULL(matr.wGamblersCapital,0)), ''
	FROM #tmpAgentLst tal
	INNER JOIN mAgentLevel mal ON mal.wLvlAgentCodeIn = tal.wAgentCodeIn and mal.wExpireYearMth = ''
	INNER JOIN mAgentTypeRatio matr ON mal.wAgentCodeIn = matr.wAgentCodeIn
	WHERE 
		matr.wType = 'P'
    AND CONVERT(date, matr.wYearMonth + '01') BETWEEN CONVERT(date, @pFromYear + @pFromMonth + '01') AND CONVERT(date, @pToYear + @pToMonth + '01')
	GROUP BY tal.wAgentCodeIn

	-- 是否股東
	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wForeignCapitalAmt FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wForeignCapitalAmt FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	INSERT INTO #tmpShareAgent
	(
		wAgentCodeIn,
		wIsShareAgent
	)
	SELECT s.wAgentCodeIn , CASE WHEN (s.wCapitalAmt > 0 OR s.wForeignCapitalAmt>0) THEN 'Y' ELSE 'N' END
	FROM
	(
	SELECT tal.wAgentCodeIn,SUM(ISNULL(ect.wCapitalAmt,0)) wCapitalAmt,SUM(ISNULL(ect.wForeignCapitalAmt,0)) wForeignCapitalAmt FROM #tmpAgentLst tal 
	LEFT JOIN cteAllCreditTran ect on tal.wAgentCodeIn = ect.wAgentCodeIn
	GROUP BY tal.wAgentCodeIn
	) s

	-----------下線戶口 COUNT----------
	--SELECT @sAgentLevelCount = COUNT(1) FROM dbo.mAgentLevel mal WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn AND ISNULL(mal.wExpireYearMth,'') = ''

	INSERT INTO #tmpAgentDownLevelCount
	(
	    wAgentCodeIn,
	    wAgentCount
	)
	SELECT tal.wAgentCodeIn, count(1)
	FROM #tmpAgentLst tal
	INNER JOIN dbo.mAgentLevel mal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn and mal.wExpireYearMth = ''
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
	WHERE ma.wType = 'AGENT' AND ma.wStatus <> 'T'
	AND ISNULL(mal.wExpireYearMth,'') = ''
	GROUP BY tal.wAgentCodeIn

	-----------Cast Agent Type Ratio---------
	SELECT @sCastRatio = cast(ISNULL(mst.wValue,'70') AS numeric(16,4)) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'AGENT_TYPE_RATIO'

	--INSERT INTO #tmpAgentTypeResult
	--(
	--    wAgentCodeIn,
	--    wAgentType,
	--	wIsUpdateType
	--)
	SELECT ma.wAgentCodeIn,ma.wAgentCode_Display,ma.wCName, /*ISNULL(tat.wAgentCount,0) AS wAgentCount, ISNULL(tat.wGamblersCount,0) AS wGamblersCount, ISNULL(tat.wAgentCapital,0) AS wAgentCapital, ISNULL(tat.wGamblersCapital,0) AS wGamblersCapital,*/
		--(CASE WHEN mae.wIsManualAgentType = 'Y' THEN ma.wAgentType ELSE --Rules 1
		--	CASE WHEN tac.wAgentCount > 1 THEN 'AGENT' ELSE  --Rules 2
		--		CASE WHEN (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = 'STAR' THEN 'GAMBLERS' ELSE --Rules 3
		--			CASE WHEN (ISNULL(tat.wAgentCount,0) + ISNULL(tat.wGamblersCount,0)) = 0 THEN 'GAMBLERS' ELSE --Rules 4
		--				CASE WHEN ((ISNULL(tat.wAgentCount,0) / (CAST(ISNULL(tat.wAgentCount,0) AS numeric(14,6)) + CAST(ISNULL(tat.wGamblersCount,0)AS numeric(14,6)))) * 100) > @sCastRatio and 
		--						((ISNULL(tat.wAgentCapital,0) / CASE WHEN (ISNULL(tat.wAgentCapital,0) + ISNULL(tat.wGamblersCapital,0)) = 0 THEN 1 ELSE (ISNULL(tat.wAgentCapital,0) + ISNULL(tat.wGamblersCapital,0))END)  * 100) > @sCastRatio
		--						THEN 'AGENT' ELSE 'GAMBLERS'  --Rules 5
		--				END
		--			END
		--		END
		--	END
		--END) as wAgentType,
		(CASE WHEN mae.wIsManualAgentType = 'Y' THEN ma.wAgentType ELSE
             CASE WHEN (ISNULL(tat.wAgentCount,0) + ISNULL(tat.wGamblersCount,0)) = 0 THEN 'GAMBLERS' ELSE --Rules 1
			      CASE WHEN EXISTS(SELECT 1 FROM #tmpAgentLst tal INNER JOIN dbo.eRollTran et ON tal.wAgentCodeIn = et.wAgentCodeIn
				             WHERE et.wRefNoBPlay <>'') THEN 'AGENT' ELSE --Rules 2
		              CASE WHEN ((ISNULL(tat.wAgentCount,0) / (CAST(ISNULL(tat.wAgentCount,0) AS numeric(14,6)) + CAST(ISNULL(tat.wGamblersCount,0)AS numeric(14,6)))) * 100) > @sCastRatio
					            THEN 'AGENT' ELSE 'GAMBLERS'  --Rules 3
				       END
                   END
              END
        END) AS wAgentType,
		ma.wAgentType as wOrg_AgentType,
		tat.wAgentCount AS wPlace_AgentCount,
		tat.wGamblersCount AS wPlace_GamblersCount,
		tat.wAgentCapital AS wPlace_AgentCapital,
		tat.wGamblersCapital AS wPlace_GamblersCapital,
		(CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) AS wMarketLevelType,
		mae.wIsManualAgentType,
		ISNULL(tdat.wAgentCount,0) AS wPlace_DownAgentCount,
		ISNULL(tdat.wGamblersCount,0) AS wPlace_DownGamblersCount,
		ISNULL(tdat.wAgentCapital,0) AS wPlace_DownAgentCapital,
		ISNULL(tdat.wGamblersCapital,0) AS wPlace_DownGamblersCapital,
		ma.wStatus,
		tac.wAgentCount -1 wAgentCount,
		tsa.wIsShareAgent,
		ma.wCreateDate,
		ISNULL(mae.wStopM, 'N') AS wStopM,
		ISNULL(maMd.wCName,'') AS wMDBossCName,
		ISNULL(taca.wCapitalAmt,0) AS wCapitalAmt,
		ISNULL(tacra.wCreditAmt,0) AS wCreditAmt,
		ISNULL(tabr.wRolling_A,0) AS wRolling_A,
		ISNULL(tabr.wRolling_B,0) AS wRolling_B,
		ISNULL(tabr.wTeleBet,0) AS wTeleBet,
		ISNULL(mlu.wTitle,'') AS wAccountTypeName
		--tat.wAgentType 
	FROM #tmpAgentLst tal
	INNER JOIN dbo.mAgent ma ON tal.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgent maMD ON maMD.wType = 'AUTH' AND maMD.wAuthIdentity = 'MDBOSS' AND ma.wAgentCodeIn = maMD.wUpLvlAgentCodeIn AND maMD.wStatus = 'A'
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
	LEFT JOIN #tmpAgentType tat ON tat.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #tmpAgentDownLevelCount tac ON ma.wAgentCodeIn = tac.wAgentCodeIn
	LEFT JOIN #tmpDownAgentType tdat ON tal.wAgentCodeIn = tdat.wAgentCodeIn
	LEFT JOIN #tmpShareAgent tsa ON tsa.wAgentCodeIn = tal.wAgentCodeIn
	LEFT JOIN #tmpAgentBalRolling tabr ON tabr.wAgentCodeIn = tal.wAgentCodeIn
	LEFT JOIN #tmpAgentCapitalAmt taca ON taca.wAgentCodeIn = tal.wAgentCodeIn
	LEFT JOIN #tmpAgentCreditAmt tacra ON tacra.wAgentCodeIn = tal.wAgentCodeIn
	LEFT JOIN dbo.mLookUp mlu ON mlu.wCode = ma.wAccountType AND mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wActive = 'Y'
	WHERE (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
	--GROUP BY ma.wAgentCodeIn

	--SELECT * FROM #tmpAgentTypeResult

	IF OBJECT_ID('tempdb..#tmpAgentLst') IS NOT NULL
	DROP TABLE #tmpAgentLst

	IF OBJECT_ID('tempdb..#tmpAgentType') IS NOT NULL
	DROP TABLE #tmpAgentType

	IF OBJECT_ID('tempdb..#tmpDownAgentType') IS NOT NULL
	DROP TABLE #tmpDownAgentType

	IF OBJECT_ID('tempdb..#tmpAgentDownLevelCount') IS NOT NULL
	DROP TABLE #tmpAgentDownLevelCount

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#tmpAgentTypeResult') IS NOT NULL
	DROP TABLE #tmpAgentTypeResult

	IF OBJECT_ID('tempdb..#tmpShareAgent') IS NOT NULL
	DROP TABLE #tmpShareAgent



	IF OBJECT_ID('tempdb..#tmpAgentBalRolling') IS NOT NULL
	DROP TABLE #tmpAgentBalRolling

	IF OBJECT_ID('tempdb..#tmpAgentCapitalAmt') IS NOT NULL
	DROP TABLE #tmpAgentCapitalAmt

	IF OBJECT_ID('tempdb..#tmpAgentCreditAmt') IS NOT NULL
	DROP TABLE #tmpAgentCreditAmt
END

GO
