SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetRptAgentAccTypeGInternalCond](
	/*版面:報表--MD報表->尊悅卡（內部條件）報表 
	  2019-11-18,OP#34955,Create SP
	  2020-01-14,OP#36389 [新會籍] 尊悅卡內部條件報表優化
	  2020-02-03,OP#36389 [新會籍] 尊悅卡內部條件報表優化，新增一個Filter週期
	  2020-02-05 OP#36675,轉碼排除 program下水(eRollTran.wProgramCentreRID 不為空)
	  2020-03-24,OP#36389 添加F數當月下水 (萬)
	  2020-04-27,OP#36389 修改A數和B數計算, 判斷“當月下水達標”條件
	  2020-05-08_15:43:04 改爲從dbo.PitTranRoll取上下數， 因爲PitTranCapital是記錄入場離場的本金， 這個月有入場， 未離場， 不應該只拿本月的本金，就說是他這個月的上下數。
	  2020-07-01_18:51:52 上下數有重複Data Group by  wCompNo, 只取Top 1 wCageCodeIn
	  2020-07-02_15:48:05 上下數改爲跟查數易的一致 SUNERP.spq.GetCustWinLossTranList, 即每個PitTranRID，每個PitDate，只取最新的一條PitTranRoll上下數

	  EXEC spq.GetRptAgentAccTypeGInternalCond '','','2016','04'
	*/
	@pAgentCodeIn VARCHAR(14) ,
	@pSpecialAccountType VARCHAR(10),
	@pToYear VARCHAR(4),
	@pToMth VARCHAR(2)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sMainCompNo INT = 95,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sUseArchRollTran VARCHAR(1),
			@sCurYear VARCHAR(4),
			@sCurMonth VARCHAR(2),
			@sLastYear VARCHAR(4),
			@sLastMonth VARCHAR(2),
			@sBaseAmt NUMERIC(18,4) = 10000,
			@sLoopMth int = 1

	DECLARE @sRtn TABLE(
		AgentCodeIn VARCHAR(14) NOT NULL, --戶口ID
		AgentCode_Old NVARCHAR(20), --戶口編號
		AgentCName NVARCHAR(50), --戶口名稱
		AccountTypeName NVARCHAR(50) NOT NULL, --(現時)會籍身份
		SpecialAccountTypeName NVARCHAR(50) NOT NULL, --（特批）會籍身份
		ConditionStr NVARCHAR(50) NOT NULL, --條件
		CurMthWinLossAPlay10k NUMERIC(18,4) NOT NULL, --當月下水(萬)A數
		CurMthWinLossBPlay10k NUMERIC(18,4) NOT NULL, --當月下水(萬)B數
		CurMthWinLossFPlay10k NUMERIC(18,4) NOT NULL, --當月下水(萬)F數
		MDFollowerGroup NVARCHAR(200) ,--MD跟進組別
		MDFollower NVARCHAR(200)  --MD跟進同事
	)

	/*
		SELECT *
		FROM @sRtn
		return
	*/

	CREATE TABLE #TempTelebetTranAPlayBEX(
		AdmissionID BIGINT
	)
	CREATE INDEX index_admissinID ON #TempTelebetTranAPlayBEX(AdmissionID)

	--2020-05-08_15:43:04 上下數改爲從dbo.PitTranRoll取上下數， 因爲PitTranCapital是記錄入場離場的本金， 這個月有入場， 未離場， 不應該只拿本月的本金，就說是他這個月的上下數。
	CREATE TABLE #TempPitTranRoll(
		AgentCodeIn VARCHAR(14),
		PitTranRID BIGINT,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
	--	RecType VARCHAR(10),
		WinLoss NUMERIC(18,4),
		PlayType VARCHAR(1)
	)

	CREATE TABLE #sYearMonthList (
		wYearMth VARCHAR(6),
		wMthCount int
	);

	CREATE TABLE #sAgentForeignTran(
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(4),
		wYearMth VARCHAR(6),
		wWinLossHKD NUMERIC(18,4)
	)
	
	CREATE TABLE #sAgentList(
		wAgentCodeIn VARCHAR(14)
	)
	--SELECT @sCurYear = msp.wYear, @sCurMonth = msp.wMonth
	--FROM RollsMary.dbo.mSettlePeriod msp
	--WHERE msp.wCompNo = @sMainCompNo AND
	--	  @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	SELECT  @sCurYear = @pToYear, @sCurMonth  = @pToMth ;

	--WHILE @sLoopMth >= 0 BEGIN
	--INSERT INTO #sYearMonthList (wYearMth, wMthCount)
	--   SELECT
	--	CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @sNow) AS DATETIME2), 112), 
	--	@sLoopMth

 --       SET @sLoopMth = @sLoopMth -1
	--END

	--B數（菲律賓+西港）
	CREATE TABLE #sBPlayCompList(
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
	);

	--包偷食AdmissionID
	INSERT INTO #TempTelebetTranAPlayBEX --取得開數 Agent wRatio =0, 有B數單爲偷食
	(
	    AdmissionID
	)
	SELECT tt.AdmissionID
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN [RollsMary].dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN [RollsMary].dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0

	INSERT INTO #sBPlayCompList(wCompNo, wCageCodeIn)
		SELECT mc.wCompNo,MIN(mc.wCageCodeIn) -- 2020-07-01_18:51:52 上下數有重複Data Group by  wCompNo, 只取Top 1 wCageCodeIn		
			FROM RollsMary.dbo.mCage AS mc INNER JOIN		
			RollsMary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
			WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A'
			GROUP BY mc.wCompNo;

	EXEC RollsMary.spq.GetUseArch @pTable = 'eRollTran',   -- varchar(50)
		                    @pDateTime = @sNow,	 -- varchar(20)
							@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y' AND wProgramCentreRID IS NULL
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.dbo.eRollTran WITH (nolock) WHERE  wProgramCentreRID IS NULL   --2020-02-05 OP#36675,轉碼排除 program下水(wProgramCentreRID 不為空)
	),
	--2020-07-02_15:48:05 上下數改爲跟查數易的一致 SUNERP.spq.GetCustWinLossTranList, 即每個PitTranRID，每個PitDate，只取最新的一條PitTranRoll上下數
	ctePitTranRoll AS (
		SELECT pt.AgentCodeIn, pt.RowID, ptr.PitYear, ptr.PitMonth, --ptr.RecType, 
				ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			(ptr.WinLoss * pt.FxRate) AS WinLoss, 
	       IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B') AS ShowType
		FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
		INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = ma.wAgentCodeIn
		INNER JOIN SUNERP.dbo.PitTranRoll ptr WITH(NOLOCK) ON ptr.PitTranRID = pt.RowID
		--INNER JOIN #sYearMonthList yml ON yml.wYearMth = ptr.PitYear + ptr.PitMonth
		INNER JOIN cteAllRollTran cart ON cart.wTranNo = pt.RollTranNo
		LEFT JOIN #TempTelebetTranAPlayBEX tttab ON tttab.AdmissionID = pt.AdmissionID
		WHERE LEFT(ma.wAccountType,1) = 'G'
				AND pt.RecStatus <>  'D'
				AND ptr.PitYear = @sCurYear AND  ptr.PitMonth = @sCurMonth

	)
	INSERT INTO #TempPitTranRoll
	(
	    AgentCodeIn,
	    PitTranRID,
	    PitYear,
	    PitMonth,
	    --RecType,
	    WinLoss,
		PlayType
	)
	SELECT pr.AgentCodeIn, pr.RowID, pr.PitYear, pr.PitMonth, --ptc.RecType, 
			SUM(pr.WinLoss) AS WinLoss, 
	       pr.ShowType
	FROM ctePitTranRoll pr
	WHERE pr.RowNum = 1
	GROUP BY pr.AgentCodeIn, pr.RowID, pr.PitYear, pr.PitMonth, --ptc.RecType,
	     pr.ShowType;
	
	INSERT INTO #sAgentForeignTran(
		wAgentCodeIn,
		wCurrCode,
		wYearMth,
		wWinLossHKD
	)
	SELECT eftd.wAgentCodeIn,
		eftd.wCustCurrCode AS wCurrCode, --海外點用wCustCurrCode
		wYearMth = msp.wYear + msp.wMonth,
		wWinLossHKD = (eftd.wWinLoss * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide *eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv))
		FROM Rollsmary.dbo.eForeignTranDtl AS eftd
			INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = eftd.wAgentCodeIn
			INNER JOIN Rollsmary.dbo.mForeignGameSite AS mfgs ON eftd.wGameSite = mfgs.wGameSiteCode
			INNER JOIN Rollsmary.dbo.mSettlePeriod AS msp WITH (NOLOCK) ON msp.wCompNo = 95 AND eftd.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
			LEFT JOIN Rollsmary.dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
			LEFT JOIN Rollsmary.dbo.mCurrencyPeriod mcp2 ON mcp2.wCurrCode = 'HKD' AND mcp2.wToCurrCode = eftd.wCustCurrCode AND mcp2.wDate = eftd.wDate
		WHERE eftd.wStatusForeign NOT IN ('4', '9') and eftd.wGameSite in(205,203)
		      AND msp.wYear = @sCurYear AND msp.wMonth = @sCurMonth
			  AND LEFT(ma.wAccountType,1) = 'G'

	;WITH cteAgentList AS(
		SELECT tptc.AgentCodeIn AS wAgentCodeIn FROM #TempPitTranRoll tptc
        UNION ALL 
		SELECT aft.wAgentCodeIn FROM #sAgentForeignTran  aft
	)
	INSERT INTO #sAgentList (wAgentCodeIn) 
	 SELECT DISTINCT al.wAgentCodeIn FROM cteAgentList al
	--cteLastTwoMonthExistCapitalLessThan300000 AS( --在場次本金小於30萬的戶口
	--SELECT cal.AgentCodeIn,
	--	   yml.wYearMth
	--	FROM #sYearMonthList yml
	--	INNER JOIN cteAgentList cal ON 1 = 1
	--	LEFT JOIN #TempPitTranRoll tptc ON tptc.PitYear+tptc.PitMonth = yml.wYearMth AND cal.AgentCodeIn = tptc.AgentCodeIn AND tptc.RecType = 'CAPITAL'
	--	WHERE ISNULL(tptc.Amt,0) < 30 * @sBaseAmt
	--),cteLastTwoMonthEveryCapitalMoreThan300000 AS(--每次本金>=30萬
	--	SELECT cal.AgentCodeIn,
	--	       yml.wYearMth
	--	FROM   #sYearMonthList yml
	--	INNER JOIN cteAgentList cal ON 1 = 1
	--	INNER JOIN #TempPitTranRoll tptc ON tptc.PitYear+tptc.PitMonth = yml.wYearMth AND cal.AgentCodeIn = tptc.AgentCodeIn AND tptc.RecType = 'CAPITAL'
	--	LEFT  JOIN cteLastTwoMonthExistCapitalLessThan300000 lt ON lt.AgentCodeIn = cal.AgentCodeIn AND lt.wYearMth = yml.wYearMth
	--	WHERE lt.AgentCodeIn IS NULL
	--	GROUP BY cal.AgentCodeIn ,yml.wYearMth
	--),cteAgentCapitalMoreThan300000 AS (--連續兩個月每次本金>=30萬
	--   SELECT cal.AgentCodeIn,
	--          SUM(CASE WHEN yml.wMthCount = 0 THEN 1 
	--                   WHEN yml.wMthCount = 1 THEN 1 
	--				   ELSE 0 END) AS wMthCount_ThisMonth
	--   FROM  #sYearMonthList yml
	--   INNER JOIN cteAgentList cal ON 1 = 1
	--   INNER JOIN cteLastTwoMonthEveryCapitalMoreThan300000  mt ON mt.AgentCodeIn = cal.AgentCodeIn AND mt.wYearMth = yml.wYearMth 
	--   GROUP BY cal.AgentCodeIn
	--),
	 ;WITH cteCurMonthPlayTypeWinLoss AS(
		--本月上下數
		SELECT tptc.AgentCodeIn, 
			   SUM(IIF(tptc.PlayType = 'A' AND mc.wCompNo IS NOT NULL,  tptc.WinLoss, 0)) * -1 / @sBaseAmt AS CurMthWinLossAPlay10k, --當月下水(萬)(A數), 注意：有可能顯示負數，代表贏錢
			   SUM(IIF(tptc.PlayType = 'B' AND bct.wCompNo IS NOT NULL, tptc.WinLoss, 0)) * -1 /@sBaseAmt AS CurMthWinLossBPlay10k --當月下水(萬)(B數), 注意：有可能顯示負數，代表贏錢
		FROM #TempPitTranRoll tptc
		LEFT JOIN SUNERP.dbo.PitTran pt ON pt.RowID =tptc.PitTranRID
		LEFT JOIN #sBPlayCompList bct ON bct.wCompNo = pt.CompNo
		LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pt.CompNo AND mc.wStatus = 'A'
		--WHERE tptc.PitYear = @sCurYear AND
		--	  tptc.PitMonth = @sCurMonth
		GROUP BY tptc.AgentCodeIn
	), cteCurMonthWinLoss AS(
		--本月上下數
		SELECT cmt.AgentCodeIn,
		 ABS(ISNULL(cmt.CurMthWinLossAPlay10k,0)+ISNULL(cmt.CurMthWinLossBPlay10k,0)) AS WinLossAmt10k
		FROM cteCurMonthPlayTypeWinLoss cmt
		WHERE ISNULL(cmt.CurMthWinLossAPlay10k,0)+ISNULL(cmt.CurMthWinLossBPlay10k,0) > 0   --只查正数 代表输钱
	),cteForeignWinLoss AS(
	  SELECT ABS(SUM(aft.wWinLossHKD))/@sBaseAmt AS  CurMthWinLossFPlay10k, 
	         aft.wAgentCodeIn
	  FROM  #sAgentForeignTran aft
	  Group by aft.wAgentCodeIn
	  HAVING SUM(aft.wWinLossHKD) < 0  --只查下水
	),cteSpecialAccountType AS(
		SELECT al.wAgentCodeIn,
			   CASE --WHEN mt.AgentCodeIn IS NOT NULL AND (ISNULL(ccmw.WinLossAmt10k,0) >= 50 AND ISNULL(ccmw.WinLossAmt10k,0) < 100) THEN N'連續2個月入場本金30萬,當月下水達標'
				    WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 50 THEN N'當月下水達標'
					--WHEN mt.AgentCodeIn IS NOT NULL THEN N'連續2個月入場本金30萬'
					ELSE '/' END AS ConditionStr,--條件
			   CASE WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 2000 THEN 'G06' --王者
					WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 300 AND ISNULL(ccmw.WinLossAmt10k,0) < 2000 THEN 'G05' --星級+
					WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 200 AND ISNULL(ccmw.WinLossAmt10k,0) < 300 THEN 'G04' --星級
					WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 100 AND ISNULL(ccmw.WinLossAmt10k,0) < 200 THEN 'G03' --明星+
					WHEN (ISNULL(ccmw.WinLossAmt10k,0) >= 50 AND ISNULL(ccmw.WinLossAmt10k,0) < 100) THEN 'G02' --OR mt.AgentCodeIn IS NOT NULL   --明星
					ELSE 'G01' END AS SpecialAccountType--新星
		FROM #sAgentList al
		LEFT JOIN cteCurMonthWinLoss ccmw ON ccmw.AgentCodeIn = al.wAgentCodeIn
	)
	INSERT INTO @sRtn
	(
	    AgentCodeIn,
	    AgentCode_Old,
	    AgentCName,
	    AccountTypeName,
	    SpecialAccountTypeName,
	    ConditionStr,
	    CurMthWinLossAPlay10k,
	    CurMthWinLossBPlay10k,
	    CurMthWinLossFPlay10k,
	    MDFollowerGroup,
		MDFollower
	)
	SELECT atl.wAgentCodeIn,
		   ma.wAgentCode_Old AS AgentCode_Old,
		   ma.wCName AS AgentCName,
		   CASE WHEN CHARINDEX('-',mlu.wTitle) = 0 THEN '' ELSE RIGHT(mlu.wTitle, LEN(mlu.wTitle) - CHARINDEX('-',mlu.wTitle)) END AS AccountTypeName,
		   CASE WHEN CHARINDEX('-',mlus.wTitle) = 0 THEN '' ELSE RIGHT(mlus.wTitle, LEN(mlus.wTitle) - CHARINDEX('-',mlus.wTitle)) END AS SpecialAccountTypeName,
		   caat.ConditionStr,
		   ISNULL(ccmptw.CurMthWinLossAPlay10k,0),
		   ISNULL(ccmptw.CurMthWinLossBPlay10k,0),
		   ISNULL(cfw.CurMthWinLossFPlay10k ,0),
		   N'',
		   N''
		   
	FROM #sAgentList atl
	INNER JOIN cteSpecialAccountType caat ON caat.wAgentCodeIn = atl.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = atl.wAgentCodeIn
	LEFT JOIN cteCurMonthPlayTypeWinLoss ccmptw ON ccmptw.AgentCodeIn = atl.wAgentCodeIn
	LEFT JOIN cteForeignWinLoss cfw ON cfw.wAgentCodeIn = atl.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
	LEFT JOIN RollsMary.dbo.mLookUp mlus ON mlus.wType = 'AGENT_ACCT_TYPE' AND mlus.wCode = caat.SpecialAccountType
	WHERE ma.wAccountType < caat.SpecialAccountType AND--如果現時會籍身份, 高過和等於特批會籍身份, 便不需要在報表來出現
		  (caat.SpecialAccountType = @pSpecialAccountType OR ISNULL(@pSpecialAccountType,'') = '')  AND 
		  (atl.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')

	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers etm WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers vtm WITH (NOLOCK)
	),cteMDFollow AS(
		SELECT sr.AgentCodeIn,mt.wName AS wMDFollowerGroup ,mu.wCName AS wMDFollower
		FROM @sRtn sr
		INNER JOIN RollsMary.dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wAgentCodeIn = sr.AgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN cteAllTeamMembers etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.wCode = mu.wDept
		WHERE maf.wStatus = 'A'    AND
			  mafd.wStatus = 'A'   AND		
			  mu.wDept = 'DEVELOP' AND
			  maf.wYearMth = ''    AND
			  mafd.wYearMth = ''
	)
	UPDATE sr
	SET sr.MDFollowerGroup = cmfs.wMDFollowerGroup,
	    sr.MDFollower = cmfs.wMDFollower
	FROM @sRtn sr
	OUTER APPLY (SELECT TOP 1 * FROM  cteMDFollow cmf WHERE cmf.AgentCodeIn = sr.AgentCodeIn ) AS  cmfs

	SELECT *
	FROM @sRtn

	IF OBJECT_ID('tempdb..#TempTelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #TempTelebetTranAPlayBEX
	IF OBJECT_ID('tempdb..#TempPitTranRoll') IS NOT NULL
		DROP TABLE #TempPitTranRoll;
	IF OBJECT_ID('tempdb..#sYearMonthList') IS NOT NULL
		DROP TABLE #sYearMonthList;
	IF OBJECT_ID('tempdb..#sBPlayCompList') IS NOT NULL
		DROP TABLE #sBPlayCompList;
	IF OBJECT_ID('tempdb..#sAgentForeignTran') IS NOT NULL
		DROP TABLE #sAgentForeignTran;
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList;

END
