SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitTranList] (
	/*
	版面：iPad場面平面圖客人List

	EXEC [spq].[GetPitTranList] 80, '8000000001', '', ''
	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = '',
	@pPitDate			DATE,
	@pLineGrp			nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE 
		@sCompNo				INT				= @pCompNo,
        @sCageCodeIn			VARCHAR(14)		= @pCageCodeIn,
        @sPitDate				DATE			= @pPitDate,
		@sLineGrp				NVARCHAR(10)	= @pLineGrp,
		@sCheckDate				DATE,
		@sNowDate				DATE			= dbo.fnUTC8Now(),
		@sNow					DATETIME2(7)    = dbo.fnUTC8Now(),
		@sShiftStartTime		DATETIME2(7),
		@sShiftEndTime			DATETIME2(7),
		@sPlaceExcludeLineGrp	NVARCHAR(10),
		@sIsBackDay				CHAR(1)			= 'Y',
		@sCurShiftEndDT			DATETIME2(7)

	SET @sCurShiftEndDT = dbo.fnShiftCurrEndDT()
	SET @sCheckDate = DATEADD(DAY, -14, @sNow)


	/*
		DECLARE @sResult TABLE (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentCName			NVARCHAR(50),
		AuthName			NVARCHAR(100),
		PitStatus			CHAR(1),
		TableCName			NVARCHAR(30),
		CustomerName        NVARCHAR(100),
		CheckInDT			DATETIME2(7), --null		
		CheckOutDT			DATETIME2(7),	--null
		CapitalDisplay      VARCHAR(2000),
		LeaveDisplay		NVARCHAR(2000),
		AgentTranType		VARCHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500),
		CurrCode            VARCHAR(3),
		TotalCapitalAmt     Numeric(18,4),
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),         
		RollTranStatus      CHAR(1),
		RollTranStatusSMS	VARCHAR(1),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		TelBetSessionID     BIGINT,		
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,	
		PitPadStaffCName	NVARCHAR(30),
		PitPadUpdBy         BIGINT,
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		MemberCodeID		varchar(50),
		LastTableAmt		NUMERIC(18,4),  
		CardCode			NVARCHAR(5),   
		PlayType			VARCHAR(10),
		PlayTypeDisplay		NVARCHAR(20),
		Ratio				NUMERIC(18,4), 
		LastUpdBy			BIGINT,
		LastUpdByName		NVARCHAR(30),
		LastUpdDT			DATETIME2(7),
		LastTableAmtDisplay	VARCHAR(50),
		IsLockSMS			VARCHAR(1),
		CustWinLoss			NUMERIC(22,4),  --null
		SetType				VARCHAR(5),
		PitDate				DATE,
		IsNextShiftCheckIn  CHAR(1),
		PitContactRID		BIGINT,		
		IsEnableContact		CHAR(1),
		ATARefNo			VARCHAR(30), -- added on 10//01/2020
		HasGift				CHAR(1), -- added on 13/01/2020
		ProgramCentreRID	BIGINT,  -- added on 17/01/2020
		ProgramDisplay		NVARCHAR(80), -- added on 30/01/2020
		ContactType			VARCHAR(50), -- added on 30/01/2020
		Seq					INT
	)
	--*/

	
	CREATE TABLE #sDataList (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		CardCode			NVARCHAR(5),
		AuthName			NVARCHAR(100),
		PitStatus			CHAR(1),
		TableCName			NVARCHAR(30),
		CustomerName        NVARCHAR(100),
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		CapitalDisplay      NVARCHAR(2000),
		LeaveDisplay		NVARCHAR(2000),
		AgentTranType		VARCHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500),
		CurrCode            VARCHAR(3),
		TotalCapitalAmt     Numeric(18,4),
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		RollTranStatus      CHAR(1),
		RollTranStatusSMS	VARCHAR(1),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		TelBetSessionID     BIGINT,
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,
		PitPadStaffCName	NVARCHAR(30),
		PitPadUpdBy         BIGINT,
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		MemberCodeID		varchar(50),
		LastTableAmt		NUMERIC(18,4),     
		PlayType			varchar(10),
		Ratio				NUMERIC(18,4), 
		LastUpdBy			BIGINT,
		LastUpdDT			DATETIME2(7),  
		LastTableAmtDisplay	VARCHAR(50),
		IsLockSMS			VARCHAR(1),
		CustWinLoss			NUMERIC(22,4),  
		SetType				VARCHAR(5),
		PitDate				DATE,     -- added on 27/05/2019
		IsNextShiftCheckIn  CHAR(1),  -- added on 27/05/2019
		PitContactRID		BIGINT,		
		IsEnableContact		CHAR(1),
		ATARefNo			VARCHAR(30), -- added on 10//01/2020
		ProgramCentreRID	BIGINT,  -- added on 17/01/2020
		ProgramRefNo		VARCHAR(14), -- added on 17/01/2020
		ProgramDisplay		NVARCHAR(44), -- added on 30/01/2020
		ContactType			VARCHAR(50), -- added on 30/01/2020
		Seq					INT
	)
		
	CREATE TABLE #sAgentLst (
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentCName			NVARCHAR(50),
	)

	CREATE TABLE #sPitNeedContactList (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14)
	)

	CREATE CLUSTERED INDEX idx_sAgentLst ON #sAgentLst(AgentCodeIn)

	CREATE TABLE #sAgentRollLst (
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		CardCode			NVARCHAR(5),
		CurrCode			VARCHAR(3),
		AgentTranType		VARCHAR(1),
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		TelBetSessionID     BIGINT,
		IsHighlyValued		VARCHAR(1),
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,
		RollTranStatus		CHAR(1),
		RollTranStatusSMS	VARCHAR(1),
		PlayType			varchar(10),
		LastUpdBy			BIGINT,
		LastUpdDT			DATETIME2(7),
		Ratio				NUMERIC(18,4),
		RollDateTime		DATETIME2(7),
		CustWinLoss			NUMERIC(22,4),
		SetType				VARCHAR(5),
		ATARefNo			VARCHAR(30) -- added on 10//01/2020

	)
	CREATE CLUSTERED INDEX idx_sAgentRollLst ON #sAgentRollLst(AgentCodeIn)

	CREATE TABLE #sPitTranList (
		PitTranRID			BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		AgentCodeIn			VARCHAR(14),
		PitDate				DATE,		-- added on 27/05/2019
		CheckOutPitDate		DATE,
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		PitStatus			CHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500),
		AgentType			VARCHAR(15),
		PlayType			VARCHAR(10),
		OperateType			VARCHAR(5),
		AdmissionID			BIGINT,
		IsLockSMS			VARCHAR(1),
		IsNextShiftCheckIn  CHAR(1),	-- added on 27/05/2019
		IsEnableContact		CHAR(1),
		CurrCode			varchar(3),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		ContactType			VARCHAR(50) -- added on 30/01/2020
	)

	CREATE TABLE #sPitTranSeat (
		PitTranRID			BIGINT,
		TableRID			BIGINT,
		TableCName			NVARCHAR(30)
	)

	CREATE TABLE #sAllPitTranCapital (
		PitTranRID				BIGINT,
		RecType					VARCHAR(10),
		Amt						NUMERIC(18,4),
		AmtType					varchar(10),
		LeaveAction				varchar(10),
		CurrCode				VARCHAR(3)
	)


	CREATE TABLE #sPitCapital (
		PitTranRID				BIGINT,
		TotalCapitalAmt			NUMERIC(18,4),
		CapitalDisplay			NVARCHAR(1000)
	)

	CREATE TABLE #sPitLeave (
		PitTranRID		BIGINT,		
		LeaveDisplay	NVARCHAR(2000)
	)

	CREATE TABLE #sPitWinLoss (
		PitTranRID			BIGINT,
		PitDate				DATE,
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		IsShiftSum			CHAR(1)
	)

	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
		CustNickName		NVARCHAR(50),
		CustName_Display	NVARCHAR(110),
		MemberCodeID		varchar(50)
	)

	CREATE TABLE #sPitTranLastUpdateList (		
		PitTranRID			BIGINT,		
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		PitPadStaffCName	NVARCHAR(200),
		PitPadUpdBy			BIGINT
	)
	
	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		CustName_Display	NVARCHAR(500),
		MemberCodeID		varchar(50)
	)

	CREATE TABLE #sExcludeLineGrp (
		wPlaceExcludeLineGrp	NVARCHAR(10)
	)
				
	CREATE TABLE #sCurrCapitalAmt (
		PitTranRID		BIGINT,
		CapitalAmt		NUMERIC(18,4)
	)

	CREATE TABLE #sPrevTableTAmt (
		PitTranRID		BIGINT,
		TableAmt		NUMERIC(18,4)
	)

	CREATE TABLE #sSuspendList (
		RollTranNo		VARCHAR(14)
	)

	CREATE TABLE #sNoNeedContactDataList (
		PitTranRID		BIGINT,
		AgentCodeIn		VARCHAR(14),
		RollTranNo		VARCHAR(14)		
	)

	CREATE TABLE #sCurrRate (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6)
	);

		  
	--如果冇入@pPitDate, 拎現更
	IF @sPitDate = ''
	BEGIN
		SELECT 
			@sPitDate = PitDate
		FROM dbo.PitShift ps
		WHERE 
			ps.CompNo = @sCompNo
			AND ps.CageCodeIn = @sCageCodeIn
			AND ((ps.EndDT = @sCurShiftEndDT)
			OR (ps.PitDate = @sPitDate AND @sPitDate <> ''))
	END

	INSERT INTO #sExcludeLineGrp	
	EXEC Rollsmary.spq.GetPlaceExcludeLineGrp @pCompNo = @sCompNo,      -- int
                                @pCageCodeIn = @sCageCodeIn, -- varchar(14)
                                @pLineGrp = '',   -- nvarchar(10)
                                @pYearMth = ''     -- varchar(6)

	SELECT TOP 1 @sPlaceExcludeLineGrp = selg.wPlaceExcludeLineGrp FROM #sExcludeLineGrp selg

	SELECT 		
		@sShiftStartTime = ps.StartDT,
		@sShiftEndTime = ps.EndDT,
		@sIsBackDay = CASE WHEN ps.EndDT = @sCurShiftEndDT THEN 'N' ELSE 'Y' END
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @sCompNo
		AND ps.CageCodeIn = @sCageCodeIn
		AND ps.PitDate = @sPitDate

	-- 拎PitTran Data
	INSERT INTO #sPitTranList
	(
		PitTranRID,
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		PitDate,
		CheckOutPitDate,
		CheckInDT,
		CheckOutDT,
		RollTranNo,
		RollTranSection,
		PitStatus,
		Remark,
		SMSRemark,
		AgentType,
		PlayType,
		OperateType,
		AdmissionID,
		IsLockSMS,
		IsNextShiftCheckIn,
		IsEnableContact,
		CurrCode,
		UpdBy,
		UpdDT,
		ContactType -- added on 30/01/2020
	)
	SELECT 
		pt.RowID,
		pt.CompNo,
		pt.CageCodeIn,
		pt.AgentCodeIn,
		pt.PitDate,
		pt.CheckOutPitDate,
		pt.CheckInDT,
		pt.CheckOutDT,
		pt.RollTranNo,
		pt.RollTranSection,
		pt.RecStatus AS PitStatus,
		pt.Remark,
		pt.SMSRemark,
		pt.AgentType,
		pt.PlayType,
		pt.OperateType,
		pt.AdmissionID,
		CASE WHEN tt.RowID IS NULL THEN 'N' ELSE 'Y' END,
		CASE WHEN pt.PitDate > @sPitDate  THEN 'Y' ELSE 'N' END AS IsNextShiftCheckIn, -- updated on 27/05/2019
		pt.IsEnableContact,
		pt.CurrCode,
		pt.UpdBy,
		pt.UpdDT,
		pt.ContactType
	FROM dbo.PitTran pt
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pt.AgentCodeIn
	LEFT JOIN dbo.TelebetTran tt
		ON tt.AdmissionID = pt.AdmissionID
		AND tt.AdmissionID <> 0
	WHERE 
		pt.CompNo = @sCompNo
		AND pt.CageCodeIn = @sCageCodeIn
		AND (@sLineGrp = '' OR @sLineGrp = ma.wLineGrp OR @sLineGrp = ma.wViewGrp)
		--AND pt.RecStatus <> 'D'
		AND (
			pt.RecStatus = 'A' 
			AND (
				pt.CheckInDT <= @sShiftEndTime -- 個更完結前入場
				OR pt.IsNextShiftCheckIn = 'Y' AND pt.PitDate = @sPitDate)
			OR (pt.RecStatus = 'T' AND 
				((pt.CheckOutDT >= @sShiftStartTime AND pt.CheckOutDT <= @sShiftEndTime) -- 當日離場
				OR (pt.CheckInDT <= @sShiftStartTime AND pt.CheckOutDT > @sShiftEndTime) -- 已離場 + 當日在場
				OR (pt.CheckInDT >= @sShiftStartTime AND pt.CheckInDT <= @sShiftEndTime) -- 已離場 + 當日入場
				OR (pt.IsNextShiftCheckOut = 'Y' AND pt.CheckOutPitDate = @sPitDate)	-- 已離場 + 跨更離場, added on 27/05/2019
					)
				)
			)

	INSERT INTO #sAgentRollLst
	(
	    AgentCodeIn,
	    RollTranNo,
		RollTranSection,
	    CardCode,
	    CurrCode,
	    AgentTranType,
	    RefNoOperate,
	    RefNoBPlay,
	    TelBetSessionID,
	    IsHighlyValued,
	    OnSiteContactBy,
	    FollowBy,
	    RollTranStatus,
	    RollTranStatusSMS,
	    PlayType,
	    LastUpdBy,
	    LastUpdDT,
	    Ratio,
		RollDateTime,
		CustWinLoss,
		SetType,
		ATARefNo
	)
	SELECT 
		DISTINCT
		ert.wAgentCodeIn,
		ert.wTranNo,
		ISNULL(ertd.wSection, 1),
		ISNULL(ert.wCardCode, ''),
		ert.wCurrCode,
		(CASE WHEN ISNULL(ert.wRefNoOperate, '') <> '' THEN 'Y' WHEN ISNULL(ert.wRefNoBPlay, '') <> '' THEN 'B' WHEN ISNULL(ert.wCurrCode, '') = 'CNY' THEN 'R' ELSE '' END),
		ISNULL(ert.wRefNoOperate, ''),
		ISNULL(ert.wRefNoBPlay, ''),
		ISNULL(ert.wTelbSessionID, 0),
		ISNULL(mai.wValue, 'N'),
		ISNULL(emcn.wOnSiteContactBy, 0),		
		ISNULL(emcn.wFollowBy, 0),
		ert.wStatus,
		ISNULL(ert.wStatus_SMS, ''),
		ert.wPlayType,
		ert.wUpdBy,
		ert.wUpdDt,
		0,
		ert.wInDateTime,
		ert.wCustWinLoss,
		'NORM',
		ISNULL(erc.wRefNo,'') AS ATARefNo -- added on 10/01/2020
	FROM RollsMary.dbo.eRollTran ert
	LEFT JOIN RollsMary.dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	INNER JOIN #sPitTranList sptl
		ON ert.wTranNo = sptl.RollTranNo
	INNER JOIN Rollsmary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ert.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.eMDContactNotes emcn
		ON emcn.wRollTranNo = ert.wTranNo
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai
		ON mai.wAgentCodeIn = ert.wAgentCodeIn
		AND mai.wType = 'HIGHLY_VALUED'
	LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd -- added on 10/01/2020
		ON ert.wTranNo = ercd.wRefNo
	    AND ercd.wType = 'ROLLING'
	    AND ercd.wStatus = 'O'
	LEFT JOIN RollsMary.dbo.eRollingCentre erc
		ON erc.wBatchGuid = ercd.wBatchGuid
	WHERE 
		ert.wCompNo = @sCompNo
		AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn OR @sCompNo IN (10,54) )  -- OP ##29169 [柬埔寨西港] & [柬埔寨西港2] 帳房開數都統一開到 [柬埔寨西港] 場面管理V3上面(星2,西港2)
		--AND (CHARINDEX(ma.wLineGrp, @sPlaceExcludeLineGrp) <= 0);

		
	;WITH cteMaxSeq AS (
	SELECT  
		ertd.wTranNo,
		MAX(ertd.wSeqNo) AS wSeqNo,
		MAX(ertd.wSection) AS wSection
	FROM #sAgentRollLst sarl
	INNER JOIN RollsMary.dbo.eRollTranDtl ertd
		ON ertd.wTranNo = sarl.RollTranNo
	GROUP BY 
		ertd.wTranNo
	),
	cteRollSetType AS (
		SELECT 
			ertd.wTranNo AS RollTranNo,
			--客人List果到, 要改做:做過1次以上既Rolling, 而最後果次Rolling係加彩先會有黃色highlight 20171101
			CASE WHEN cms.wSeqNo > 1 THEN ertd.wSetType ELSE 'NORM' END AS SetType
		FROM RollsMary.dbo.eRollTranDtl ertd
		INNER JOIN cteMaxSeq cms
			ON cms.wTranNo = ertd.wTranNo
			AND cms.wSeqNo = ertd.wSeqNo
	)	
	UPDATE sa 
	SET 
		sa.SetType = crst.SetType,
		RollTranStatusSMS = CASE WHEN sa.RollTranSection = cm.wSection THEN sa.RollTranStatusSMS ELSE 'C' END
	FROM #sAgentRollLst sa
	INNER JOIN cteRollSetType crst
		ON crst.RollTranNo = sa.RollTranNo
	INNER JOIN cteMaxSeq cm
		ON cm.wTranNo = sa.RollTranNo

	INSERT INTO #sPitTranLastUpdateList
	(
	    PitTranRID,
	    UpdBy,
	    UpdDT,
	    PitPadStaffCName,
	    PitPadUpdBy
	)
	SELECT 		
		ptsms.PitTranRID,
		ptsms.UpdBy,
		ptsms.UpdDT,
		'',
		0 
	FROM dbo.PitTranSMS ptsms
	INNER JOIN #sPitTranList sptl 
		ON sptl.PitTranRID = ptsms.PitTranRID
	WHERE 
		ptsms.RecStatus = 'A'

	;WITH ctePitPadUsr AS (
		SELECT 
			pts.PitTranRID,
			MAX(pts.CrtTimestamp) AS CrtTimestamp
		FROM dbo.PitTranSMS pts
		INNER JOIN #sPitTranList sptl 
			ON sptl.PitTranRID = pts.PitTranRID
		WHERE 
			pts.InputType = 'PITPAD'
		GROUP BY
			pts.PitTranRID
	)
	UPDATE sptlul
	SET 
		sptlul.PitPadUpdBy = pts.UpdBy,
		sptlul.PitPadStaffCName = mu.wCName
	FROM dbo.PitTranSMS pts
	INNER JOIN ctePitPadusr ppu
		ON ppu.PitTranRID = pts.PitTranRID
		AND ppu.CrtTimestamp = pts.CrtTimestamp
	INNER JOIN #sPitTranLastUpdateList sptlul
		ON sptlul.PitTranRID = ppu.PitTranRID
	INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = pts.UpdBy
    
	-- 拎賭枱資料
	INSERT INTO #sPitTranSeat
	(
	    PitTranRID,
	    TableRID,
	    TableCName
	)
	SELECT 
		DISTINCT
		pts.PitTranRID,
		pts.TableRID,
		mt.wTableCName + ' (' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')'
	FROM dbo.PitTranSeat pts
	INNER JOIN #sPitTranList sptl
		ON sptl.PitTranRID = pts.PitTranRID
	INNER JOIN RollsMary.dbo.mTable mt
		ON mt.RowID = pts.TableRID
		AND mt.wCompNo = @sCompNo
		AND mt.wCageCodeIn = @sCageCodeIn
	WHERE 
		pts.RecStatus IN ('A', 'P')

	/*
		CAPITAL :
		(計M)								(計C)								(計NN)
		M		- M							C		- C							CH		- 泥
		SM		- 存M						WC		- WC
		WKM		- 工作碼(M)					CC		- 卡C
											CA		- 現	
											CCRD	- 碌卡
											WKC		- 工作碼(卡C)
	*/

	INSERT INTO #sAllPitTranCapital 
	( 
		PitTranRID ,
	    RecType ,
	    Amt,
		AmtType,
		LeaveAction ,
		CurrCode
	)
	SELECT 
		ptc.PitTranRID,
		ptc.RecType,
		ptc.Amt,
		ptc.AmtType,
		ptc.LeaveAction,
		spt.CurrCode
	FROM dbo.PitTranCapital ptc
	INNER JOIN #sPitTranList spt 
		ON ptc.PitTranRID = spt.PitTranRID
	WHERE ptc.RecStatus = 'A'


	;WITH cteCapitalRemark AS (		
		SELECT
			slptc.PitTranRID,
			slptc.Amt,
			CAST(FORMAT(slptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '')  AS AmtDisplay
		FROM #sAllPitTranCapital slptc
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = slptc.PitTranRID
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = slptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE slptc.RecType = 'CAPITAL'
	)			
	INSERT INTO #sPitCapital
	(
		PitTranRID,
		TotalCapitalAmt,
		CapitalDisplay
	)
	SELECT 
		clr.PitTranRID,
		SUM(clr.Amt),
		STRING_AGG(clr.AmtDisplay, ' + ') AS CustName_Display
	FROM cteCapitalRemark clr
	GROUP BY clr.PitTranRID

	;WITH cteLeaveRemark AS (
		SELECT
			slptc.PitTranRID,
			ISNULL(lui.Title, '') + CAST(FORMAT(slptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui2.Title, '')  AS AmtDisplay
		FROM #sAllPitTranCapital slptc
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = slptc.PitTranRID
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = slptc.LeaveAction
			AND lui.RecType = 'PIT_LEAVE_ACTION'
		LEFT JOIN dbo.LookUpItem lui2
			ON lui2.RecCode = slptc.AmtType
			AND lui2.RecType = 'PIT_LEAVE_TYPE'
		WHERE slptc.RecType = 'LEAVE'
	)
	INSERT INTO #sPitLeave
	(
	    PitTranRID,
	    LeaveDisplay
	)
	SELECT 
		clr.PitTranRID,
		STRING_AGG(clr.AmtDisplay, ' + ') AS CustName_Display
	FROM cteLeaveRemark clr
	GROUP BY clr.PitTranRID  


	-- 拎Rolling & WinLoss			
	;WITH cteTmpPitTranRoll AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			ptr.PitDate,
			ptr.Rolling,
			ptr.WinLoss,
			ptr.IsShiftSum
		FROM PitTranRoll ptr
		INNER JOIN #sPitTranList pt
			ON pt.PitTranRID = ptr.PitTranRID
		WHERE 
			ptr.PitDate = @sPitDate
	)
	INSERT INTO #sPitWinLoss
	(
		PitTranRID,
		PitDate,
		Rolling,
		WinLoss,
		IsShiftSum
	)
	SELECT 
		ptr.PitTranRID,
		ptr.PitDate,
		ptr.Rolling,
		ptr.WinLoss,
		ptr.IsShiftSum
	FROM cteTmpPitTranRoll ptr
	WHERE 
		ptr.RowNum = 1


	INSERT INTO #sPitCustTmpList
	(
		PitTranRID,
		CustType,
		ReferRID,
		CustName,
		CustNickName,
		CustName_Display,
		MemberCodeID
	)
	SELECT 
		ptc.PitTranRID,
		ptc.CustType,
		ptc.ReferRID,
		ptc.CustName,
		ptc.NickName AS CustNickName,
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN ' (' + ptc.NickName + ')' ELSE '' END AS CustName_Display,
		''
	FROM dbo.PitTranCust ptc
	INNER JOIN #sPitTranList sptl
	ON sptl.PitTranRID = ptc.PitTranRID;


	-- 拎戶主, 幕老, 伙記名
	UPDATE spctl
	SET spctl.CustName = ma.wCName,
		spctl.CustNickName = ma.wNickName,
		CustName_Display = ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType IN ( 'OWNER', 'BOSS', 'AUTH' );

	-- 電投
	UPDATE spctl
	SET spctl.CustName = mc.wTelbCustomerID,
		spctl.CustNickName = mc.wCustCName,
		CustName_Display = mc.wTelbCustomerID + CASE WHEN mc.wCustCName <> '' THEN ' (' + mc.wCustCName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON mc.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType = 'TELBCUST'

	-- 拎實名客人
	UPDATE spctl
	SET spctl.CustName = c.CustName,
		spctl.CustNickName = c.NickName,
		CustName_Display = c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')'	ELSE ''	END,
		spctl.MemberCodeID = ISNULL(cmc.MemberCodeID, '')
	FROM #sPitCustTmpList spctl
	INNER JOIN dbo.Customer c
		ON spctl.ReferRID = c.RowID
	LEFT JOIN dbo.CustomerMemberClub cmc ON cmc.CustomerRID = spctl.ReferRID
	WHERE 
		spctl.CustType = 'CUST';
	
	INSERT INTO #sPitCustList
	(
		PitTranRID,
		CustType,
		CustName_Display,
		MemberCodeID
	)
	SELECT 		
		spctl.PitTranRID,
		spctl.CustType,
		STRING_AGG(spctl.CustName_Display,  N'、 ') AS CustName_Display,
		spctl.MemberCodeID
	FROM #sPitCustTmpList spctl
	GROUP BY 
		spctl.PitTranRID,
		spctl.CustType,
		spctl.MemberCodeID


	--計LastTableAmt = 上更tableamt+本更capitalAMT 
	DECLARE @sPrePitDate DATE
	SELECT TOP 1 @sPrePitDate = pts.PitDate 	
	FROM dbo.PitShift pts
	WHERE 
		pts.CompNo = @sCompNo 
		AND pts.CageCodeIn = @sCageCodeIn 
		AND pts.PitDate < @sPitDate
	ORDER BY pts.PitDate DESC

		
	INSERT INTO #sCurrCapitalAmt
	(
		PitTranRID,
		CapitalAmt
	)
	SELECT 
		pc.PitTranRID,
		SUM(pc.Amt) 
	FROM dbo.PitTranCapital pc
	INNER JOIN #sPitTranList spl 
		ON spl.PitTranRID = pc.PitTranRID	
	WHERE  
		spl.CompNo = @sCompNo 
		AND spl.CageCodeIn = @sCageCodeIn 
		AND pc.RecType = 'CAPITAL' 
		AND pc.RecStatus = 'A'
		AND pc.PitDate = @sPitDate
	GROUP BY pc.PitTranRID

	;WITH cteShiftSum AS (
		SELECT  
			ROW_NUMBER() OVER (PARTITION BY ptr.PitTranRID ORDER BY ptr.CrtTimestamp DESC, ptr.RowID DESC) AS RowNum,
			ptr.PitTranRID,
			ptr.TableAmt
		FROM dbo.PitTranRoll ptr
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = ptr.PitTranRID
		WHERE 
			ptr.PitDate = @sPrePitDate
			AND ptr.IsShiftSum = 'Y'
	)
	INSERT INTO #sPrevTableTAmt
	(
		PitTranRID,
		TableAmt
	)
	SELECT  
		ptr.PitTranRID,
		ptr.TableAmt
	FROM cteShiftSum ptr	
	WHERE 
		ptr.RowNum = 1


	--入場客人
	INSERT INTO #sDataList
	(
	    PitTranRID,
	    AgentCodeIn,
	    CardCode,
	    AuthName,
	    PitStatus,
	    TableCName,
	    CustomerName,
	    CheckInDT,
	    CheckOutDT,
	    CapitalDisplay, -- updated on 09/08/2019
	    LeaveDisplay,
	    AgentTranType,
	    Remark,
	    SMSRemark,
	    CurrCode,
	    TotalCapitalAmt,
	    Rolling,
	    WinLoss,
	    RollTranStatus,
	    RollTranStatusSMS,
	    RollTranNo,
		RollTranSection,
	    TelBetSessionID,
	    OnSiteContactBy,
	    FollowBy,
	    PitPadStaffCName,
	    PitPadUpdBy,
	    RefNoOperate,
	    RefNoBPlay,
	    MemberCodeID,
	    LastTableAmt,
	    PlayType,
	    Ratio,
	    LastUpdBy,
	    LastUpdDT,
	    LastTableAmtDisplay,
		IsLockSMS,
		CustWinLoss,
		SetType,
		PitDate, -- added on 27/05/2019
		IsNextShiftCheckIn, -- added on 27/05/2019
		PitContactRID,
		IsEnableContact,
		ATARefNo, -- added on 10/01/2020
		ProgramCentreRID, -- added on 17/01/2020
		ProgramRefNo, -- added on 17/01/2020
		ProgramDisplay, -- added on 30/01/2020
		ContactType,
	    Seq
	)
	SELECT 
		sptl.PitTranRID,
		sptl.AgentCodeIn,
		ISNULL(sarl.CardCode, ''),
		CASE WHEN ISNULL(spcl.CustName_Display, '') = '' THEN '' ELSE spcl.CustName_Display END,
		sptl.PitStatus,
		ISNULL(spts.TableCName, ''),
		ISNULL(spclc.CustName_Display, ''),
		sptl.CheckInDT,
		sptl.CheckOutDT,
		CASE WHEN  sptl.OperateType = 'OP' THEN  N'營運 ' + ISNULL(spc.CapitalDisplay, '')	
			 WHEN  sptl.OperateType = 'EXOP' THEN N'私營 ' + ISNULL(spc.CapitalDisplay, '')
			 ELSE ISNULL(spc.CapitalDisplay, '') END AS CapitalDisplay, 
		ISNULL(spl.LeaveDisplay, '') AS LeaveDisplay,
		ISNULL(sarl.AgentTranType, '') AS AgentTranType,
		sptl.Remark,
		sptl.SMSRemark,
		ISNULL(sarl.CurrCode, '') AS CurrCode,
		ISNULL(spc.TotalCapitalAmt, 0),
		ISNULL(spwl.Rolling, 0),
		ISNULL(spwl.WinLoss, 0),
		ISNULL(sarl.RollTranStatus, '') AS RollTranStatus,
		ISNULL(sarl.RollTranStatusSMS, '') AS RollTranStatusSMS,
		sptl.RollTranNo,
		ISNULL(sptl.RollTranSection, 0) AS RollTranSection,
		ISNULL(sarl.TelBetSessionID, 0) AS TelBetSessionID,
		ISNULL(sarl.OnSiteContactBy, 0) AS OnSiteContactBy,
		ISNULL(sarl.FollowBy, 0) AS FollowBy,
		ISNULL(slu.PitPadStaffCName, '') AS PitPadStaffCName,
		ISNULL(slu.PitPadUpdBy, 0) AS PitPadUpdBy,
		ISNULL(sarl.RefNoOperate, '') AS RefNoOperate,
		ISNULL(sarl.RefNoBPlay, '') AS RefNoBPlay,
		ISNULL(spclc.MemberCodeID, '') AS MemberCodeID,
		ISNULL(pta.TableAmt,0) + ISNULL(scca.CapitalAmt,0) AS LastTableAmt,
		sptl.PlayType,
		ISNULL(sarl.Ratio, 0) AS Ratio,
		ISNULL(slu.UpdBy, sptl.UpdBy) AS LastUpdBy,
		ISNULL(slu.UpdDT, sptl.UpdDT) AS LastUpdDT,
		FORMAT((ISNULL(pta.TableAmt,0)/10000), '0.####') + ' + ' + FORMAT((ISNULL(scca.CapitalAmt,0)/10000) , '0.####'),
		sptl.IsLockSMS,
		sarl.CustWinLoss,
		ISNULL(sarl.SetType, ''),
		sptl.PitDate, -- added on 27/05/2019
		sptl.IsNextShiftCheckIn, -- added on 27/05/2019
		ISNULL(pc.RowID, 0),
		sptl.IsEnableContact,
		ISNULL(sarl.ATARefNo, ''),
		ISNULL(pcd.ProgramCentreRID, 0) AS ProgramCentreRID, -- added on 17/01/2020
		ISNULL(pcen.RefNo,'')  AS ProgramRefNo, -- added on 17/01/2020 , updated on 20/01/2020
		ISNULL(p.ProgramName, N'') + 
		CASE WHEN pcen.CustType = 'OWNER' THEN  N' 戶主'
			WHEN pcen.CustType = 'BOSS' THEN  N' 幕老'
			WHEN pcen.CustType IN ('CUST','WALKIN') THEN N' ' + ISNULL(pcen.CustName, N'') 
			ELSE N''
			END 
		AS ProgramDisplay, -- added on 30/01/2020
		sptl.ContactType,
		CASE WHEN ISNULL(sarl.RollTranStatusSMS, '') = 'C' THEN 99 ELSE CASE WHEN sptl.PitStatus = 'P' THEN 21 ELSE 23 END - CASE WHEN sarl.IsHighlyValued = 'Y' THEN 10 ELSE 0 END END AS Seq
		
	FROM #sPitTranList sptl
	LEFT JOIN #sAgentRollLst sarl
		ON sarl.AgentCodeIn = sptl.AgentCodeIn
		AND sarl.RollTranNo = sptl.RollTranNo
		AND sarl.RollTranSection = sptl.RollTranSection
	LEFT JOIN #sPitTranSeat spts
		ON spts.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitCustList spcl
		ON spcl.PitTranRID = sptl.PitTranRID
		AND spcl.CustType IN ('OWNER', 'BOSS', 'AUTH')
	LEFT JOIN #sPitCustList spclc
		ON sptl.PitTranRID = spclc.PitTranRID
		AND ((sptl.AgentType = 'AGENT' AND spclc.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
			OR sptl.AgentType = 'GAMBLERS' AND spclc.CustType IN ('OWNER', 'BOSS', 'TELBCUST')) 
	LEFT JOIN #sPitCapital spc
		ON spc.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitLeave spl
		ON spl.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitWinLoss spwl
		ON spwl.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sCurrCapitalAmt scca
		ON scca.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPrevTableTAmt pta
		ON pta.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitTranLastUpdateList slu
		ON slu.PitTranRID = sptl.PitTranRID
	LEFT JOIN dbo.PitContact pc
		ON pc.PitTranRID = sptl.PitTranRID AND pc.RecStatus = 'A'
	LEFT JOIN dbo.ProgramCentreDtl pcd -- added on 17/01/2020
		ON sptl.PitTranRID = pcd.RefRID AND pcd.RecType = 'PIT'
	LEFT JOIN dbo.ProgramCentre pcen
		ON pcd.ProgramCentreRID = pcen.RowID
	LEFT JOIN dbo.Program p
		ON p.RowID = pcen.ProgramRID

	INSERT INTO #sSuspendList
	(
	    RollTranNo
	)
	SELECT 
		ert.wTranNo
	FROM Rollsmary.dbo.eRollingCentreDtl rcd
	INNER JOIN Rollsmary.dbo.eRollTran ert
		ON ert.RowID = rcd.wRefNo
	WHERE 
		wType = 'R_SUSPEND'
		AND rcd.wStatus = 'O'
		AND rcd.wCompNo = @sCompNo
		AND (rcd.wCageCodeIn = @sCageCodeIn OR @sCompNo IN (54,10))


	UPDATE sdl SET sdl.RollTranStatus = 'S'
	FROM #sDataList sdl
	INNER JOIN #sSuspendList sl
		ON sl.RollTranNo = sdl.RollTranNo

	;WITH cteRollTranSectionList AS (
		SELECT 
			sarl.RollTranNo, MAX(ertds.wSection) AS MaxRollTranSection
		FROM RollsMary.dbo.eRollTranDtlSection ertds
		INNER JOIN #sAgentRollLst sarl
			ON ertds.wTranNo = sarl.RollTranNo
		GROUP BY sarl.RollTranNo
	)
	UPDATE sdl SET sdl.RollTranStatus = 'C'
	FROM #sDataList sdl
	LEFT JOIN cteRollTranSectionList crsl
		ON crsl.RollTranNo = sdl.RollTranNo
		AND crsl.MaxRollTranSection = sdl.RollTranSection
	WHERE 
		crsl.RollTranNo IS NULL
		AND sdl.RollTranNo <> ''

	-- 轉碼卡入場客人
	IF @sIsBackDay = 'N' BEGIN
		;WITH cteMaxRollSection AS (
			SELECT 
				ert.wTranNo AS RollTranNo,
				Max(ertd.wSection) AS RolltranSection,
				Max(ertds.wSection) AS MaxSection
			FROM RollsMary.dbo.eRollTran ert
			INNER JOIN RollsMary.dbo.eRollTranDtl ertd
				ON ertd.wTranNo = ert.wTranNo
			LEFT JOIN Rollsmary.dbo.eRollTranDtlSection ertds
				ON ertds.wTranNo = ertd.wTranNo
			INNER JOIN Rollsmary.dbo.mAgent ma
				ON ma.wAgentCodeIn = ert.wAgentCodeIn				
			WHERE 
				ert.wCompNo = @sCompNo
				AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn OR @sCompNo IN(10,54)) -- OP ##29169 [柬埔寨西港] & [柬埔寨西港2] 帳房開數都統一開到 [柬埔寨西港] 場面管理V3上面(星2,西港2)
				AND (@sLineGrp = '' OR @sLineGrp = ma.wLineGrp OR @sLineGrp = ma.wViewGrp)
				AND (ISNULL(ert.wStatus_SMS, '') = '' OR ISNULL(ert.wStatus_Place, '') = '')
				AND 
					--(
					ert.wStatus = 'O'
					--OR (ert.wStatus = 'C' AND ert.wOutDateTime >= DATEADD(HOUR, -1, @sNow))) --離左埸但KEEP多一個鐘		
			GROUP BY ert.wTranNo
		), cteRollTran AS (
			SELECT 
				DISTINCT
				ert.wAgentCodeIn AS AgentCodeIn,
				ert.wTranNo AS RollTranNo,
				ertd.RolltranSection AS RolltranSection,
				ert.wInDateTime AS RollDateTime,
				ert.wCardCode AS CardCode,
				ert.wShowType AS ShowType,
				ISNULL(ert.wRefNoOperate, '') AS RefNoOperate,
				ISNULL(ert.wRefNoBPlay, '') AS RefNoBPlay,
				ISNULL(ert.wTelbSessionID, 0) AS TelBetSessionID,
				ert.wCurrCode AS CurrCode,
				ert.wChipCode AS ChipCode,
				ISNULL(ert.wPlayType, '') AS PlayType,
				ert.wFxRate AS FxRate,
				(CASE WHEN ISNULL(ert.wRefNoOperate,'') <> '' THEN 'Y' WHEN ISNULL(ert.wRefNoBPlay,'') <> '' THEN 'B' WHEN ISNULL(ert.wCurrCode,'') = 'CNY' THEN 'R' ELSE '' END) AS AgentTranType,
				ISNULL(mai.wValue, 'N') AS IsHighlyValued,
				ISNULL(mai2.wValue, 'N') AS IsStar,
				ISNULL(emcn.wOnSiteContactBy, 0) AS OnSiteContactBy,
				ISNULL(emcn.wFollowBy, 0) AS FollowBy,
				ert.wStatus AS RollTranStatus,
				ISNULL(ert.wStatus_SMS, '') AS RollTranStatusSMS,
				ert.wUpdBy AS LastUpdBy,
				ert.wUpdDt AS LastUpdDT,
				ert.wCustWinLoss,
				ISNULL(erc.wRefNo, '') AS ATARefNo,
				ISNULL(pcd.ProgramCentreRID, 0) AS ProgramCentreRID, -- added on 17/01/2020
				ISNULL(pcen.RefNo, '') AS ProgramRefNo, -- added on 17/01/2020
				ISNULL(p.ProgramName, N'') + 
				CASE WHEN pcen.CustType = 'OWNER' THEN  N' 戶主'
					WHEN pcen.CustType = 'BOSS' THEN  N' 幕老'
					WHEN pcen.CustType IN ('CUST','WALKIN') THEN N' ' + ISNULL(pcen.CustName, N'') 
					ELSE N''
					END 
				AS ProgramDisplay -- added on 30/01/2020
			FROM RollsMary.dbo.eRollTran ert
			INNER JOIN cteMaxRollSection ertd
				ON ertd.RollTranNo = ert.wTranNo
			INNER JOIN Rollsmary.dbo.mAgent ma
				ON ma.wAgentCodeIn = ert.wAgentCodeIn
			LEFT JOIN #sSuspendList sl 
				ON ert.RowID = sl.RollTranNo
			LEFT JOIN RollsMary.dbo.eMDContactNotes emcn
				ON emcn.wRollTranNo = ert.wTranNo
			LEFT JOIN RollsMary.dbo.mAgentIdentity mai
				ON mai.wAgentCodeIn = ert.wAgentCodeIn
				AND mai.wType = 'HIGHLY_VALUED'
			LEFT JOIN RollsMary.dbo.mAgentIdentity mai2
				ON mai2.wAgentCodeIn = ert.wAgentCodeIn
				AND mai2.wType = 'STAR'
			LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd -- added on 10/01/2020
				ON ert.wTranNo = ercd.wRefNo
				AND ercd.wType = 'ROLLING'
				AND ercd.wStatus = 'O'
			LEFT JOIN RollsMary.dbo.eRollingCentre erc
				ON erc.wBatchGuid = ercd.wBatchGuid
			LEFT JOIN dbo.ProgramCentreDtl pcd -- added on 17/01/2020
				ON ert.wTranNo = pcd.RefNo -- updated on 02/02/2020
			LEFT JOIN dbo.ProgramCentre pcen -- added on 17/01/2020
				ON pcd.ProgramCentreRID = pcen.RowID
				AND pcd.RecType = 'ROLLING'
			LEFT JOIN dbo.Program p
				ON p.RowID = pcen.ProgramRID
			WHERE 				
				sl.RollTranNo IS NULL --以防做左暫離既record出現在此轉碼卡入場客人LIST
		)
		INSERT INTO #sDataList
		(
			PitTranRID,
			AgentCodeIn,
			CardCode,
			AuthName,
			PitStatus,
			TableCName,
			CustomerName,
			CheckInDT,
			CheckOutDT,
			CapitalDisplay,
			LeaveDisplay,
			AgentTranType,
			Remark,
			SMSRemark,
			CurrCode,
			TotalCapitalAmt,
			Rolling,
			WinLoss,
			RollTranStatus,
			RollTranStatusSMS,
			RollTranNo,
			RolltranSection,
			TelBetSessionID,
			OnSiteContactBy,
			FollowBy,
			PitPadStaffCName,
			PitPadUpdBy,
			RefNoOperate,
			RefNoBPlay,
			MemberCodeID,
			LastTableAmt,
			PlayType,
			Ratio,
			LastUpdBy,
			LastUpdDT,
			LastTableAmtDisplay,
			IsLockSMS,
			CustWinLoss,
			SetType,
			PitDate, -- added on 27/05/2019
			IsNextShiftCheckIn, -- added on 27/05/2019
			PitContactRID,
			IsEnableContact,
			ATARefNo,
			ProgramCentreRID, -- added on 17/01/2020
			ProgramRefNo, -- added on 17/01/2020
			ProgramDisplay, -- added on 30/01/2020
			ContactType, -- added on 30/01/2020
			Seq
		)
		SELECT 
			0 AS PitTranRID,
			sarl.AgentCodeIn,
			sarl.CardCode,
			'' AS AuthName,
			'' AS PitStatus,
			'' AS TableCName,
			'' AS CustomerName,
			sarl.RollDateTime AS CheckInDT,
			NULL AS CheckOutDT,
			'' AS CapitalDisplay,
			'' AS LeaveDisplay,
			sarl.AgentTranType AS AgentTranType,
			'' AS Remark,
			'' AS SMSRemark,
			sarl.CurrCode AS CurrCode,
			0 AS TotalCapitalAmt,
			0 AS Rolling,
			0 AS WinLoss,
			sarl.RollTranStatus,
			sarl.RollTranStatusSMS,
			sarl.RollTranNo,
			sarl.RolltranSection,
			sarl.TelBetSessionID AS TelBetSessionID,
			sarl.OnSiteContactBy AS OnSiteContactBy,
			sarl.FollowBy,
			'',
			0,
			sarl.RefNoOperate,
			sarl.RefNoBPlay,
			'' AS MemberCodeID,
			0 AS LastTableAmt,
			ISNULL(sarl.PlayType, '') AS PlayType,
			0, 
			sarl.LastUpdBy,
			sarl.LastUpdDT,
			'',
			'N',		
			sarl.wCustWinLoss,
			'NORM',
			'' AS PitDate,  -- added on 27/05/2019
			'N', -- added on 27/05/2019
			0,
			'N',
			sarl.ATARefNo,
			sarl.ProgramCentreRID, -- added on 17/01/2020
			sarl.ProgramRefNo, -- added on 17/01/2020
			sarl.ProgramDisplay, -- added on 30/01/2020
			'' AS ContacType, -- added on 30/01/2020
			1 - CASE WHEN sarl.IsHighlyValued = 'Y' THEN 1 ELSE 0 END
		FROM cteRollTran sarl
		LEFT JOIN #sPitTranList sptl
			ON sptl.AgentCodeIn = sarl.AgentCodeIn
			AND sptl.RollTranNo = sarl.RollTranNo
			AND sptl.RollTranSection = sarl.RolltranSection
		WHERE 
			sptl.PitTranRID IS NULL

	END

	
	-- update Ratio
	;WITH cteBPlayRefNo AS (
		SELECT RefNoBPlay
		FROM #sDataList sdl
		GROUP BY sdl.RefNoBPlay
	), cteBplayDetail AS (
		SELECT 
			ebpt.wRefNo,
			SUM(ebpta.wRatio) AS wRatio
		FROM cteBPlayRefNo sdl
		INNER JOIN RollsMary.dbo.eBPlayTran ebpt
			ON sdl.RefNoBPlay = ebpt.wRefNo
		INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta
			ON ebpta.wBPlayTranRID = ebpt.RowID
			AND ebpta.wAgentCodeIn = ebpt.wAgentCodeIn
		WHERE 
			ebpta.wRatio > 0
		GROUP BY ebpt.wRefNo
	)
	UPDATE sdl 
	SET sdl.Ratio = cbd.wRatio 
	FROM #sDataList sdl
	INNER join cteBplayDetail cbd 
		ON cbd.wRefNo = sdl.RefNoBPlay

	INSERT INTO #sNoNeedContactDataList 
	( 
		PitTranRID ,
		AgentCodeIn,
		RollTranNo 
	)
	SELECT 
		PitTranRID ,
		AgentCodeIn,
		RollTranNo 
	FROM #sDataList
	WHERE IsEnableContact = 'N' AND PitTranRID != 0

	INSERT INTO #sCurrRate
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate
	)	
	SELECT 
		wCurr,
		wToCurr,		
		ISNULL(wFxRate,1) AS wFxRate
	FROM RollsMary.dbo.fnGetCurrListByDate('','HKD', @sNow)
	

	-- 500萬本金開工
	INSERT INTO #sPitNeedContactList 
	( 
		PitTranRID ,
		AgentCodeIn,
		RollTranNo 
	)
	SELECT 
		0,
		'',
		snncl.RollTranNo
	FROM #sNoNeedContactDataList snncl
	INNER JOIN #sAllPitTranCapital slptc
		ON slptc.PitTranRID = snncl.PitTranRID
		AND slptc.RecType = 'Capital'
	INNER JOIN #sCurrRate scr 
		ON scr.CurrCode = slptc.CurrCode
	GROUP BY 
        snncl.RollTranNo
	HAVING SUM(slptc.Amt * scr.FxRate) >= 5000000


	-- 最近旅程有投訴之客人
	INSERT INTO #sPitNeedContactList
	( 
		PitTranRID ,
		AgentCodeIn,
		RollTranNo 
	)
	SELECT 
		0,
		snncl.AgentCodeIn,
		''
	FROM CRM.dbo.eComplaint ec
	INNER JOIN Rollsmary.dbo.eTrip et
		ON et.wAgentCodeIn = ec.wAgentCodeIn
	INNER JOIN #sNoNeedContactDataList snncl
		ON ec.wAgentCodeIn = snncl.AgentCodeIn
	LEFT JOIN #sPitNeedContactList spncl
		ON spncl.AgentCodeIn = snncl.AgentCodeIn
	WHERE 
		ec.wStatus = 'A' 
		AND ec.wTranDt >= @sCheckDate
		AND @sCheckDate BETWEEN et.wStartDateTime AND et.wEndDateTime
		AND spncl.AgentCodeIn IS NULL

	--新開戶/當天生日
	INSERT #sPitNeedContactList 
	( 
		PitTranRID ,
		AgentCodeIn,
		RollTranNo 
	)
	SELECT DISTINCT snncl.PitTranRID , snncl.AgentCodeIn, '' 
	FROM #sNoNeedContactDataList snncl 
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = snncl.AgentCodeIn
	INNER JOIN #sDataList sdl
		ON sdl.PitTranRID = snncl.PitTranRID
	LEFT JOIN #sPitNeedContactList spncl
		ON spncl.AgentCodeIn = snncl.AgentCodeIn
    WHERE 
		ma.wType = 'AGENT'
		AND (
			ma.wCreateDate >= @sCheckDate 
			OR 
			(ma.wBirthDate IS NOT NULL
			AND 
			(DATEFROMPARTS(YEAR(sdl.CheckInDT), MONTH(ma.wBirthDate), DAY(ma.wBirthDate)) BETWEEN sdl.CheckInDT AND ISNULL(sdl.CheckOutDT, @sNow)
			OR 
			DATEFROMPARTS(YEAR(sdl.CheckOutDT), MONTH(ma.wBirthDate), DAY(ma.wBirthDate)) BETWEEN sdl.CheckInDT AND ISNULL(sdl.CheckOutDT, @sNow)
			)))
		AND spncl.AgentCodeIn IS NULL
	
	
	-- 批額戶口首次本廳(不限本金金額)
	;WITH cteFirstTime AS (
		SELECT snncl.RollTranNo
		FROM #sNoNeedContactDataList snncl
		LEFT JOIN #sPitNeedContactList spncl
			ON spncl.AgentCodeIn = snncl.AgentCodeIn
		INNER JOIN dbo.PitTran pt
			ON pt.AgentCodeIn = snncl.AgentCodeIn
		WHERE pt.CompNo = @sCompNo 
		AND pt.CageCodeIn = @sCageCodeIn
		AND	spncl.AgentCodeIn IS NULL 
		GROUP BY
			snncl.RollTranNo
			HAVING COUNT(*) = 1 
	)

	INSERT INTO #sPitNeedContactList 
	( 
		PitTranRID ,
		AgentCodeIn ,
		RollTranNo 
	)
	SELECT DISTINCT 0, '', cft.RollTranNo FROM cteFirstTime cft
	INNER JOIN Rollsmary.dbo.eRollTranDtl ertd
		ON cft.RollTranNo = ertd.wTranNo
	INNER JOIN Rollsmary.dbo.eRollTranDtlRatio ertdr
		ON ertdr.wReferRID = ertd.RowID
		AND ertdr.wRollTypeCode <> 'C'
		AND ertdr.wRollRatio > 0

	-- 禮遇或訂務 (戶口名稱變紅)
	-- OP# 36018 (10/01/2020)
	--條件

	--禮遇清單 (會籍部的禮遇還沒有被領取的) [需要做多一條新的API, sync 曬D 戶口有無禮遇既數據過來, 直接拿個個table]
	--送禮/特批管理 開場的那一天內 "00:00 開始 到現在 (用禮遇日期)"
	--有客人已經訂了貨物, 在進場的場館內已到貨 #35492  < 參考這個OP
	--有任何訂務 狀態是在 "處理中" / "進行中" (可以用行程內訂務的狀態)
	;WITH cteAgentBenefits AS(
		SELECT DISTINCT
		sdl.AgentCodeIn
		FROM #sDataList sdl
		INNER JOIN SUNERP_Warehouse.dbo.AgentBenefits ab
			ON sdl.AgentCodeIn = ab.AgentCodeIn
		WHERE
		(ab.CountUnused = -1
		OR 
		ab.CountUnused > 0)
		AND 
		ab.RecStatus = 'A'
	), 
	cteAgentGift AS (
		SELECT DISTINCT
		sptl.AgentCodeIn
		FROM #sPitTranList sptl
		INNER JOIN CRM.dbo.eGift gt
			ON sptl.AgentCodeIn = gt.wReqAgentCodeIn
			   AND 
			   gt.wStatus = 'A'
			   AND 
			   gt.wType = '02'
			   
		WHERE 
		gt.wDate BETWEEN @sPitDate AND ISNULL(sptl.CheckOutPitDate, @sNowDate)  -- 如果未離場用@sNow
		AND
		gt.wCompNo = @sCompNo -- added on 13/02/2020
		AND
        gt.wCageCodeIn = @sCageCodeIn  -- added on 13/02/2020
	), 
	ctePurchase AS (
		SELECT 
		ep.wAgentCodeIn AS AgentCodeIn,
		SUM(ISNULL(es.wQty,0)) AS wQty
		FROM #sDataList sdl
		INNER JOIN CRM.dbo.ePurchase ep
			ON sdl.AgentCodeIn = ep.wAgentCodeIn
		INNER JOIN CRM.dbo.eStockInventory es
			ON es.wPurchaseRid = ep.RowID
		INNER JOIN CRM.dbo.mWarehouse mw 
			ON ep.wInWarehouseRid = mw.RowID
		INNER JOIN CRM.dbo.mServiceCounter ms
			ON ms.RowID = mw.wCounterRid AND ms.wRollexCompNo = @sCompNo
		WHERE
		ep.wPurchaseStatus = 'COMPLETE' --現存倉庫
		GROUP BY 
		ep.wAgentCodeIn
	), 
	cteAgentActivity AS (
		SELECT DISTINCT
			sdl.AgentCodeIn 
		FROM  #sDataList sdl
		INNER JOIN SUNERP_Warehouse.dbo.AgentActivity aa
		ON sdl.AgentCodeIn = aa.AgentCodeIn
		WHERE 
			aa.ActivityType = 'BOOKING' 
			AND aa.ShowStatus = 'INPROGRESS'
	)
	-- Output
	SELECT DISTINCT
		sdl.PitTranRID,
		sdl.AgentCodeIn,
		ma.wAgentCode_Display + sdl.CardCode + CASE WHEN ISNULL(sdl.RollTranSection, 0) != 0 THEN ' (' + CAST(sdl.RollTranSection AS VARCHAR(3)) + ')' ELSE '' END  + CASE WHEN ISNULL(sdl.ProgramCentreRID, 0) = 0 THEN '' ELSE ' - (' + sdl.ProgramRefNo + ')' END AS AgentCodeDisplay,
		ma.wCName AS AgentCName,
		sdl.AuthName,
		sdl.PitStatus,
		sdl.TableCName,
		sdl.CustomerName,
		sdl.CheckInDT,
		sdl.CheckOutDT,
		sdl.CapitalDisplay,
		sdl.LeaveDisplay,
		sdl.AgentTranType,
		sdl.Remark,
		sdl.SMSRemark,
		sdl.CurrCode,
		sdl.TotalCapitalAmt,
		sdl.Rolling,
		sdl.WinLoss,
		sdl.RollTranStatus,
		sdl.RollTranStatusSMS,
		sdl.RollTranNo,		
		sdl.TelBetSessionID,
		sdl.OnSiteContactBy,
		sdl.FollowBy,
		sdl.PitPadStaffCName,
		sdl.PitPadUpdBy,
		sdl.RefNoOperate,
		sdl.RefNoBPlay,
		sdl.MemberCodeID,
		sdl.LastTableAmt, -- add logic later
		sdl.CardCode,
		sdl.PlayType,
		ISNULL(lui.Title, '') AS PlayTypeDisplay,
		sdl.Ratio,
		sdl.LastUpdBy,
		ISNULL(mu.wCName, '') AS LastUpdByName,
		sdl.LastUpdDT,
		sdl.LastTableAmtDisplay,
		sdl.IsLockSMS,	
		sdl.CustWinLoss,
		sdl.SetType,
		sdl.PitDate, -- added on 27/05/2019
		sdl.IsNextShiftCheckIn, -- added on 27/05/2019
		sdl.PitContactRID,
		ISNULL(sdl.RollTranSection, 0) AS RollTranSection,
		CASE WHEN spncl.AgentCodeIn IS NOT NULL THEN 'Y' ELSE sdl.IsEnableContact END AS IsEnableContact,
		sdl.ATARefNo,
		CASE WHEN 
			(
				cab.AgentCodeIn IS NOT NULL
			OR
				cag.AgentCodeIn IS NOT NULL
			OR
				cp.AgentCodeIn IS NOT NULL
			OR
				caa.AgentCodeIn IS NOT NULL
			)
		THEN 'Y' ELSE 'N' END AS HasGift, -- added on 13/01/2020
		sdl.ProgramCentreRID,
		sdl.ProgramDisplay, -- updated on 30/01/2020
		sdl.ContactType,
		sdl.Seq
	FROM #sDataList sdl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = sdl.AgentCodeIn
	LEFT JOIN dbo.LookUpItem lui
		ON lui.RecCode = sdl.PlayType
		AND lui.RecType = 'PIT_PLAY_TYPE'
		AND lui.RecStatus = 'A'	
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = sdl.LastUpdBy
	LEFT JOIN #sPitNeedContactList spncl 
		ON (spncl.AgentCodeIn = '' OR spncl.AgentCodeIn = sdl.AgentCodeIn) AND (spncl.PitTranRID = 0 OR spncl.PitTranRID = sdl.PitTranRID) AND (spncl.RollTranNo = '' OR spncl.RollTranNo = sdl.RollTranNo)
	LEFT JOIN cteAgentBenefits cab -- added on 13/01/2020
		ON sdl.AgentCodeIn = cab.AgentCodeIn
	LEFT JOIN cteAgentGift cag -- added on 13/01/2020
		ON sdl.AgentCodeIn = cag.AgentCodeIn
	LEFT JOIN ctePurchase cp -- added on 13/01/2020
		ON sdl.AgentCodeIn = cp.AgentCodeIn AND cp.wQty > 0
	LEFT JOIN cteAgentActivity caa -- added on 13/01/2020
		ON sdl.AgentCodeIn = caa.AgentCodeIn

	ORDER BY 
		sdl.Seq, sdl.CheckInDT
	
	
	IF OBJECT_ID('tempdb..#sAgentRollLst') IS NOT NULL 
		DROP TABLE #sAgentRollLst

	IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
		DROP TABLE #sPitTranList

	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital

	IF OBJECT_ID('tempdb..#sDataList') IS NOT NULL 
		DROP TABLE #sDataList

	IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL 
		DROP TABLE #sPitCustTmpList

	IF OBJECT_ID('tempdb..#sPitCustList') IS NOT NULL 
		DROP TABLE #sPitCustList

	IF OBJECT_ID('tempdb..#sPitWinLoss') IS NOT NULL 
		DROP TABLE #sPitWinLoss

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
		DROP TABLE #sAgentLst

	IF OBJECT_ID('tempdb..#sPitTranSeat') IS NOT NULL 
		DROP TABLE #sPitTranSeat

	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL 
		DROP TABLE #sExcludeLineGrp

	IF OBJECT_ID('tempdb..#sLastUpdate') IS NOT NULL 
		DROP TABLE #sLastUpdate

	IF OBJECT_ID('tempdb..#sCurrCapitalAmt') IS NOT NULL 
		DROP TABLE #sCurrCapitalAmt

	IF OBJECT_ID('tempdb..#sPrevTableTAmt') IS NOT NULL 
		DROP TABLE #sPrevTableTAmt

	IF OBJECT_ID('tempdb..#sPitTranLastUpdateList') IS NOT NULL 
		DROP TABLE #sPitTranLastUpdateList
		
	IF OBJECT_ID('tempdb..#sPitLeave') IS NOT NULL 
		DROP TABLE #sPitLeave

	IF OBJECT_ID('tempdb..#sSuspendList') IS NOT NULL 
		DROP TABLE #sSuspendList	
	
	IF OBJECT_ID('tempdb..#sAllPitTranCapital') IS NOT NULL 
		DROP TABLE #sAllPitTranCapital	

	IF OBJECT_ID('tempdb..#sPitNeedContactList') IS NOT NULL 
		DROP TABLE #sPitNeedContactList	

	IF OBJECT_ID('tempdb..#sNoNeedContactDataList') IS NOT NULL 
		DROP TABLE #sNoNeedContactDataList			
	
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL 
		DROP TABLE #sCurrRate		
END

GO
