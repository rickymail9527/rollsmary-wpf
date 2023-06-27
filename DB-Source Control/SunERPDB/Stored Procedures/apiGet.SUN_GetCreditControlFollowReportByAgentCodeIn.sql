SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetCreditControlFollowReportByAgentCodeIn]
(
	/*		
		版面: SUN APP 通報審批狀態列表數

		exec apiGet.SUN_GetCreditControlFollowReportByAgentCodeIn '1000031235', '2020-02-21'
		

	*/
	@pAgentCodeIn	VARCHAR(14),
	@pRecDate		DATE
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE
	--@pAgentCodeIn	VARCHAR(14) = '1000010180',
	--@pRecDate		DATE = '2020-02-21'

	DECLARE 	
		@sAgentCodeIn			VARCHAR(14)		= @pAgentCodeIn,
		@sRecDate				DATE			= @pRecDate,
		@sUpLvlAgentCodeIn		VARCHAR(14),
		@sLabelJson				NVARCHAR(MAX),
		@sNow					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sMaxTagDate			DATE,
		@sIsDirectCreditAcc		CHAR(1) = 'N'


	
	DECLARE
		@sDataType  VARCHAR(5) = 'DATE',
		@sToday		DATE = dbo.fnUTC8Now();

	SELECT @sDataType = 'LIVE'
	WHERE @sRecDate = @sToday

	SELECT @sMaxTagDate = MAX(ccts.TagDate) FROM dbo.CreditControlTagSnapshot ccts
	
	/*
	    DECLARE @sRtnLst TABLE
    (
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(70), --(AgentCode_OLD + CNAME)
		UpLvlAgentCodeIn    VARCHAR(14),
		UpLvlAgentCodeDisplay    NVARCHAR(70),
		RecStatus			CHAR(1),
		CreditFollowAssistantCName	NVARCHAR(1000),
		CreditFollowCName	NVARCHAR(30),
		RecStatusTitle		NVARCHAR(10),
		OverDueAmt			NUMERIC(22, 4), --過期欠款
		Amount				NUMERIC(22, 4), --借貸 
		RtnAmt				NUMERIC(22, 4), --當天回款金額
		FreezeAmt			NUMERIC(22, 4), --已凍結欠款
		NextOverdueAmt		NUMERIC(22,4),-- 到期數 
		PenaltyRtnAmt		NUMERIC(22, 4), --當天回息金額				
		DayPassed			INT,		  -- 最長天期
		Penalty				NUMERIC(22,4),-- 罰息 
		CreditAmt			NUMERIC(22,4),-- 總信貸額
		ContactType			VARCHAR(10), --聯絡方式
		ContactTypeTitle	NVARCHAR(50), --聯絡方式Title
		ResponseStatus		VARCHAR(30), --接聽狀態
		ResponseStatusTitle	NVARCHAR(50), --接聽狀態Title
		LastContactDate		DATE, --上次聯絡日期
		NextFollowDate		DATE,
		LastNoticeDate		DATE, --NULL
		LastNoticeTitle		NVARCHAR(50),
		LastNoticeTitleCH	NVARCHAR(50),
		Solution			nvarchar(1000), --方案
		Response			NVARCHAR(1000), --回應
		ResponseUpdByCName	NVARCHAR(30), --回應跟進人
		Remark				nvarchar(1000), --備註
		AgentLabel			NVARCHAR(MAX),
		CreditNoticeRID		BIGINT, --for之後POPUP
		SolutionRID			BIGINT, 
		SolutionStatus		VARCHAR(15), --方案達標情況
		SolutionStatusTitle	NVARCHAR(50), --方案達標情況Title
		StartDate			DATE, -- 方案日期 NULL
		EndDate				DATE, -- 方案日期 NULL
		SolutionExpDate		DATE, --實際到期日  NULL
		Postpone			INT, -- 方案延期天數：
		SolutionOverdueAmt	NUMERIC(18, 4), -- 方案定立時總借貸
		TargetRtnAmt		NUMERIC(18, 4), -- 方案回本金額
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- 方案回息金額	
		RealRtnAmt			NUMERIC(18, 4), -- 已回本金額
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- 已回息金額
		HaveSolution		CHAR(1),		-- 有冇方案
		PresidentAppointment CHAR(1),     -- 總裁約見
		DirectCreditAccOverdueHKD		NUMERIC(22,4),		-- 全線過期 (直接授信) added on 08/04/2020 OP#35717 (SunPeople 信貸監控新增直接授信數據)
		DirectCreditAccAmountHKD		NUMERIC(22,4),		-- 全線借貸 (直接授信) 	
		DirectCreditAccDayPassed		INT,				-- 全線最長天期(直接授信
		DirectCreditAccPenaltyHKD		NUMERIC(22,4),		-- 全線罰息 (直接授信) 	
		DirectCreditAccRtnAmt			NUMERIC(22, 4),		-- 全線本日回款
		DirectCreditAccFreezeAmtHKD		NUMERIC(22,4),		-- 全線已凍結 (直接授信) 	
		IsDirectCreditAcc				CHAR(1)				-- 是否直接授信

	);
	SELECT * FROM @sRtnLst RETURN
	--*/

	CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL,
        wAgentLevel			INT
    )

	CREATE TABLE #sAgentGroupingList (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL
    )

    CREATE TABLE #sLabel
	(
		AgentCodeIn		VARCHAR(14),
		LabelCode		varchar(30),
		LabelTitle		nvarchar(100),
		BackgroundColor	VARCHAR(10),
		FontColor		VARCHAR(10),
		DeptCode		varchar(30),
		LineGrp			nvarchar(10),
		LabelType		varchar(50)
	)
	
	CREATE TABLE #sRtn 
	(
		AgentCodeIn					VARCHAR(14),
		AgentCodeDisplay			NVARCHAR(70), 
		UpLvlAgentCodeIn			VARCHAR(14),
		UpLvlAgentCodeDisplay		NVARCHAR(70),
		RecStatus					CHAR(1),
		CreditFollowAssistantCName	NVARCHAR(1000),
		CreditFollowCName			NVARCHAR(30),
		RecStatusTitle				NVARCHAR(10),
		OverDueAmt					NUMERIC(22, 4), --過期欠款
		Amount						NUMERIC(22, 4), --借貸 
		RtnAmt						NUMERIC(22, 4), --當天回款金額
		FreezeAmt					NUMERIC(22, 4), --已凍結欠款
		NextOverdueAmt				NUMERIC(22,4),-- 到期數 
		PenaltyRtnAmt				NUMERIC(22, 4), --當天回息金額				
		DayPassed					INT,		  -- 最長天期
		Penalty						NUMERIC(22,4),-- 罰息 
		CreditAmt					NUMERIC(22,4),-- 總信貸額
		ContactType					VARCHAR(10), --聯絡方式
		ContactTypeTitle			NVARCHAR(50), --聯絡方式Title
		ResponseStatus				VARCHAR(30), --接聽狀態
		ResponseStatusTitle			NVARCHAR(50), --接聽狀態Title
		LastContactDate				DATE, --上次聯絡日期
		NextFollowDate				DATE,
		LastNoticeDate				DATE,
		LastNoticeTitle				NVARCHAR(50),
		LastNoticeTitleCH			NVARCHAR(50),
		Solution					nvarchar(1000), --方案
		Response					NVARCHAR(1000), --回應
		ResponseUpdByCName			NVARCHAR(30), --回應跟進人
		Remark						nvarchar(1000), --備註
		AgentLabel					NVARCHAR(MAX),
		CreditNoticeRID				BIGINT, --for之後POPUP
		SolutionRID					BIGINT, 
		SolutionStatus				VARCHAR(15), --方案達標情況
		SolutionStatusTitle			NVARCHAR(50), --方案達標情況Title
		StartDate					DATE, -- 方案日期：FROM
		EndDate						DATE, -- 方案日期：TO
		SolutionExpDate				DATE, --實際到期日 
		Postpone					INT, -- 方案延期天數：
		SolutionOverdueAmt			NUMERIC(18, 4), -- 方案定立時總借貸
		TargetRtnAmt				NUMERIC(18, 4), -- 方案回本金額
		TargetPenaltyRtnAmt			NUMERIC(18, 4), -- 方案回息金額	
		RealRtnAmt					NUMERIC(18, 4), -- 已回本金額
		RealPenaltyRtnAmt			NUMERIC(18, 4), -- 已回息金額
		HaveSolution				CHAR(1),		-- 有冇方案
		PresidentAppointment		CHAR(1),       -- 總裁約見
		DirectCreditAccOverdueHKD	NUMERIC(22,4),		-- 全線過期 (直接授信)  
		DirectCreditAccAmountHKD	NUMERIC(22,4),		-- 全線借貸 (直接授信) 	
		DirectCreditAccDayPassed	INT,				-- 全線最長天期(直接授信
		DirectCreditAccPenaltyHKD	NUMERIC(22,4),		-- 全線罰息 (直接授信) 	
		DirectCreditAccRtnAmt		NUMERIC(22, 4),		-- 全線本日回款
		DirectCreditAccFreezeAmtHKD	NUMERIC(22,4),		-- 全線已凍結 (直接授信) 	
		IsDirectCreditAcc			CHAR(1)				-- 是否直接授信
	)

	CREATE TABLE #sCurrRate_CreditAmt
	(
		CurrCode	VARCHAR(3),
		FxRate		DECIMAL(18,6),
		ToCurrCode	VARCHAR(3)
	)
	
	CREATE TABLE #sCreditFollowSnapshot 
	(
		AgentCodeIn VARCHAR(14),
		RecStatus CHAR(1),
		TeamRID BIGINT,
		CreditFollowRID BIGINT,
		RecDate  DATE,
		Amount NUMERIC(22, 4), --借貸 
		OverDueAmt NUMERIC(22, 4), --過期欠款
		FreezeAmt NUMERIC(22, 4), --已凍結欠款
		PenaltyRtnAmt NUMERIC(22, 4), --當天回息金額
		TranType	 char(1)
	)

	
	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	CREATE TABLE #sExcludeLineGrp (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )

	CREATE TABLE #sCreditControlTagSnapshot (
		TagDate					DATE,
		FunctionFilterRid		BIGINT,
		AgentCodeIn				varchar(14),
		SeqNo					int
	)

	-- 拎Tag入面既Agent List
	INSERT INTO #sCreditControlTagSnapshot
	(
	    TagDate,
	    FunctionFilterRid,
	    AgentCodeIn,
		SeqNo
	)	
	SELECT 
		ccs.TagDate ,
		ccs.FunctionFilterRid ,
		ccs.AgentCodeIn,
		ff.SeqNo
	FROM dbo.CreditControlTagSnapshot ccs
	INNER JOIN dbo.FunctionFilter ff
		ON ccs.FunctionFilterRid = ff.RowID	
	WHERE 
		TagDate = @sMaxTagDate
		AND ff.IsGenTag = 'Y'
		AND ccs.AgentCodeIn = @sAgentCodeIn


	INSERT INTO #sCreditFollowSnapshot
	(
	    AgentCodeIn,
	    RecStatus,
	    TeamRID,
	    CreditFollowRID,
	    RecDate,
	    Amount,
	    OverDueAmt,
	    FreezeAmt,
	    PenaltyRtnAmt,
	    TranType
	)
	SELECT 
		AgentCodeIn,
		RecStatus,
		CreditTeamRID,
		CreditFollowRID,
		RecDate,
		AmtHKD,
		OverdueAmtHKD,
		FreezeAmtHKD,
		PenaltyRtnAmtHKD,
		TranType 
	FROM dbo.CreditFollowSnapshot 
	WHERE 
		AgentCodeIn = @pAgentCodeIn
		AND
			((RecDate = @sRecDate AND @sDataType = 'DATE')
			OR (@sDataType = 'LIVE')) 
		AND DataType = @sDataType

	
	-- 拎上線
	;WITH cteUpLvlAgentCodeInList AS (
		SELECT wAgentCodeIn, wLvlAgentCodeIn,wAgentLevel FROM RollsMary.dbo.mAgentLevel 
		WHERE wAgentCodeIn = @sAgentCodeIn
		AND wAgentCodeIn <> wLvlAgentCodeIn
	),
	cteUpLvlAgentLevel AS (
		SELECT wAgentCodeIn, MAX(wAgentLevel) AS UpLvlAgentLevel
		FROM cteUpLvlAgentCodeInList
		GROUP BY wAgentCodeIn
	)
	SELECT @sUpLvlAgentCodeIn = cul.wLvlAgentCodeIn 
	FROM cteUpLvlAgentCodeInList cul
	INNER JOIN cteUpLvlAgentLevel cual
		ON cual.UpLvlAgentLevel = cul.wAgentLevel

	-- 拎AgentLabel		
	INSERT INTO #sLabel
	(
		AgentCodeIn,
		LabelCode,
		LabelTitle,
		BackgroundColor,
		FontColor,
		DeptCode,
		LineGrp,
		LabelType
	)
	exec [spq].[GetAgentLabelSnapshot] @sAgentCodeIn, 'CREDITCONTROL', '', '' ,''


	SET @sLabelJson = ''
	SELECT @sLabelJson = 
		(	
			SELECT
				AgentCodeIn,
				LabelTitle,
				BackgroundColor,
				FontColor
			FROM #sLabel
			FOR JSON PATH, INCLUDE_NULL_VALUES)

	SELECT @sIsDirectCreditAcc= 'Y' FROM #sLabel AS sl
	WHERE sl.LabelCode = 'DIRECTCREDITACC'

	-- CreditAmt 相關用既CurrList
	INSERT INTO #sCurrRate_CreditAmt
	(
	    CurrCode,
	    FxRate,
	    ToCurrCode
	)
	SELECT 
		wCurrCode AS CurrCode,
		wFxRate AS FxRate,
		wToCurrCode AS ToCurrCode
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')

	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	INSERT INTO #sExcludeLineGrp
	(
		wLineGrp
	)
	SELECT wLineGrp FROM [dbo].[fnAgentCreditControlUpDownOtherLineList]()

	;WITH cteRtn AS (
		SELECT AgentCodeIn,SUM(PenaltyRtnAmt) AS PenaltyRtnAmt , SUM(Amount) AS RtnAmt , SUM(OverDueAmt) AS OverDueAmt FROM #sCreditFollowSnapshot
		WHERE TranType = 'R' AND AgentCodeIn = @sAgentCodeIn
		GROUP BY AgentCodeIn
	),
	cteCreditFollowAssistantCName AS ( --只睇MD和VIP
		SELECT 
			DISTINCT
			maf.wAgentCodeIn AS AgentCodeIn,
			STRING_AGG(mu.wCName, ',')  AS FollowAssistantCName
		FROM Rollsmary.dbo.mAgentFollow maf
		INNER JOIN  Rollsmary.dbo.mAgentFollowDtl mafd
			ON maf.RowID = mafd.wAgentFollowRid 
			AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
		INNER JOIN  Rollsmary.dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn		
		INNER JOIN Rollsmary.dbo.mDepartment md 
			ON md.RowID = maf.wDeptRid 
			AND md.wCode IN ('DEVELOP', 'HOUSEKEEPER')
		LEFT JOIN  Rollsmary.dbo.mUsr mu
			ON mafd.wUsrRid = mu.RowID
		WHERE 
			maf.wAgentCodeIn = @sAgentCodeIn
			AND maf.wYearMth = '' 
			AND maf.wStatus = 'A'
		GROUP BY maf.wAgentCodeIn
	),
	cteLastNotice AS ( --拎最新個條
		SELECT 
			ROW_NUMBER() OVER(ORDER BY CrtTimestamp desc) AS RowNum,
			RowID,
			AgentCodeIn,
			NoticeDate,
			NoticeTitle,
			UpdDT
		FROM dbo.CreditControlNotice
		WHERE AgentCodeIn = @sAgentCodeIn
	),
	cteCreditAmt AS (
	--  change to use #CurrRate_CreditAmt 30/10/2019
		SELECT
			@sAgentCodeIn AS AgentCodeIn ,
			SUM(ect.wCreditAmt * 1/scrca.FxRate) AS CreditAmt
		FROM RollsMary.dbo.eCreditTran ect
		INNER JOIN #sCurrRate_CreditAmt scrca 
			ON scrca.CurrCode = 'HKD'
			AND ect.wCurrCode = scrca.ToCurrCode
		WHERE 
			ect.wAgentCodeIn = @sAgentCodeIn 
			AND ect.wStatus = 'O' 
	),
	cteIOUPenaltyALL AS (
		SELECT 
        	wAgentCodeIn = @sAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(eip.wCurPenalty,0)- ISNULL(eip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(eip.wCurPenaltyHKD,0)- ISNULL(eip.wTotSettleAmtHKD,0))
		FROM RollsMary.dbo.eIOUPenalty AS eip WITH (NOLOCK)		
        WHERE 
			eip.wAgentCodeIn = @sAgentCodeIn
        	AND eip.wActionType = '' 
			AND eip.wDisable_Current != 1 
			AND eip.wDisable_Permanent != 1 
			AND eip.wStatus = 'O'
			AND 
			(
				(ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) > 1
				OR ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0) < 0)
    ),
	cteIOUList AS (
		SELECT 
			--wAgentCodeIn = CASE WHEN @pShowSubsidiary in ('A', 'S') THEN fil.wAgentCodeIn ELSE fil.wLvlAgentCodeIn END
			wAgentCodeIn = @sAgentCodeIn
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, miou.wCreditDay, CAST(ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime) AS DATE))), @sNow) BETWEEN -2 AND 0  THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wDayPassed = CASE WHEN miou.wMType IN ('Y','F')
							THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
							END
			,wFreezeAmt = miou.wFreezeAmt * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn		
		LEFT JOIN #sCurrRate_IOU scr 
			ON miou.wCurrCode = scr.CurrCode
		LEFT JOIN #sExcludeLineGrp filLineGrp 
			ON ma.wLineGrp = filLineGrp.wLineGrp
		WHERE 
			ma.wAgentCodeIn = @sAgentCodeIn
			AND miou.wCheckOutDateTime IS NOT NULL
			AND
				(
					(
					ma.wLineGrp = 'Q'
					AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
				OR (
					ma.wLineGrp = 'R'
					AND miou.wCompNo != 29)
				OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R')))
			AND miou.wMType <> 'CH'
	),
	cteIOUALL AS (
		SELECT 
			cil.wAgentCodeIn
			,wAmountHKD = SUM(cil.wAmountHKD)
			,wOverdueHKD = SUM(cil.wOverdueHKD)
			,wAlmostDueHKD = SUM(cil.wAlmostDueHKD)
			,wDayPassed = MAX(cil.wDayPassed)
			,wFreezeAmt = SUM(cil.wFreezeAmt)
		FROM 
			cteIOUList cil		
		GROUP BY 
			cil.wAgentCodeIn		
	),
	cteFollowingStatus AS ( --added on 30/10/2019 
		SELECT 
			ccts.AgentCodeIn, 
			CASE WHEN ccc.NextFollowDate > @sToday THEN 'T'
				WHEN CONVERT(DATE, ccc.UpdDT) >= @sToday THEN 'P' 
				ELSE 'W' 
			END AS RecStatus
		FROM #sCreditControlTagSnapshot ccts	
		LEFT JOIN dbo.CreditControlContact ccc
			ON ccc.AgentCodeIn = ccts.AgentCodeIn
			AND ccc.RecStatus = 'A'
		WHERE
			ccts.SeqNo = -1
	),
	cteCreditFollow AS (
		SELECT 
			DISTINCT
			af.AgentCodeIn,			
			afd.UsrRid,
			mu.wCName AS UserName
		FROM dbo.AgentFollow af	
		INNER JOIN RollsMary.dbo.mDepartment md
			ON md.wUserLineGrp = ''
			AND md.wCode = 'CENTRALCREDIT'
			AND af.DeptRid = md.RowID
		INNER JOIN dbo.AgentFollowDtl afd
			ON afd.AgentFollowRid = af.OrgRID
			AND afd.YearMth = ''
			AND afd.[Status] = 'A'
			AND afd.IsMainInCharge = 'Y'
		INNER JOIN RollsMary.dbo.mUsr mu
			ON afd.UsrRid = mu.RowID		
		WHERE 
			af.YearMth = ''
			AND af.[Status] = 'A'
			AND af.AgentCodeIn = @sAgentCodeIn
	)
	INSERT INTO #sRtn
	(
	    AgentCodeIn,
	    AgentCodeDisplay,
	    UpLvlAgentCodeIn,
	    UpLvlAgentCodeDisplay,
	    RecStatus,
	    CreditFollowAssistantCName,
	    CreditFollowCName,
	    RecStatusTitle,
	    OverDueAmt,
	    Amount,
	    RtnAmt,
	    FreezeAmt,
	    NextOverdueAmt,
	    PenaltyRtnAmt,
	    DayPassed,
	    Penalty,
	    CreditAmt,
	    ContactType,
	    ContactTypeTitle,
	    ResponseStatus,
	    ResponseStatusTitle,
	    LastContactDate,
	    NextFollowDate,
	    LastNoticeDate,
	    LastNoticeTitle,
	    LastNoticeTitleCH,
	    Solution,
	    Response,
	    ResponseUpdByCName,
	    Remark,
	    AgentLabel,
	    CreditNoticeRID,
	    SolutionRID,
	    SolutionStatus,
		SolutionStatusTitle,
	    StartDate,
	    EndDate,
	    SolutionExpDate,
	    Postpone,
	    SolutionOverdueAmt,
	    TargetRtnAmt,
	    TargetPenaltyRtnAmt,
	    RealRtnAmt,
	    RealPenaltyRtnAmt,
	    HaveSolution,
	    PresidentAppointment,
		DirectCreditAccOverdueHKD	,
		DirectCreditAccAmountHKD	,
		DirectCreditAccDayPassed	,
		DirectCreditAccPenaltyHKD	,
		DirectCreditAccRtnAmt		,
		DirectCreditAccFreezeAmtHKD	,
		IsDirectCreditAcc			
	)
	SELECT 
		DISTINCT
		ma.wAgentCodeIn,
		ma.wAgentCode_Display + ' | ' + ma.wCName,
		@sUpLvlAgentCodeIn,
		ma2.wAgentCode_Display + ' | ' + ma2.wCName,
		ISNULL(cfs.RecStatus, 'N'),
		ISNULL(ccfac.FollowAssistantCName, ''),
		ISNULL(ccf.UserName, ''),
		CASE WHEN scfss.RecStatus = 'T' THEN N'今天已跟進' WHEN scfss.RecStatus = 'P' THEN N'今天跟進中' WHEN scfss.RecStatus = 'W' THEN N'今天待跟進' ELSE N'未需跟進' END, 
		ISNULL(ciou.wOverdueHKD, 0),
		ISNULL(ciou.wAmountHKD, 0),
		ISNULL(cr.RtnAmt, 0) + ISNULL(cr.OverDueAmt, 0),
		ISNULL(ciou.wFreezeAmt, 0),
		ISNULL(ciou.wAlmostDueHKD, 0),
		ISNULL(cr.PenaltyRtnAmt, 0),
		ISNULL(ciou.wDayPassed, 0),
		ROUND(ISNULL(cipa.wIOUPenaltyHKD, 0), 0),
		ISNULL(cca.CreditAmt, 0),
		'',
		'',
		'',
		'',
		NULL,
		NULL,
		cln.NoticeDate,
		ISNULL(cln.NoticeTitle,''),
		ISNULL(lui.Title, ''),
		ISNULL(ccs.Solution, '') ,
		'',
		'',
		'',
		@sLabelJson,
		ISNULL(cln.RowID, 0),
		ISNULL(ccs.RowID, 0),
		ISNULL(ccs.SolutionStatus, ' '),
		ISNULL(lui2.Title, ''),
		ccs.StartDate,
		ccs.EndDate,
		ccs.SolutionExpDate,
		ISNULL(ccs.Postpone,0),
		ISNULL(ccs.OverdueAmt,0),
		ISNULL(ccs.TargetRtnAmt,0),
		ISNULL(ccs.TargetPenaltyRtnAmt,0),
		ISNULL(ccs.RealRtnAmt,0),
		ISNULL(ccs.RealPenaltyRtnAmt,0),
		'',
		'',
		0,
		0,
		0,
		0,
		0,
		0,
		@sIsDirectCreditAcc
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN #sCreditFollowSnapshot scfss 
		ON ma.wAgentCodeIn = scfss.AgentCodeIn
	LEFT JOIN cteFollowingStatus cfs 
		ON cfs.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mAgent ma2
		ON ma2.wAgentCodeIn = @sUpLvlAgentCodeIn
	LEFT JOIN dbo.CreditControlSolution ccs
		ON ma.wAgentCodeIn = ccs.AgentCodeIn 
		AND ccs.RecStatus = 'A'
	LEFT JOIN dbo.LookUpItem lui2
		ON lui2.RecType = 'CREDIT_SOLUTION_STATUS' 
		AND lui2.RecCode = ccs.SolutionStatus 
		AND lui2.RecStatus = 'A'
	LEFT JOIN cteCreditFollowAssistantCName ccfac
		ON ccfac.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteLastNotice cln
		ON cln.AgentCodeIn = ma.wAgentCodeIn 
		AND cln.RowNum = 1
	LEFT JOIN dbo.LookUpItem lui
		ON lui.RecType = 'CREDIT_NOTICE_TITLE' 
		AND lui.RecStatus = 'A' 
		AND lui.RecCode = cln.NoticeTitle
	LEFT JOIN cteRtn cr
		ON cr.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteIOUPenaltyALL cipa
		ON cipa.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteCreditAmt cca
		ON cca.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteIOUALL ciou
		ON ciou.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteCreditFollow ccf
		ON ccf.AgentCodeIn = ma.wAgentCodeIn
	WHERE 
		ma.wAgentCodeIn = @sAgentCodeIn

	
	UPDATE sr 
	SET 
		ContactType = ccc.ContactType,
		sr.ContactTypeTitle = ISNULL(lui2.Title, ''),
		ResponseStatus = ccc.ResponseStatus,
		sr.ResponseStatusTitle = ISNULL(lui.Title, ''),
		NextFollowDate = ccc.NextFollowDate,
		LastContactDate = ccc.ContactDate,
		Response = ccc.Response,
		ResponseUpdByCName = mu2.wCName,
		Remark = ccc.Remark,
		sr.HaveSolution = ccc.HaveSolution,
		sr.PresidentAppointment = ccc.PresidentAppointment
	FROM #sRtn sr
	INNER JOIN dbo.CreditControlContact ccc
		ON sr.AgentCodeIn = ccc.AgentCodeIn
	INNER JOIN RollsMary.dbo.mUsr mu2
		ON mu2.RowID = ccc.UpdBy
	LEFT JOIN dbo.LookUpItem lui 
		ON lui.RecType = 'CREDIT_RESPONSE_STATUS' 
		AND lui.RecStatus = 'A' 
		AND lui.RecCode = ccc.ResponseStatus
	LEFT JOIN dbo.LookUpItem lui2
		ON lui2.RecType = 'CREDIT_CONTACT_TYPE' 
		AND lui2.RecStatus = 'A' 
		AND lui2.RecCode = ccc.ContactType
	WHERE ccc.RecStatus = 'A'

	--當有直接授信標籤, 加入全線數據
	IF (@sIsDirectCreditAcc = 'Y') BEGIN

	DECLARE
	@sDirectCreditAccAmountHKD		NUMERIC(22,4),		-- 總借貸 (直接授信) 	
	@sDirectCreditAccOverdueHKD		NUMERIC(22,4),		-- 總過期欠款 (直接授信) 	
	@sDirectCreditAccPenaltyHKD		NUMERIC(22,4),		-- 罰息 (直接授信) 	
	@sDirectCreditAccDayPassed		INT,				-- 最長天期(直接授信) 	
	@sDirectCreditAccRtnAmt			NUMERIC(22,4),				-- 最長天期(直接授信) 	
	@sDirectCreditAccFreezeAmtHKD	NUMERIC(22,4)					-- 最長天期(直接授信) 	
			
	-- getAgentGrouping---------------------------------------------------------------------------------------------
	INSERT INTO #sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
	SELECT 
		f.wAgentCodeIn,
        f.wLvlAgentCodeIn,
        f.wAgentLevel 
	FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList(@sAgentCodeIn, 'Y') f WHERE f.wLvlAgentCodeIn = @sAgentCodeIn

	INSERT INTO #sAgentGroupingList
	(
	    wAgentCodeIn,
	    wLvlAgentCodeIn
	)
	SELECT 
		sag.wAgentCodeIn,
        sag.wLvlAgentCodeIn
	FROM #sAgentGrouping sag
	-- IOU---------------------------------------------------------------------------------------------
	;WITH cteIOUList AS (
		SELECT 
			wAgentCodeIn = fil.wLvlAgentCodeIn 
			,wAmountHKD = ISNULL(miou.wOutstanding, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wOverdueHKD = CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wAlmostDueHKD = CASE WHEN DATEDIFF(DAY,DATEADD(DAY, -1, DATEADD(DAY, miou.wCreditDay, CAST(ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime) AS DATE))), @sNow) BETWEEN -2 AND 0  THEN 
							(miou.wAmount - miou.wTotSetAmt) * CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END ELSE 0 END
			,wFreezeAmtHKD = ISNULL(miou.wFreezeAmt, 0) * ISNULL(CASE WHEN miou.wRateType = 'D' THEN scr.FxRate ELSE miou.wFxRate END, 1)
			,wDayPassed =CASE WHEN miou.wMType IN ('Y','F')
						  THEN  
								DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  ELSE
								DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
						  END
		FROM 
			RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentIOU miou
			ON miou.wAgentCodeIn = ma.wAgentCodeIn		
		INNER JOIN #sAgentGroupingList fil -- updated on 26/09/2019
			ON ma.wAgentCodeIn = fil.wAgentCodeIn 
		LEFT JOIN #sCurrRate_IOU scr 
			ON miou.wCurrCode = scr.CurrCode
		LEFT JOIN #sExcludeLineGrp filLineGrp 
			ON ma.wLineGrp = filLineGrp.wLineGrp
		WHERE 
			miou.wCheckOutDateTime IS NOT NULL
			AND
				(
					(
					ma.wLineGrp = 'Q'
					AND miou.wCurDateTime > CAST('30-JUN-2016' AS DATETIME))
				OR (
					ma.wLineGrp = 'R'
					AND miou.wCompNo != 29)
				OR (filLineGrp.wLineGrp IS NULL And ma.wLineGrp Not In ('Q','R')))
			AND miou.wMType <> 'CH'
			--AND (@sShowHoldComm = '' OR (CASE WHEN miou.wRollSource = 'HOLD_COMM' THEN 'Y' ELSE 'N' END = @sShowHoldComm)) -- HOLD佣
			--AND (@sShowShare = '' OR (CASE WHEN miou.wRollSource IN ('CAPITAL', 'CAPITAL_M') THEN 'Y' ELSE 'N' END = @sShowShare)) -- 股本
			--AND (@sShowMthInterest = '' OR (CASE WHEN miou.wRollSource IN ('MTHINT', 'MTHINT_M') THEN 'Y' ELSE 'N' END = @sShowMthInterest)) -- 月息
			--AND (@sShowHoldStore = '' OR (CASE WHEN miou.wRollSource = 'HOLD_STORE' THEN 'Y' ELSE 'N' END = @sShowHoldStore)) -- 凍卡
		)
		,cteIOUALL AS (
		SELECT 
			cil.wAgentCodeIn
			,wAmountHKD = SUM(cil.wAmountHKD)
			,wOverdueHKD = SUM(cil.wOverdueHKD)
			,wAlmostDueHKD = SUM(cil.wAlmostDueHKD)
			,wFreezeAmtHKD = SUM(cil.wFreezeAmtHKD)
			,wDayPassed = MAX(cil.wDayPassed)
		FROM 
			cteIOUList cil		
		GROUP BY 
			cil.wAgentCodeIn
	)
	SELECT @sDirectCreditAccAmountHKD = SUM(wAmountHKD),
	@sDirectCreditAccDayPassed = MAX(iou.wDayPassed),
	@sDirectCreditAccOverdueHKD = SUM(iou.wOverdueHKD),
	@sDirectCreditAccFreezeAmtHKD = SUM(iou.wFreezeAmtHKD)
	FROM cteIOUALL iou
	GROUP BY iou.wAgentCodeIn
	ORDER BY iou.wAgentCodeIn
	
	--Penalty-------------------------------------------------------------------------------------------------------------
	;WITH cteDirectAccIOUPenaltyALL AS (
		SELECT 
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(eip.wCurPenalty,0)- ISNULL(eip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(eip.wCurPenaltyHKD,0)- ISNULL(eip.wTotSettleAmtHKD,0))
		FROM RollsMary.dbo.eIOUPenalty AS eip WITH (NOLOCK)
		INNER JOIN #sAgentGroupingList fil 
			ON eip.wAgentCodeIn = fil.wAgentCodeIn
        WHERE 
        	eip.wActionType = '' 
			AND eip.wDisable_Current != 1 
			AND eip.wDisable_Permanent != 1 
			AND eip.wStatus = 'O'
			AND 
			(
				(ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0)) > 1
				OR ISNULL(eip.wCurPenalty,0) - ISNULL(eip.wTotSettleAmt,0) < 0)
        GROUP BY
        	fil.wLvlAgentCodeIn
	
    )
	SELECT @sDirectCreditAccPenaltyHKD =  SUM(cda.wIOUPenaltyHKD)
	FROM 
		cteDirectAccIOUPenaltyALL cda
	GROUP BY 
		cda.wAgentCodeIn

	--RtnAmt------------------------------------------------------------------------------------------------------------------------------------------------------
	;WITH cteCreditFollowSnapShotALL AS (
	SELECT 
		wAgentCodeIn = fil.wLvlAgentCodeIn,
		cfss.RecStatus,
		cfss.CreditTeamRID,
		cfss.CreditFollowRID,
		cfss.RecDate,
		cfss.AmtHKD		
	FROM dbo.CreditFollowSnapshot cfss
	INNER JOIN #sAgentGroupingList AS fil
	ON fil.wAgentCodeIn = cfss.AgentCodeIn
	WHERE 
	((RecDate = @sRecDate AND @sDataType = 'DATE')
	OR (@sDataType = 'LIVE')) 
	AND DataType = @sDataType
	AND TranType = 'R'
	)
	
	SELECT @sDirectCreditAccRtnAmt =  SUM(ccfssa.AmtHKD)
	FROM 
		cteCreditFollowSnapShotALL ccfssa
	GROUP BY 
		ccfssa.wAgentCodeIn

	END


	SELECT 
		AgentCodeIn,
        AgentCodeDisplay,
        UpLvlAgentCodeIn,
        UpLvlAgentCodeDisplay,
        RecStatus,
        CreditFollowAssistantCName,
        CreditFollowCName,
        RecStatusTitle,
        OverDueAmt,
        Amount,
        RtnAmt,
        FreezeAmt,
        NextOverdueAmt,
        PenaltyRtnAmt,
        DayPassed,
        Penalty,
        CreditAmt,
        ContactType,
        ContactTypeTitle,
        ResponseStatus,
        ResponseStatusTitle,
        LastContactDate,
        NextFollowDate,
        LastNoticeDate,
        LastNoticeTitle,
		LastNoticeTitleCH,
        Solution,
        Response,
        ResponseUpdByCName,
        Remark,
        AgentLabel,
        CreditNoticeRID,
		SolutionRID,
		SolutionStatus,
		SolutionStatusTitle,
		StartDate,
		EndDate,
		SolutionExpDate,
		Postpone,
		SolutionOverdueAmt,
		TargetRtnAmt,
		TargetPenaltyRtnAmt,
		RealRtnAmt,
		RealPenaltyRtnAmt,
		HaveSolution,
		PresidentAppointment,
		ISNULL(@sDirectCreditAccOverdueHKD, 0) As DirectCreditAccOverdueHKD,
		ISNULL(@sDirectCreditAccAmountHKD, 0) As DirectCreditAccAmountHKD,
		ISNULL(@sDirectCreditAccDayPassed, 0) As DirectCreditAccDayPassed,
		ISNULL(@sDirectCreditAccPenaltyHKD, 0) As DirectCreditAccPenaltyHKD,
		ISNULL(@sDirectCreditAccRtnAmt, 0) As DirectCreditAccRtnAmt,
		ISNULL(@sDirectCreditAccFreezeAmtHKD, 0) As DirectCreditAccFreezeAmtHKD,
		IsDirectCreditAcc
	FROM #sRtn
	ORDER BY StartDate DESC

	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	
	IF OBJECT_ID('tempdb..#sCreditFollowSnapshot') IS NOT NULL
		DROP TABLE #sCreditFollowSnapshot	

	IF OBJECT_ID('tempdb..#sLabel') IS NOT NULL
		DROP TABLE #sLabel		

	IF OBJECT_ID('tempdb..#sCurrRate_CreditAmt') IS NOT NULL
		DROP TABLE #sCurrRate_CreditAmt		

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU		

	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL
		DROP TABLE #sExcludeLineGrp		
	
	IF OBJECT_ID('tempdb..#sCreditControlTagSnapshot') IS NOT NULL
		DROP TABLE #sCreditControlTagSnapshot
	
	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping		
	
	IF OBJECT_ID('tempdb..#sAgentGroupingList') IS NOT NULL
		DROP TABLE #sAgentGroupingList
END
GO
