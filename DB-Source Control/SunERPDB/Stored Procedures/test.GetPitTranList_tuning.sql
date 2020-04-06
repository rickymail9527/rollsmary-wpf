SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetPitTranList_tuning] (
	/*
	版面：iPad場面平面圖客人List

	EXEC [spq].[GetPitTranList] 10, '1000000001', '2019-02-21'
	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = '',
	@pPitDate			DATE
)
AS
BEGIN
	SET NOCOUNT ON;

DECLARE @sCompNo INT = @pCompNo,
        @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
        @sPitDate DATE = @pPitDate;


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
		PlayTypeDisplay		NVARCHAR(20),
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
		Seq					INT
	)
		
	--CREATE TABLE #sAgentLst (
	--	AgentCodeIn			VARCHAR(14),
	--	AgentCodeDisplay	NVARCHAR(30),
	--	AgentCName			NVARCHAR(50),
	--)
	--CREATE CLUSTERED INDEX idx_sAgentLst ON #sAgentLst(AgentCodeIn)

	CREATE TABLE #sAgentRollLst (
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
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
		SetType				VARCHAR(5)
	)
	CREATE CLUSTERED INDEX idx_sAgentRollLst ON #sAgentRollLst(AgentCodeIn)

	CREATE TABLE #sPitTranList (
		PitTranRID			BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		AgentCodeIn			VARCHAR(14),
		PitDate				DATE,		-- added on 27/05/2019
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		RollTranNo			VARCHAR(14),		
		PitStatus			CHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500),
		AgentType			VARCHAR(15),
		PlayType			VARCHAR(10),
		AdmissionID			BIGINT,
		--IsLockSMS			VARCHAR(1),
		IsNextShiftCheckIn  CHAR(1),	-- added on 27/05/2019
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7)
	)
	CREATE CLUSTERED INDEX idx_sPitTranList ON #sPitTranList(PitTranRID)

	--CREATE TABLE #sPitTranSeat (
	--	PitTranRID			BIGINT,
	--	TableRID			BIGINT,
	--	TableCName			NVARCHAR(30)
	--)
	--CREATE CLUSTERED INDEX idx_sPitTranSeat ON #sPitTranSeat(PitTranRID)

	CREATE TABLE #sPitCapital (
		PitTranRID				BIGINT,
		TotalCapitalAmt			NUMERIC(18,4),
		CapitalDisplay			NVARCHAR(1000)
	)
	--CREATE CLUSTERED INDEX idx_sPitCapital ON #sPitCapital(PitTranRID)

	CREATE TABLE #sPitLeave (
		PitTranRID		BIGINT,		
		LeaveDisplay	NVARCHAR(2000)
	)
	--CREATE CLUSTERED INDEX idx_sPitLeave ON #sPitLeave(PitTranRID)

	CREATE TABLE #sPitWinLoss (
		PitTranRID			BIGINT,
		PitDate				DATE,
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		IsShiftSum			CHAR(1)
	)
	--CREATE CLUSTERED INDEX idx_sPitWinLoss ON #sPitWinLoss(PitTranRID)

	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
		CustNickName		NVARCHAR(50),
		CustName_Display	NVARCHAR(110),
		MemberCodeID		varchar(50)
	)
	--CREATE CLUSTERED INDEX idx_sPitCustTmpList ON #sPitCustTmpList(PitTranRID)

	CREATE TABLE #sPitTranLastUpdateList (		
		PitTranRID			BIGINT,		
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		PitPadStaffCName	NVARCHAR(200),
		PitPadUpdBy			BIGINT
	)
	--CREATE CLUSTERED INDEX idx_sPitTranLastUpdateList ON #sPitTranLastUpdateList(PitTranRID)
	
	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		CustName_Display	NVARCHAR(500),
		MemberCodeID		varchar(50)
	)
	--CREATE CLUSTERED INDEX idx_sPitCustList ON #sPitCustList(PitTranRID)

	DECLARE @sExcludeLineGrp TABLE (
		wPlaceExcludeLineGrp	NVARCHAR(10)
	)
				
	--CREATE TABLE #sCurrCapitalAmt (
	--	PitTranRID		BIGINT,
	--	CapitalAmt		NUMERIC(18,4)
	--)
	--CREATE CLUSTERED INDEX idx_sCurrCapitalAmt ON #sCurrCapitalAmt(PitTranRID)

	--CREATE TABLE #sPrevTableTAmt (
	--	PitTranRID		BIGINT,
	--	TableAmt		NUMERIC(18,4)
	--)
	--CREATE CLUSTERED INDEX idx_sPrevTableTAmt ON #sPrevTableTAmt(PitTranRID)

	DECLARE @sPlayTypeDisplay TABLE (
		PlayType			VARCHAR(10),
		PlayTypeDisplay		NVARCHAR(20)
	)

	DECLARE @sSuspendList TABLE (
		RollTranNo		VARCHAR(14)
	)

	DECLARE 
		@sShiftStartTime		DATETIME2(7),
		@sShiftEndTime			DATETIME2(7),
		@sPlaceExcludeLineGrp	NVARCHAR(10),
		@sIsBackDay				CHAR(1) = 'Y',
		@sCurShiftEndDT			DATETIME2(7)

	SELECT @sCurShiftEndDT = dbo.fnShiftCurrEndDT()  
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

	INSERT INTO @sExcludeLineGrp	
	EXEC Rollsmary.spq.GetPlaceExcludeLineGrp @pCompNo = @sCompNo,      -- int
                                @pCageCodeIn = @sCageCodeIn, -- varchar(14)
                                @pLineGrp = '',   -- nvarchar(10)
                                @pYearMth = ''     -- varchar(6)

	SELECT TOP 1 @sPlaceExcludeLineGrp = selg.wPlaceExcludeLineGrp FROM @sExcludeLineGrp selg

	INSERT INTO @sPlayTypeDisplay
	(
	    PlayType,
	    PlayTypeDisplay
	)
	SELECT RecCode, Title FROM dbo.LookUpItem WHERE RecType = 'PIT_PLAY_TYPE'

	SELECT 		
		@sShiftStartTime = ps.StartDT,
		@sShiftEndTime = ps.EndDT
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
		CheckInDT,
		CheckOutDT,
		RollTranNo,
		PitStatus,
		Remark,
		SMSRemark,
		AgentType,
		PlayType,
		AdmissionID,
		--IsLockSMS,
		IsNextShiftCheckIn,
		UpdBy,
		UpdDT
	)
	SELECT 
		pt.RowID,
		pt.CompNo,
		pt.CageCodeIn,
		pt.AgentCodeIn,
		pt.PitDate,
		pt.CheckInDT,
		pt.CheckOutDT,
		pt.RollTranNo,
		pt.RecStatus AS PitStatus,
		pt.Remark,
		pt.SMSRemark,
		pt.AgentType,
		pt.PlayType,
		pt.AdmissionID,
		--CASE WHEN tt.RowID IS NULL THEN 'N' ELSE 'Y' END,
		CASE WHEN pt.PitDate > @sPitDate  THEN 'Y' ELSE 'N' END AS IsNextShiftCheckIn, -- updated on 27/05/2019
		pt.UpdBy,
		pt.UpdDT
	FROM dbo.PitTran pt
	--LEFT JOIN dbo.TelebetTran tt
	--	ON tt.AdmissionID = pt.AdmissionID
	--	AND tt.AdmissionID <> 0
	WHERE 
		pt.CompNo = @sCompNo
		AND pt.CageCodeIn = @sCageCodeIn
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
		SetType
	)
	SELECT 
		DISTINCT
		ert.wAgentCodeIn,
		ert.wTranNo,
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
		''
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN #sPitTranList sptl
		ON ert.wTranNo = sptl.RollTranNo
	INNER JOIN Rollsmary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ert.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.eMDContactNotes emcn
		ON emcn.wRollTranNo = ert.wTranNo
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai
		ON mai.wAgentCodeIn = ert.wAgentCodeIn
		AND mai.wType = 'HIGHLY_VALUED'
	WHERE 
		ert.wCompNo = @sCompNo
		AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn OR @sCompNo IN (10,54) )  -- OP ##29169 [柬埔寨西港] & [柬埔寨西港2] 帳房開數都統一開到 [柬埔寨西港] 場面管理V3上面(星2,西港2)
		--AND (CHARINDEX(ma.wLineGrp, @sPlaceExcludeLineGrp) <= 0);

		
	;WITH cteMaxSeq AS (
	SELECT  
		ertd.wTranNo,
		MAX(ertd.wSeqNo) AS wSeqNo 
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
	UPDATE sa SET sa.SetType = crst.SetType
	FROM #sAgentRollLst sa
	INNER JOIN cteRollSetType crst
		ON crst.RollTranNo = sa.RollTranNo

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
	--INSERT INTO #sPitTranSeat
	--(
	--    PitTranRID,
	--    TableRID,
	--    TableCName
	--)
	--SELECT 
	--	DISTINCT
	--	pts.PitTranRID,
	--	pts.TableRID,
	--	mt.wTableCName + ' (' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')' AS TableCName
	--FROM dbo.PitTranSeat pts
	--INNER JOIN #sPitTranList sptl
	--	ON sptl.PitTranRID = pts.PitTranRID
	--INNER JOIN RollsMary.dbo.mTable mt
	--	ON mt.RowID = pts.TableRID
	--	AND mt.wCompNo = @sCompNo
	--	AND mt.wCageCodeIn = @sCageCodeIn
	--WHERE 
	--	pts.RecStatus IN ('A', 'P')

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
	-- 拎本金
	--;WITH cteCapitalAmt AS (
	--	SELECT 
	--		ptc.PitTranRID,
	--		SUM(CASE WHEN ptc.AmtType IN ( 'M', 'SM', 'WKM' ) AND ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) / 10000 AS CapitalAmt_M,
	--		SUM(CASE WHEN ptc.AmtType IN ( 'C', 'WC', 'CC', 'CA', 'CCRD', 'WKC' ) AND ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) / 10000 AS CapitalAmt_C,
	--		SUM(CASE WHEN ptc.AmtType = 'CH' AND ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) / 10000 AS CapitalAmt_NN
	--	FROM dbo.PitTranCapital ptc
	--	INNER JOIN #sPitTranList sptl
	--		ON sptl.PitTranRID = ptc.PitTranRID
	--	WHERE 
	--		ptc.RecStatus = 'A'
	--		AND ptc.RecType = 'CAPITAL'
	--	GROUP BY 
	--		ptc.PitTranRID
	--)
	;WITH cteCapitalRemark AS (		
		SELECT
			ptc.PitTranRID,
			ptc.Amt,
			CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '')  AS AmtDisplay
		FROM dbo.PitTranCapital ptc
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = ptc.PitTranRID
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'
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
		STUFF(
			(SELECT 
				clr2.AmtDisplay + N' + '
				FROM cteCapitalRemark clr2
				WHERE 
					clr2.PitTranRID = clr.PitTranRID
				FOR XML PATH (''))
				, 1, 0, '')  AS CustName_Display
	FROM cteCapitalRemark clr
	GROUP BY clr.PitTranRID

	UPDATE srll SET srll.CapitalDisplay = LEFT(srll.CapitalDisplay, LEN(srll.CapitalDisplay)-1)
	FROM #sPitCapital srll
	WHERE LEN(srll.CapitalDisplay) > 2


	;WITH cteLeaveRemark AS (
		SELECT
			ptc.PitTranRID,
			ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui2.Title, '')  AS AmtDisplay
		FROM dbo.PitTranCapital ptc
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = ptc.PitTranRID
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.LeaveAction
			AND lui.RecType = 'PIT_LEAVE_ACTION'
		LEFT JOIN dbo.LookUpItem lui2
			ON lui2.RecCode = ptc.AmtType
			AND lui2.RecType = 'PIT_LEAVE_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'LEAVE'
	)
	INSERT INTO #sPitLeave
	(
	    PitTranRID,
	    LeaveDisplay
	)
	SELECT 
		clr.PitTranRID,
		STUFF(
			(SELECT 
				clr2.AmtDisplay + N' + '
				FROM cteLeaveRemark clr2
				WHERE 
					clr2.PitTranRID = clr.PitTranRID
				FOR XML PATH (''))
				, 1, 0, '')  AS CustName_Display
	FROM cteLeaveRemark clr
	GROUP BY clr.PitTranRID

	UPDATE srll SET srll.LeaveDisplay = LEFT(srll.LeaveDisplay, LEN(srll.LeaveDisplay)-1)
	FROM #sPitLeave srll
	WHERE LEN(srll.LeaveDisplay) > 2

	SELECT @sIsBackDay = CASE WHEN pts.PitDate = @sPitDate THEN 'N' ELSE 'Y' END
	FROM  dbo.PitShift pts where pts.EndDT = @sCurShiftEndDT
	AND @sCompNo = pts.CompNo 
	AND @sCageCodeIn = pts.CageCodeIn  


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
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN	' (' + ptc.NickName + ')'	ELSE ''	END AS CustName_Display,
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
		DISTINCT
		spctl.PitTranRID,
		spctl.CustType,
		STUFF(
			(
				SELECT spctl2.CustName_Display + N'、 '
				FROM #sPitCustTmpList spctl2
				WHERE spctl2.PitTranRID = spctl.PitTranRID
					AND spctl2.CustType = spctl.CustType
				FOR XML PATH('')
			), 1, 0, '') AS CustName_Display,
			spctl.MemberCodeID
	FROM #sPitCustTmpList spctl;
	
	UPDATE srll
	SET 
		srll.CustName_Display = CASE WHEN LEN(srll.CustName_Display) > 2 THEN LEFT(srll.CustName_Display, LEN(srll.CustName_Display) - 1) ELSE srll.CustName_Display END
	FROM #sPitCustList srll;

	--計LastTableAmt = 上更tableamt+本更capitalAMT 
	DECLARE @sPrePitDate DATE
	SELECT TOP 1 @sPrePitDate = pts.PitDate 	
	FROM dbo.PitShift pts
	WHERE 
		pts.CompNo = @sCompNo 
		AND pts.CageCodeIn = @sCageCodeIn 
		AND pts.PitDate < @sPitDate
	ORDER BY pts.PitDate DESC

		
	--INSERT INTO #sCurrCapitalAmt
	--(
	--	PitTranRID,
	--	CapitalAmt
	--)
	--SELECT 
	--	pc.PitTranRID,
	--	SUM(pc.Amt) 
	--FROM dbo.PitTranCapital pc
	--INNER JOIN #sPitTranList spl 
	--	ON spl.PitTranRID = pc.PitTranRID	
	--WHERE  
	--	spl.CompNo = @sCompNo 
	--	AND spl.CageCodeIn = @sCageCodeIn 
	--	AND pc.RecType = 'CAPITAL' 
	--	AND pc.RecStatus = 'A'
	--	AND pc.PitDate = @sPitDate
	--GROUP BY pc.PitTranRID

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
	--INSERT INTO #sPrevTableTAmt
	--(
	--	PitTranRID,
	--	TableAmt
	--)
	--SELECT  
	--	ptr.PitTranRID,
	--	ptr.TableAmt
	--FROM cteShiftSum ptr	
	--WHERE 
	--	ptr.RowNum = 1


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
	    PlayTypeDisplay,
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
		ISNULL(spc.CapitalDisplay, '') AS CapitalDisplay,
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
		sptd.PlayTypeDisplay,
		ISNULL(sarl.Ratio, 0) AS Ratio,
		ISNULL(slu.UpdBy, sptl.UpdBy) AS LastUpdBy,
		ISNULL(slu.UpdDT, sptl.UpdDT) AS LastUpdDT,
		FORMAT((ISNULL(pta.TableAmt,0)/10000), '0.####') + ' + ' + FORMAT((ISNULL(scca.CapitalAmt,0)/10000) , '0.####'),
		CASE WHEN tt.RowID IS NULL THEN 'N' ELSE 'Y' END AS IsLockSMS,
		sarl.CustWinLoss,
		ISNULL(sarl.SetType, ''),
		sptl.PitDate, -- added on 27/05/2019
		sptl.IsNextShiftCheckIn, -- added on 27/05/2019
		ISNULL(pc.RowID, 0),
		CASE WHEN ISNULL(sarl.RollTranStatusSMS, '') = 'C' THEN 99 ELSE CASE WHEN sptl.PitStatus = 'P' THEN 21 ELSE 23 END - CASE WHEN sarl.IsHighlyValued = 'Y' THEN 10 ELSE 0 END END 
	FROM #sPitTranList sptl
	INNER JOIN @sPlayTypeDisplay sptd
		ON sptd.PlayType = sptl.PlayType
	LEFT JOIN #sAgentRollLst sarl
		ON sarl.AgentCodeIn = sptl.AgentCodeIn
		AND sarl.RollTranNo = sptl.RollTranNo
	LEFT JOIN (
		SELECT 
			DISTINCT
			pts.PitTranRID,
			pts.TableRID,
			mt.wTableCName + ' (' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')' AS TableCName
		FROM dbo.PitTranSeat pts
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = pts.PitTranRID
		INNER JOIN RollsMary.dbo.mTable mt
			ON mt.RowID = pts.TableRID
			AND mt.wCompNo = @sCompNo
			AND mt.wCageCodeIn = @sCageCodeIn
		WHERE 
			pts.RecStatus IN ('A', 'P')
	) spts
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
	LEFT JOIN (
		SELECT 
			pc.PitTranRID,
			SUM(pc.Amt) AS CapitalAmt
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
	) scca
		ON scca.PitTranRID = sptl.PitTranRID
	LEFT JOIN (
		SELECT  
			ptr.PitTranRID,
			ptr.TableAmt
		FROM cteShiftSum ptr	
		WHERE 
			ptr.RowNum = 1
	) pta
		ON pta.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitTranLastUpdateList slu
		ON slu.PitTranRID = sptl.PitTranRID
	LEFT JOIN dbo.PitContact pc
		ON pc.PitTranRID = sptl.PitTranRID AND pc.RecStatus = 'A'
	LEFT JOIN dbo.TelebetTran tt
		ON tt.AdmissionID = sptl.AdmissionID
		AND tt.AdmissionID <> 0
		

	INSERT INTO @sSuspendList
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
	INNER JOIN @sSuspendList sl
		ON sl.RollTranNo = sdl.RollTranNo

	-- 轉碼卡入場客人
	IF @sIsBackDay = 'N' BEGIN
	;WITH cteRollTran AS (
		SELECT 
			DISTINCT
			ert.wAgentCodeIn AS AgentCodeIn,
			ert.wTranNo AS RollTranNo,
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
			ert.wCustWinLoss
		FROM RollsMary.dbo.eRollTran ert
		INNER JOIN RollsMary.dbo.eRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		INNER JOIN Rollsmary.dbo.mAgent ma
			ON ma.wAgentCodeIn = ert.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eMDContactNotes emcn
			ON emcn.wRollTranNo = ert.wTranNo
		LEFT JOIN RollsMary.dbo.mAgentIdentity mai
			ON mai.wAgentCodeIn = ert.wAgentCodeIn
			AND mai.wType = 'HIGHLY_VALUED'
		LEFT JOIN RollsMary.dbo.mAgentIdentity mai2
			ON mai2.wAgentCodeIn = ert.wAgentCodeIn
			AND mai2.wType = 'STAR'
		LEFT JOIN @sSuspendList sl
			ON ert.RowID = sl.RollTranNo
		WHERE 
			(ISNULL(ert.wStatus_SMS, '') = ''
			OR ISNULL(ert.wStatus_Place, '') = '')
			AND ert.wStatus = 'O'
			AND ert.wCompNo = @sCompNo
			AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn OR @sCompNo IN(10,54)) -- OP ##29169 [柬埔寨西港] & [柬埔寨西港2] 帳房開數都統一開到 [柬埔寨西港] 場面管理V3上面(星2,西港2)
			AND (CHARINDEX(ma.wLineGrp, @sPlaceExcludeLineGrp) <= 0)
			AND sl.RollTranNo IS NULL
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
	    PlayTypeDisplay,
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
		sptd.PlayTypeDisplay,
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
		1 - CASE WHEN sarl.IsHighlyValued = 'Y' THEN 1 ELSE 0 END
	FROM cteRollTran sarl
	INNER JOIN @sPlayTypeDisplay sptd
		ON sptd.PlayType = sarl.PlayType
	LEFT JOIN #sPitTranList sptl
		ON sptl.AgentCodeIn = sarl.AgentCodeIn
		AND sptl.RollTranNo = sarl.RollTranNo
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

		
	-- Output
	SELECT 
		sdl.PitTranRID,
		sdl.AgentCodeIn,
		ma.wAgentCode_Display + sdl.CardCode AS AgentCodeDisplay,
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
		sdl.PlayTypeDisplay,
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
		sdl.Seq
	FROM #sDataList sdl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = sdl.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = sdl.LastUpdBy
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

	--IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
	--	DROP TABLE #sAgentLst

	--IF OBJECT_ID('tempdb..#sPitTranSeat') IS NOT NULL 
	--	DROP TABLE #sPitTranSeat

	--IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL 
	--	DROP TABLE #sExcludeLineGrp

	IF OBJECT_ID('tempdb..#sLastUpdate') IS NOT NULL 
		DROP TABLE #sLastUpdate

	--IF OBJECT_ID('tempdb..#sCurrCapitalAmt') IS NOT NULL 
	--	DROP TABLE #sCurrCapitalAmt

	--IF OBJECT_ID('tempdb..#sPrevTableTAmt') IS NOT NULL 
	--	DROP TABLE #sPrevTableTAmt

	IF OBJECT_ID('tempdb..#sPitTranLastUpdateList') IS NOT NULL 
		DROP TABLE #sPitTranLastUpdateList

	--IF OBJECT_ID('tempdb..#sPlayTypeDisplay') IS NOT NULL 
	--	DROP TABLE #sPlayTypeDisplay
		
	IF OBJECT_ID('tempdb..#sPitLeave') IS NOT NULL 
		DROP TABLE #sPitLeave

	--IF OBJECT_ID('tempdb..#sSuspendList') IS NOT NULL 
	--	DROP TABLE #sSuspendList	
END



















GO
