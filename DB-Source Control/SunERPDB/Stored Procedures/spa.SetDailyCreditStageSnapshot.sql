SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDailyCreditStageSnapshot]
	@pRecDate		DATE = NULL,
	@pAgentCodeIn	VARCHAR(14) = '',
	@pTryRun		VARCHAR(1) = 'Y'
AS
BEGIN	
	SET NOCOUNT ON;

	/*
		OP#38563, 信貸系統狀態分類
		OP#39295, 信貸系統狀態分類優化 (分有方案(玩家/代理/股東)過期(30/60/100)天)
		狀態分類/追蹤: 要符合100% 
		*** 現金借貸 獨立的

		1. 壞賬：黑名單標籤 (睇戶口)
		2. 訴訟：訴訟情況+開始訴訟日期 (睇2邊)	 
		3. 資產借貸：資產情況+資產處置日期+資產處置戶口標籤  (同時) (睇信貸only)
		4. 連續60天冇回款：戶口欠M最長天期60天或以上+戶口60天以上無現碼回M (睇2邊)
		5. 老闆約見不達標：戶口對上通報群組屬老闆約見後方案不達標群且不屬以上情況戶口 (睇信貸only)
		6. 沒有方案：不屬第5點且方案管理內無方案 (睇2邊)
		7. 分期付款：方案管理內有方案且有回款期數及每期回款金額 (睇2邊)
		8. 一般過期有方案：方案管理內有方案 (睇2邊)
			8.1 有方案 股東過期100天
			8.2 有方案 股東過期60天
			8.3 有方案 股東過期30天
			
			8.4 有方案 代理過期100天
			8.5 有方案 代理過期60天
			8.6 有方案 代理過期30天
			
			8.7 有方案 玩家過期100天
			8.8 有方案 玩家過期60天
			8.9 有方案 玩家過期30天

		現金借貸：戶口存在個人借貸單 (睇戶口, 信貸先有)
		CREDITCONTROL/CASHLOAN
	*/

	DECLARE
		@sNow				DATETIME2(7)	= dbo.fnUTC8Now(),
		@sRecDate			DATE			= @pRecDate,
		@sAgentCodeIn		VARCHAR(14)		= @pAgentCodeIn,
		@sBeginTranCount	INT				= 0,
		@sJson				NVARCHAR(MAX)	= ''

	IF @sRecDate IS NULL
	BEGIN
		SET @sRecDate = @sNow
	END

	IF (SELECT COUNT(*) FROM dbo.CreditStageSnapshot css WHERE css.RecDate = @sRecDate) > 0
	BEGIN
		RETURN;
	END

	CREATE TABLE #sCreditStageList (
		AgentCodeIn		VARCHAR(14), 
		RefNo			VARCHAR(15),
		RecType			VARCHAR(15), 
		StageCode		VARCHAR(50)
	)

	CREATE TABLE #sContactList (
		AgentCodeIn			VARCHAR(14), 
		RefNo				VARCHAR(15),
		RecType				VARCHAR(15),
		HaveSolution		VARCHAR(1),
		SolReturnType		VARCHAR(15),
		SolutionStartDate	DATE
	)

	CREATE TABLE #sAgentIOUList (
		AgentCodeIn		VARCHAR(14),
		RefNo			VARCHAR(15),
		DayPassed		INT,
		LastSettleDate	DATETIME2(7),
		MType			VARCHAR(5),
		AgentType		VARCHAR(20)
	)

	CREATE TABLE #sAgentList (
		AgentCodeIn		VARCHAR(14),
		CashLoanCount	INT
	)

	CREATE TABLE #sNoticeList (
		AgentCodeIn			VARCHAR(14), 
		NoticeDate			DATE,
		NoticeTitle			VARCHAR(30)
	)

	DECLARE @ShowType TABLE (
		RecType			VARCHAR(15)
	)

	INSERT INTO @ShowType ( RecType	) 
	VALUES 
	('CREDITCONTROL'), ('CASHLOAN')

	;WITH cteTmpIOU AS (
		SELECT 
			mai.wAgentCodeIn,
			mai.wRefNo,
			MAX(CASE WHEN mai.wMType IN ('Y','F')
				THEN  
					DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime,mai.wCurDateTime), @sNow) - ISNULL(mai.wCreditDay, 0) + 1
				ELSE
					DATEDIFF(DAY, mai.wCurDateTime, @sNow) - ISNULL(mai.wCreditDay, 0) + 1
				END) AS wDayPassed,
			CASE WHEN mai.wMType = 'CH' THEN mai.wMType ELSE 'IOU' END AS wMType
		FROM RollsMary.dbo.mAgentIOU mai WITH (NOLOCK)
		WHERE 
			mai.wOutstandingHKD > 0
			AND mai.wCheckOutDateTime IS NOT NULL
			AND (@sAgentCodeIn = '' OR @sAgentCodeIn = mai.wAgentCodeIn)
		GROUP BY 
			mai.wAgentCodeIn,
			mai.wRefNo,
            mai.wMType
	),
	cteTmpReturnDate AS (
		SELECT 
			eit.wAgentCodeIn,
			MAX(eit.wCurDateTime) AS wLastSettleDate
		FROM RollsMary.dbo.eIOUTran eit WITH (NOLOCK)
		INNER JOIN cteTmpIOU cti
			ON cti.wAgentCodeIn = eit.wAgentCodeIn
		WHERE 
			RIGHT(eit.wTranType, 1) = 'R'
			AND eit.wReturnType = 'C'
		GROUP BY eit.wAgentCodeIn

		UNION ALL
    
		SELECT 
			esit.wAgentCodeIn,
			MAX(esit.wCurDateTime) AS wLastSettleDate
		FROM RollsMary.dbo.eSpecialIOUTran esit WITH (NOLOCK)
		INNER JOIN cteTmpIOU cti
			ON cti.wAgentCodeIn = esit.wAgentCodeIn
		WHERE 
			RIGHT(esit.wTranType, 1) = 'R'
			AND esit.wReturnType = 'C'
		GROUP BY esit.wAgentCodeIn
	)
	INSERT INTO #sAgentIOUList
	(
	    AgentCodeIn,
	    RefNo,
	    DayPassed,
	    LastSettleDate,
	    MType,
		AgentType
	)
	SELECT 
		cti.wAgentCodeIn,
		cti.wRefNo,
        MAX(cti.wDayPassed),
		MAX(ctr.wLastSettleDate),
        cti.wMType,
		ma.wAgentType
	FROM cteTmpIOU cti
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = cti.wAgentCodeIn
	LEFT JOIN cteTmpReturnDate ctr
		ON ctr.wAgentCodeIn = cti.wAgentCodeIn
	GROUP BY 
		cti.wAgentCodeIn,
		cti.wRefNo,
        cti.wMType,
		ma.wAgentType

	-- update返股東
	;WITH cteShareAgent AS (
		SELECT 
			sail.AgentCodeIn,
			'SHARE' AS AgentType
		FROM #sAgentIOUList sail
		INNER JOIN Rollsmary.dbo.mAgentBal mab
			ON sail.AgentCodeIn = mab.wAgentCodeIn
		WHERE 
			(mab.wCapitalAmt + mab.wForeignCapitalAmt) > 0
	)
	UPDATE sail
	SET sail.AgentType = csa.AgentType
	FROM #sAgentIOUList sail
	INNER JOIN cteShareAgent csa
		ON csa.AgentCodeIn = sail.AgentCodeIn



	INSERT INTO #sAgentList
	(
	    AgentCodeIn,
		CashLoanCount
	)
	SELECT 
		sail.AgentCodeIn,
		SUM(CASE WHEN sail.MType = 'CH' THEN 1 ELSE 0 END)
	FROM #sAgentIOUList sail
	GROUP BY sail.AgentCodeIn

	-- 壞賬
	;WITH cteBadDebtList AS (
		SELECT 
			sal.AgentCodeIn
		FROM #sAgentList sal
		INNER JOIN dbo.AgentLabelSnapshot als
			ON als.AgentCodeIn = sal.AgentCodeIn
		WHERE als.LabelCode = 'BADDEBT'
	)
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	-- 1. 壞賬：黑名單標籤 (睇戶口)
	SELECT 
		sal.AgentCodeIn,
		'',
		st.RecType,
		'BADDEBT'
	FROM cteBadDebtList sal, @ShowType st


	-- 訴訟
	;WITH cteLitigateList AS (
		SELECT 
			DISTINCT
			sal.AgentCodeIn,
			'' AS RefNo,
			'CREDITCONTROL' AS RecType
		FROM #sAgentList sal
		INNER JOIN dbo.CreditControlLitigate ccl
			ON ccl.AgentCodeIn = sal.AgentCodeIn
		LEFT JOIN #sCreditStageList scsl
			ON scsl.AgentCodeIn = sal.AgentCodeIn
			AND scsl.RecType = 'CREDITCONTROL'
		WHERE 
			scsl.AgentCodeIn IS NULL

		UNION ALL 

		SELECT 
			DISTINCT
			sail.AgentCodeIn,
			sail.RefNo,
			'CASHLOAN' AS RecType
		FROM #sAgentIOUList sail		
		INNER JOIN dbo.CashLoanLitigate cll
			ON cll.RefNo = sail.RefNo
		LEFT JOIN #sCreditStageList scsl
			ON scsl.AgentCodeIn = sail.AgentCodeIn
			AND scsl.RecType = 'CASHLOAN'
		WHERE 
			scsl.AgentCodeIn IS NULL
	)
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	-- 2. 訴訟：訴訟情況+開始訴訟日期 (睇2邊)
	SELECT 
		stcsl.AgentCodeIn,
		stcsl.RefNo,
        stcsl.RecType,
		'LITIGATE'
	FROM cteLitigateList stcsl


	-- 資產借貸
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	-- 3. 資產借貸：資產情況+資產處置日期+資產處置戶口標籤  (同時) (睇信貸only)
	SELECT 
		DISTINCT
		sal.AgentCodeIn,
		'',
		'CREDITCONTROL',
		'ASSETLOAN'
	FROM #sAgentList sal
	INNER JOIN dbo.CreditControlContact ccc
		ON ccc.AgentCodeIn = sal.AgentCodeIn
		AND ccc.RecStatus = 'A'
	INNER JOIN dbo.CreditControlContactLabel cccl
		ON ccc.RowID = cccl.ContactRID
		AND cccl.LabelCode = 'ASSETDISPOSALACC'
	INNER JOIN dbo.CreditControlContactDtl cccd
		ON cccd.ContactRID = ccc.RowID
		AND cccd.RecType = 'ASSET'
	LEFT JOIN #sCreditStageList scsl
		ON scsl.AgentCodeIn = sal.AgentCodeIn
		AND scsl.StageCode IN ('BADDEBT', 'LITIGATE')
		AND scsl.RecType = 'CREDITCONTROL'
	WHERE 
		scsl.AgentCodeIn IS NULL


	-- 連續60天冇回款
	;WITH cteReturnList AS (
		SELECT 
			sail.AgentCodeIn,
			'' AS RefNo,
			'CREDITCONTROL' AS RecType
		FROM #sAgentIOUList sail
		LEFT JOIN #sCreditStageList scsl
			ON scsl.AgentCodeIn = sail.AgentCodeIn
		WHERE 
			sail.MType = 'IOU'
			AND scsl.AgentCodeIn IS NULL
			AND sail.DayPassed >= 60
			AND (sail.LastSettleDate IS NULL OR DATEDIFF(DAY, sail.LastSettleDate, @sNow) >= 60)
		GROUP BY 
			sail.AgentCodeIn

		UNION ALL

		SELECT 
			sail.AgentCodeIn,
			sail.RefNo,
			'CASHLOAN' AS RecType
		FROM #sAgentIOUList sail
		LEFT JOIN #sCreditStageList scsl
			ON scsl.AgentCodeIn = sail.AgentCodeIn
		WHERE 
			sail.MType = 'CH'
			AND scsl.AgentCodeIn IS NULL
			AND sail.DayPassed >= 60
			AND (sail.LastSettleDate IS NULL OR DATEDIFF(DAY, sail.LastSettleDate, @sNow) >= 60)
		GROUP BY 
			sail.AgentCodeIn,
			sail.RefNo
	)
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	-- 4. 連續60天冇回款：戶口欠M最長天期60天或以上+戶口60天以上無現碼回M (睇2邊)
	SELECT 
		crl.AgentCodeIn,
		crl.RefNo,
		crl.RecType,
		'60NORETURN'
	FROM cteReturnList crl


	-- 拎Notice
	;WITH cteNoticeList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY ccn.AgentCodeIn ORDER BY ccn.UpdDT DESC) AS RowNum,
			ccn.AgentCodeIn,
			ccn.NoticeDate,
			ccn.NoticeTitle
		FROM #sAgentList sal
		INNER JOIN dbo.CreditControlNotice ccn
			ON ccn.AgentCodeIn = sal.AgentCodeIn
		LEFT JOIN #sCreditStageList scsl
			ON scsl.AgentCodeIn = sal.AgentCodeIn
		WHERE 
			scsl.AgentCodeIn IS NULL
			AND ccn.ApprovalStatus = 'A'
			AND ccn.SupervisorStatus = 'A'
	)
	INSERT INTO #sNoticeList
	(
	    AgentCodeIn,
	    NoticeDate,
	    NoticeTitle
	)
	SELECT 
        cnl.AgentCodeIn,
        cnl.NoticeDate,
        cnl.NoticeTitle
	FROM cteNoticeList cnl
	WHERE 
		cnl.RowNum = 1

	-- 拎信貸聯絡
	INSERT INTO #sContactList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    HaveSolution,
	    SolReturnType,
		SolutionStartDate
	)
	SELECT 
		sal.AgentCodeIn,
		'',
		'CREDITCONTROL',
		ISNULL(ccc.HaveSolution, 'N'),
		ISNULL(ccs.ReturnType, ''),
		ccs.StartDate
	FROM #sAgentList sal
	LEFT JOIN dbo.CreditControlContact ccc
		ON ccc.AgentCodeIn = sal.AgentCodeIn
		AND ccc.RecStatus = 'A'
	LEFT JOIN dbo.CreditControlSolution ccs
		ON ccs.RowID = ccc.SolutionRID
	LEFT JOIN #sCreditStageList scsl
		ON scsl.AgentCodeIn = sal.AgentCodeIn
		AND scsl.RecType = 'CREDITCONTROL'
	WHERE 
		scsl.AgentCodeIn IS NULL

	-- 拎現金M聯絡
	INSERT INTO #sContactList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    HaveSolution,
	    SolReturnType,
		SolutionStartDate
	)
	SELECT 
		sail.AgentCodeIn,
		sail.RefNo,
		'CASHLOAN',
		ISNULL(clc.HaveSolution, 'N'),
		ISNULL(cls.ReturnType, ''),
		cls.StartDate
	FROM #sAgentIOUList sail
	LEFT JOIN dbo.CashLoanContact clc
		ON clc.RefNo = sail.RefNo
		AND clc.RecStatus = 'A'
	LEFT JOIN dbo.CashLoanSolution cls
		ON cls.RowID = clc.SolutionRID
	LEFT JOIN #sCreditStageList scsl
		ON scsl.AgentCodeIn = sail.AgentCodeIn
		AND scsl.RecType = 'CASHLOAN'
		AND (scsl.RefNo = sail.RefNo OR scsl.RefNo = '')
	WHERE 
		scsl.AgentCodeIn IS NULL
		AND sail.MType = 'CH'

	-- 老闆約見不達標
	;WITH cteSolutionDateList AS (
		SELECT 
			scl.AgentCodeIn,
			MAX(scl.SolutionStartDate) AS SolutionStartDate
		FROM #sContactList scl
		WHERE scl.SolutionStartDate IS NOT NULL
		GROUP BY scl.AgentCodeIn
	),
	cteAgentList AS (
		SELECT 
			snl.AgentCodeIn			
		FROM #sNoticeList snl
		LEFT JOIN cteSolutionDateList csd
			ON csd.AgentCodeIn = snl.AgentCodeIn
		WHERE 
			snl.NoticeTitle IN ('PRESFAILACC', 'PRESAGGRAVATEFAILACC', 'CASHLOANFAILACC')
			AND snl.NoticeDate > ISNULL(SolutionStartDate, '1900-01-01')
	)
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	-- 5. 老闆約見不達標：戶口對上通報群組屬老闆約見後方案不達標群且不屬以上情況戶口 (睇信貸only)
	SELECT 
		cal.AgentCodeIn,
		'',
		st.RecType,
		'PRESFAIL'
	FROM cteAgentList cal, @ShowType st
	

	-- 沒有方案
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	-- 6. 沒有方案：不屬第5點且方案管理內無方案 (睇2邊)
	SELECT 
		scl.AgentCodeIn,
		scl.RefNo,
        scl.RecType,
        'NOSOLUTION' 
	FROM #sContactList scl
	LEFT JOIN #sCreditStageList scsl
		ON scsl.AgentCodeIn = scl.AgentCodeIn
		AND (scsl.RefNo = scl.RefNo OR scsl.RefNo = '') 
	WHERE 
		scl.HaveSolution = 'N'
		AND scsl.AgentCodeIn IS NULL

	-- 分期付款
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	-- 7. 分期付款：方案管理內有方案且有回款期數及每期回款金額 (睇2邊)
	SELECT 
		scl.AgentCodeIn,
		scl.RefNo,
        scl.RecType,
        'INSTALLMENT' 
	FROM #sContactList scl
	LEFT JOIN #sCreditStageList scsl
		ON scsl.AgentCodeIn = scl.AgentCodeIn
		AND (scsl.RefNo = scl.RefNo OR scsl.RefNo = '') 
	WHERE 
		scl.SolReturnType = 'INSTALLMENT'
		AND scsl.AgentCodeIn IS NULL

	-- 一般過期有方案
	-- 信貸
	;WITH cteAgentType AS (
		SELECT 
			sail.AgentCodeIn,
			'' AS RefNo,
			MAX(sail.DayPassed) AS DayPassed,        
			sail.AgentType 
		FROM #sAgentIOUList sail
		WHERE 
			sail.MType = 'IOU'
		GROUP BY 
			sail.AgentCodeIn,
			sail.AgentType

		UNION ALL

		SELECT 
			sail.AgentCodeIn,
			sail.RefNo,
			MAX(sail.DayPassed) AS DayPassed,        
			sail.AgentType 
		FROM #sAgentIOUList sail
		WHERE 
			sail.MType = 'CH'
		GROUP BY 
			sail.AgentCodeIn,
			sail.RefNo,
			sail.AgentType
	)
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	SELECT 
		scl.AgentCodeIn,
		scl.RefNo,
        scl.RecType,
        'NORMAL_' + 
		CASE WHEN cat.DayPassed >= 100 THEN '100_' ELSE CASE WHEN cat.DayPassed >= 60 THEN '60_' ELSE '30_' END END +
		cat.AgentType
	FROM #sContactList scl
	INNER JOIN cteAgentType cat
		ON cat.AgentCodeIn = scl.AgentCodeIn
		AND cat.RefNo = scl.RefNo
	LEFT JOIN #sCreditStageList scsl
		ON scsl.AgentCodeIn = scl.AgentCodeIn
		AND (scsl.RefNo = scl.RefNo OR scsl.RefNo = '') 
	WHERE 
		scl.SolReturnType = 'SINGLE'
		AND cat.DayPassed >= 30
		AND scsl.AgentCodeIn IS NULL

	-- 現金借貸	
	INSERT INTO #sCreditStageList
	(
	    AgentCodeIn,
	    RefNo,
	    RecType,
	    StageCode
	)
	SELECT 
		sal.AgentCodeIn,
		'',
		'CREDITCONTROL',
		'CASHLOAN'
	FROM #sAgentList sal
	WHERE 
		sal.CashLoanCount > 0

	IF @pTryRun = 'Y'
	BEGIN
		SELECT 
			@sRecDate AS RecDate,
			scsl.AgentCodeIn,
            scsl.RefNo,
            scsl.RecType,
            scsl.StageCode 
		FROM #sCreditStageList scsl
		ORDER BY scsl.AgentCodeIn, scsl.RecType
	END
	ELSE
    BEGIN
		SELECT @sJson = (
			SELECT 
				@sRecDate AS RecDate,
				scsl.AgentCodeIn,
				scsl.RefNo,
				scsl.RecType,
				scsl.StageCode 
			FROM #sCreditStageList scsl
			FOR JSON AUTO)
		
		DECLARE @pErrCode INT = 0,
		        @pErrMsg NVARCHAR(200) = '';
		EXEC spa.SetCreditStageSnapshot @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
		                                @pJson = @sJson,               -- nvarchar(max)
		                                @pActionType = 'I',            -- char(1)
		                                @pMainCompNo = 95,             -- int
		                                @pErrCode = @pErrCode OUTPUT, -- int
		                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF (@pErrCode <> 0) BEGIN
			RAISERROR(@pErrMsg, 11, 1);
		END		
	END

	IF OBJECT_ID('tempdb..#sCreditStageList') IS NOT NULL
		DROP TABLE #sCreditStageList

	IF OBJECT_ID('tempdb..#sContactList') IS NOT NULL
		DROP TABLE #sContactList

	IF OBJECT_ID('tempdb..#sAgentIOUList') IS NOT NULL
		DROP TABLE #sAgentIOUList

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList

	IF OBJECT_ID('tempdb..#sNoticeList') IS NOT NULL
		DROP TABLE #sNoticeList
END	
GO
