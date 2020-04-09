SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentAccTypeGInternalCond](
	/*版面:報表--MD報表->尊悅卡（內部條件）報表 
	  2019-11-18,OP#34955,Create SP
	  2020-02-05 OP#36675,轉碼排除 program下水(eRollTran.wProgramCentreRID 不為空)

	  EXEC spq.GetRptAgentAccTypeGInternalCond '',''
	*/
	@pAgentCodeIn VARCHAR(14) ,
	@pSpecialAccountType VARCHAR(10)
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
			@sBaseAmt NUMERIC(18,4) = 10000

	DECLARE @sRtn TABLE(
		AgentCodeIn VARCHAR(14) NOT NULL, --戶口ID
		AgentCode_Old NVARCHAR(20), --戶口編號
		AgentCName NVARCHAR(50), --戶口名稱
		AccountTypeName NVARCHAR(50) NOT NULL, --(現時)會籍身份
		SpecialAccountTypeName NVARCHAR(50) NOT NULL, --（特批）會籍身份
		ConditionStr NVARCHAR(50) NOT NULL, --條件
		CurMthWinLossAPlay10k NUMERIC(18,4) NOT NULL, --當月下水(萬)A數
		CurMthWinLossBPlay10k NUMERIC(18,4) NOT NULL, --當月下水(萬)B數
		MDFollowStr NVARCHAR(200) --MD跟進同事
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

	CREATE TABLE #TempPitTranCapital(
		AgentCodeIn VARCHAR(14),
		PitTranRID BIGINT,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
		RecType VARCHAR(10),
		Amt NUMERIC(18,4),
		PlayType VARCHAR(1)
	)

	DECLARE @sYearMonthList TABLE(
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2)
	)

	SELECT @sCurYear = msp.wYear, @sCurMonth = msp.wMonth
	FROM RollsMary.dbo.mSettlePeriod msp
	WHERE msp.wCompNo = @sMainCompNo AND
		  @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF CONVERT(int,@sCurMonth) = 1
	BEGIN 
		SELECT @sLastYear = CONVERT(VARCHAR(4), CONVERT(int,@sCurYear) - 1);
		SELECT @sLastMonth =  '12'
	END
	ELSE
	BEGIN
		SELECT @sLastYear = @sCurYear;
    	SELECT @sLastMonth = RIGHT('0'+CONVERT(VARCHAR, CONVERT(int,@sCurMonth) - 1),2) ;
	END

	INSERT INTO @sYearMonthList
	(
	    PitYear,
	    PitMonth
	)
	VALUES(@sLastYear,@sLastMonth),
		  (@sCurYear,@sCurMonth)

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

	EXEC RollsMary.spq.GetUseArch @pTable = 'eRollTran',   -- varchar(50)
		                    @pDateTime = @sNow,	 -- varchar(20)
							@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y' AND wProgramCentreRID IS NULL
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType FROM RollsMary.dbo.eRollTran WITH (nolock) WHERE wProgramCentreRID IS NULL  --2020-02-05 OP#36675,轉碼排除 program下水(wProgramCentreRID 不為空)
	)
	INSERT INTO #TempPitTranCapital
	(
	    AgentCodeIn,
	    PitTranRID,
	    PitYear,
	    PitMonth,
	    RecType,
	    Amt,
		PlayType
	)
	SELECT pt.AgentCodeIn, pt.RowID, ptc.PitYear, ptc.PitMonth, ptc.RecType, SUM(ptc.Amt) AS Amt, 
	       IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.PitTran pt WITH(NOLOCK) ON pt.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN SUNERP.dbo.PitTranCapital ptc WITH(NOLOCK) ON ptc.PitTranRID = pt.RowID
	INNER JOIN @sYearMonthList yml ON yml.PitYear = ptc.PitYear AND yml.PitMonth =  ptc.PitMonth
	INNER JOIN cteAllRollTran cart ON cart.wTranNo = pt.RollTranNo
	LEFT JOIN #TempTelebetTranAPlayBEX tttab ON tttab.AdmissionID = pt.AdmissionID
	WHERE LEFT(ma.wAccountType,1) = 'G' AND
		  ptc.RecStatus = 'A' AND
		  (pt.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	GROUP BY pt.AgentCodeIn, pt.RowID, ptc.PitYear, ptc.PitMonth, ptc.RecType,IIF(cart.wShowType IN( '', 'BX', 'E' ) OR (cart.wShowType = 'BE' AND tttab.AdmissionID IS NOT NULL),'A','B')

	;WITH cteAgentList AS(
		SELECT tptc.AgentCodeIn
		FROM #TempPitTranCapital tptc
		GROUP BY tptc.AgentCodeIn
	),cteLastTwoMonthExistCapitalLessThan300000 AS( --連續兩個月存在場次本金小於30萬的戶口
		SELECT cal.AgentCodeIn
		FROM @sYearMonthList yml
		INNER JOIN cteAgentList cal ON 1 = 1
		LEFT JOIN #TempPitTranCapital tptc ON tptc.AgentCodeIn = cal.AgentCodeIn AND tptc.PitYear = yml.PitYear AND tptc.PitMonth = yml.PitMonth AND tptc.RecType = 'CAPITAL'
		WHERE ISNULL(tptc.Amt,0) < 30 * @sBaseAmt
		GROUP BY cal.AgentCodeIn
	),cteLastTwoMonthEveryCapitalMoreThan300000 AS(--連續兩個月每次本金>=30萬
		SELECT cal.AgentCodeIn
		FROM cteAgentList cal
		LEFT JOIN cteLastTwoMonthExistCapitalLessThan300000 lt ON lt.AgentCodeIn = cal.AgentCodeIn
		WHERE lt.AgentCodeIn IS NULL
		GROUP BY cal.AgentCodeIn
	),cteCurMonthWinLoss AS(
		--本月上下數
		SELECT tptc.AgentCodeIn, ABS(SUM(IIF(tptc.RecType = 'LEAVE',1,-1) * tptc.Amt)) / @sBaseAmt AS WinLossAmt10k
		FROM #TempPitTranCapital tptc
		WHERE tptc.PitYear = @sCurYear AND
			  tptc.PitMonth = @sCurMonth
		GROUP BY tptc.AgentCodeIn
		HAVING SUM(IIF(tptc.RecType = 'LEAVE',1,-1) * tptc.Amt) < 0 --只拿輸錢的
	),cteCurMonthPlayTypeWinLoss AS(
		--本月上下數
		SELECT tptc.AgentCodeIn, 
			   SUM(IIF(tptc.PlayType = 'A',IIF(tptc.RecType = 'LEAVE',1,-1) * tptc.Amt,0)) * -1 / @sBaseAmt AS CurMthWinLossAPlay10k, --當月下水(萬)(A數), 注意：有可能顯示負數，代表贏錢
			   SUM(IIF(tptc.PlayType = 'B',IIF(tptc.RecType = 'LEAVE',1,-1) * tptc.Amt,0)) * -1 /@sBaseAmt AS CurMthWinLossBPlay10k --當月下水(萬)(B數), 注意：有可能顯示負數，代表贏錢
		FROM #TempPitTranCapital tptc
		WHERE tptc.PitYear = @sCurYear AND
			  tptc.PitMonth = @sCurMonth
		GROUP BY tptc.AgentCodeIn
	),cteSpecialAccountType AS(
		SELECT cal.AgentCodeIn,
			   CASE WHEN mt.AgentCodeIn IS NOT NULL AND (ISNULL(ccmw.WinLossAmt10k,0) >= 50 AND ISNULL(ccmw.WinLossAmt10k,0) < 100) THEN N'連續2個月入場本金30萬,當月下水達標'
				    WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 50 THEN N'當月下水達標'
					WHEN mt.AgentCodeIn IS NOT NULL THEN N'連續2個月入場本金30萬'
					ELSE '/' END AS ConditionStr,--條件
			   CASE WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 2000 THEN 'G06' --王者
					WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 300 AND ISNULL(ccmw.WinLossAmt10k,0) < 2000 THEN 'G05' --星級+
					WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 200 AND ISNULL(ccmw.WinLossAmt10k,0) < 300 THEN 'G04' --星級
					WHEN ISNULL(ccmw.WinLossAmt10k,0) >= 100 AND ISNULL(ccmw.WinLossAmt10k,0) < 200 THEN 'G03' --明星+
					WHEN mt.AgentCodeIn IS NOT NULL OR (ISNULL(ccmw.WinLossAmt10k,0) >= 50 AND ISNULL(ccmw.WinLossAmt10k,0) < 100) THEN 'G02' --明星
					ELSE 'G01' END AS SpecialAccountType--新星
		FROM cteAgentList cal
		LEFT JOIN cteLastTwoMonthEveryCapitalMoreThan300000 mt ON mt.AgentCodeIn = cal.AgentCodeIn
		LEFT JOIN cteCurMonthWinLoss ccmw ON ccmw.AgentCodeIn = cal.AgentCodeIn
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
	    MDFollowStr
	)
	SELECT caat.AgentCodeIn,
		   ma.wAgentCode_Old AS AgentCode_Old,
		   ma.wCName AS AgentCName,
		   CASE WHEN CHARINDEX('-',mlu.wTitle) = 0 THEN '' ELSE RIGHT(mlu.wTitle, LEN(mlu.wTitle) - CHARINDEX('-',mlu.wTitle)) END AS AccountTypeName,
		   CASE WHEN CHARINDEX('-',mlus.wTitle) = 0 THEN '' ELSE RIGHT(mlus.wTitle, LEN(mlus.wTitle) - CHARINDEX('-',mlus.wTitle)) END AS SpecialAccountTypeName,
		   caat.ConditionStr,
		   ISNULL(ccmptw.CurMthWinLossAPlay10k,0),
		   ISNULL(ccmptw.CurMthWinLossBPlay10k,0),
		   N''
	FROM cteSpecialAccountType caat
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = caat.AgentCodeIn
	LEFT JOIN cteCurMonthPlayTypeWinLoss ccmptw ON ccmptw.AgentCodeIn = caat.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
	LEFT JOIN RollsMary.dbo.mLookUp mlus ON mlus.wType = 'AGENT_ACCT_TYPE' AND mlus.wCode = caat.SpecialAccountType
	WHERE ma.wAccountType < caat.SpecialAccountType AND--如果現時會籍身份, 高過和等於特批會籍身份, 便不需要在報表來出現
		  (caat.SpecialAccountType = @pSpecialAccountType OR ISNULL(@pSpecialAccountType,'') = '')

	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers etm WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers vtm WITH (NOLOCK)
	),cteMDFollow AS(
		SELECT ROW_NUMBER() OVER(PARTITION BY sr.AgentCodeIn ORDER BY mt.wName,mu.wCName) AS RowNum,sr.AgentCodeIn,CONCAT(mt.wName,' - ',mu.wCName) AS MDFollowStr
		FROM @sRtn sr
		INNER JOIN RollsMary.dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wAgentCodeIn = sr.AgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN cteAllTeamMembers etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.wCode = mu.wDept
		WHERE maf.wStatus = 'A' AND
			  mafd.wStatus = 'A'  AND		
			  mu.wDept = 'DEVELOP' AND
			  maf.wYearMth = '' AND
			  mafd.wYearMth = ''
	),cteMDFollowStr AS(
		SELECT cmf.AgentCodeIn,STRING_AGG(cmf.MDFollowStr,',') AS MDFollowStr
		FROM cteMDFollow cmf
		GROUP BY cmf.AgentCodeIn
	)
	UPDATE sr
	SET sr.MDFollowStr = cmfs.MDFollowStr
	FROM @sRtn sr
	INNER JOIN cteMDFollowStr cmfs ON cmfs.AgentCodeIn = sr.AgentCodeIn

	SELECT *
	FROM @sRtn

	IF OBJECT_ID('tempdb..#TempTelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #TempTelebetTranAPlayBEX
	IF OBJECT_ID('tempdb..#TempPitTranCapital') IS NOT NULL
		DROP TABLE #TempPitTranCapital;
END
GO
