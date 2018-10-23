CREATE  PROCEDURE [spq].[GetRptMDBusinessInfo]
(
/*
	版面:	MD殺數報表
	Remark:	
	exec  [spq].[GetRptMDBusinessInfo] 'N',''
*/
	@pIsCurMarketRate  VARCHAR(1),
	@pLineGrp			NVARCHAR(10)		--20170517 R#30577 加上wLineGrp處理
)

-----------------------------------------------
AS
BEGIN
	SET NOCOUNT ON
	--DECLARE @Result Table(
	--	wReportType int,
	--	wAgentCodeIn VARCHAR(14),
	--	wMDAdjust decimal(18, 4),
	--	wAgentCode_Display NVARCHAR(50),
	--	wAgentCode NVARCHAR(50),
	--	wAgentCode_Old NVARCHAR(50),
	--	wCName NVARCHAR(50),
	--	wProvince NVARCHAR(50),
	--	wCreateDate NVARCHAR(10),
	--	wMarketLevelType VARCHAR(10),
	--	wAgentType VARCHAR(10),
	--	wFirstCreditDate VARCHAR(10),
	--	wFinalCreditDate VARCHAR(10),
	--	wFinalInDays INT,
	--	wCredit_SUM DECIMAL(18, 4),
	--	wCapitalAmt DECIMAL(18, 4),
	--	wMthInterestAmt DECIMAL(18, 4),
	--	wMDTeam NVARCHAR(30),
	--	wMDAssist NVARCHAR(30),
	--	wCurMTHRollingRate DECIMAL(18, 4)
	--)
	--SELECT * FROM @Result
		

-------------------------------------------------
	CREATE TABLE #sTmpAgentList (
		wAgentCodeIn VARCHAR(14),
		wReportType int
	)

	CREATE TABLE #sTmpAgentFinalInDateList (
		wAgentCodeIn VARCHAR(14),
		wFinalCreditDate VARCHAR(10)
		)

	CREATE TABLE #stmpAgentType(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)

	CREATE TABLE #sTmpAgentInDateInfo (
			wAgentCodeIn VARCHAR(14),
			wFirstCreditDate VARCHAR(10),
			wFinalCreditDate VARCHAR(10),
			wFinalInDays INT
		)

	CREATE TABLE #sTmpTeamInfo(
			wAgentCodeIn VARCHAR(14),
			wMDTeam NVARCHAR(30),
			wMDAssist NVARCHAR(30)
		)

--------------------------------------------------------------
--Get Agent Type Result
	INSERT INTO #stmpAgentType
	EXEC [spq].[GetAgentTypeRatioV2] '','','',0	

--Get Agent List
	INSERT INTO #sTmpAgentList (wAgentCodeIn, wReportType)
	SELECT DISTINCT ag.wAgentCodeIn, 0
	FROM mAgent ag
	INNER JOIN mAgentBal ab
	ON ag.wAgentCodeIn = ab.wAgentCodeIn
	WHERE (ab.wCapitalAmt > 0 or ab.wForeignCapitalAmt > 0)
	AND ag.wType ='AGENT' AND ag.wStatus = 'A'
	
	INSERT INTO #sTmpAgentList (wAgentCodeIn, wReportType)
	SELECT DISTINCT ag.wAgentCodeIn, 
		CASE WHEN tat.wAgentType = 'AGENT' THEN 1
		ELSE 2
		END 
	FROM mAgent ag
	INNER JOIN #stmpAgentType tat
	ON ag.wAgentCodeIn = tat.wAgentCodeIn
	WHERE ag.wType ='AGENT' AND ag.wStatus = 'A'
	AND ag.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sTmpAgentList al)

--Get Team Info
	INSERT INTO #sTmpTeamInfo
	Select af.wAgentCodeIn, MIN(T.wName), MIN(U.wCName)
	FROM mAgentFollow af
	INNER JOIN mAgentFollowDtl afd
	ON af.RowID = AFD.wAgentFollowRid
	AND AFD.wYearMth = ''
	INNER JOIN mTeam t
	ON t.RowID = af.wTeamRid
	AND t.wYearMth = ''
	INNER JOIN mUsr u
	ON u.RowID = AFD.wUsrRid
	INNER JOIN #sTmpAgentList al
	ON al.wAgentCodeIn = af.wAgentCodeIn
	WHERE af.wYearMth = '' AND af.wStatus = 'A' 
	GROUP BY af.wAgentCodeIn

--Get Agent In Date Info
	--Get 首次批額日期
	INSERT INTO #sTmpAgentInDateInfo (wAgentCodeIn, wFirstCreditDate)
	SELECT al.wAgentCodeIn, CONVERT(VARCHAR(10), MIN(wCurDateTime), 103) AS FirstCreditDate
	FROM eCreditTran ct
	INNER JOIN #sTmpAgentList al
	ON ct.wAgentCodeIn = al.wAgentCodeIn
	GROUP BY al.wAgentCodeIn

	--Get 最後進場日期
	INSERT INTO #sTmpAgentFinalInDateList
	SELECT al.wAgentCodeIn, MAX(wDate) AS wDate FROM eOperateTranDtl od 
	INNER JOIN #sTmpAgentList al
	ON al.wAgentCodeIn = od.wAgentCodeIn
	GROUP BY al.wAgentCodeIn

	INSERT INTO #sTmpAgentFinalInDateList
	SELECT al.wAgentCodeIn, MAX(wDate) AS wDate FROM eForeignTranDtl fd 
	INNER JOIN #sTmpAgentList al
	ON al.wAgentCodeIn = fd.wAgentCodeIn
	GROUP BY al.wAgentCodeIn

	INSERT INTO #sTmpAgentFinalInDateList
	SELECT al.wAgentCodeIn, MAX(wDate) AS wDate FROM eRolltranDtl rd 
	INNER JOIN #sTmpAgentList al
	ON al.wAgentCodeIn = rd.wAgentCodeIn
	GROUP BY al.wAgentCodeIn

	UPDATE #sTmpAgentInDateInfo SET wFinalCreditDate = CONVERT(VARCHAR(10), fd.FinalDate, 103),
		wFinalInDays = DATEDIFF ( DAY , fd.FinalDate , GETDATE())    
	FROM
	#sTmpAgentInDateInfo idi
	LEFT JOIN
	(	
		SELECT fd.wAgentCodeIn, MAX(fd.wFinalCreditDate) AS FinalDate
		FROM #sTmpAgentFinalInDateList fd
		GROUP By wAgentCodeIn
	) AS fd
	ON fd.wAgentCodeIn = idi.wAgentCodeIn

-------------------------------------------------------------
	SELECT al.wReportType, al.wAgentCodeIn, 
		   ISNULL(ae.wMDAdjust, 0) AS wMDAdjust, ag.wAgentCode_Display, ag.wAgentCode, ag.wAgentCode_Old, ag.wCName,
		   ISNULL(LU.wTitle, '') AS wProvince, CONVERT(VARCHAR(10), ag.wCreateDate, 103) AS wCreateDate, 
		   Case When ISNULL(ae.wMarketLevelType, '') = 'STAR' THEN '-'
		   ELSE '-'END AS wMarketLevelType,
		   Case When agt.wAgentType = 'AGENT' THEN N'代理'
		   ELSE N'玩家' END AS wAgentType, 
		   ISNULL(idi.wFirstCreditDate, '') AS wFirstCreditDate, ISNULL(idi.wFinalCreditDate, '') AS wFinalCreditDate,
		   ISNULL(idi.wFinalInDays, 0) AS wFinalInDays, 
		   (ISNULL(ac.wCreditAmt, 0) + ISNULL(ac.wCreditCapitalAmt, 0) 
				+ ISNULL(ac.wCashLoanAmt, 0) + ISNULL(ac.wMasterCasinoCreditAmt, 0)) AS wCredit_Sum,
		   ISNULL(ac.wCapitalAmt, 0) AS wCapitalAmt , ISNULL(ac.wMthInterestAmt, 0) AS wMthInterestAmt,
		   ISNULL(ti.wMDTeam,'') AS wMDTeam, ISNULL(ti.wMDAssist, '') AS wMDAssist,
			0 AS wRollingRateCurMTH
	FROM mAgent ag
	INNER JOIN #sTmpAgentList al
	ON ag.wAgentCodeIn = al.wAgentCodeIn
	INNER JOIN #stmpAgentType agt
	ON ag.wAgentCodeIn = agt.wAgentCodeIn
	LEFT JOIN mAgentExt ae
	ON al.wAgentCodeIn = ae.wAgentCodeIn
	LEFT JOIN mLookUp lu
	ON ag.wProvince = lu.wCode and lu.wType = 'ACCT_PROVI'
	LEFT JOIN #sTmpAgentInDateInfo idi
	ON idi.wAgentCodeIn = al.wAgentCodeIn
	LEFT JOIN #sTmpTeamInfo ti
	ON ti.wAgentCodeIn = al.wAgentCodeIn
	LEFT JOIN mAgentCredit ac
	ON ac.wAgentCodeIn = al.wAgentCodeIn AND ac.wType = 'LIVE'
	--WHERE ISNULL(ti.wSubMDTeam,'') <>''
	WHERE @pLineGrp = '' OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp	--20170517 R#30577 加上wLineGrp處理

------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
				DROP TABLE #sTmpAgentList
	IF OBJECT_ID('tempdb..#sTmpAgentInDateInfo') IS NOT NULL
				DROP TABLE #sTmpAgentInDateInfo
	IF OBJECT_ID('tempdb..#sTmpAgentFinalInDateList') IS NOT NULL
				DROP TABLE #sTmpAgentFinalInDateList
	IF OBJECT_ID('tempdb..#stmpAgentType') IS NOT NULL
				DROP TABLE #stmpAgentType
	IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
				DROP TABLE #sTmpGrpLevelList
	IF OBJECT_ID('tempdb..#sTmpTeamInfo') IS NOT NULL
				DROP TABLE #sTmpTeamInfo
		

END