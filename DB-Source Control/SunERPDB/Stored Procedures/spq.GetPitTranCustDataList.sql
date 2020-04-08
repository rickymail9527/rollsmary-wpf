SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure


CREATE PROCEDURE [spq].[GetPitTranCustDataList] (
	/*
	版面：iPad場面平面圖客人List

	EXEC [spq].[GetPitTranCustDataList] 80, '8000000001', 0, 'N'

		Seq rule
		1. 高度重視客人 
			1.1	準備中客人 (11)
			1.2	經帳房入場 (未入客人資料的客人) (12)
			1.3	一般客人 (13)
		2. 準備中客人 (21)
		3. 經帳房入場 (未入客人資料的客人) (22)
		4. 經帳房入場 (未入客人資料的客人, 但已離場) (23)
		5. 一般客人 (25)


	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = '',
	@pFollowBy			BIGINT = 0,
	@pIsShiftCut		CHAR(1) = 'N'		-- 'Y' - 圍數用, 'N' - 平時用
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@sCompNo				INT = @pCompNo,
		@sCageCodeIn			VARCHAR(14) = @pCageCodeIn,
		@sFollowBy				BIGINT = @pFollowBy,
		@sIsShiftCut			CHAR(1) = @pIsShiftCut, 	-- 'Y' - 圍數用, 'N' - 平時用
		@sCheckDate				DATE,
		@sNow					DATE,
		@sNowDateTime			DATETIME2(7),
		@sPlaceExcludeLineGrp	NVARCHAR(10),
		@sCurrPitDate			DATE

	SET @sNowDateTime = dbo.fnUTC8Now()
	SET @sNow = @sNowDateTime
	SET @sCheckDate = DATEADD(DAY, -14, @sNow)


	/*
	DECLARE @sResult TABLE (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),		
		AgentCodeDisplay	NVARCHAR(30),
		AgentCName			NVARCHAR(50),
		NickName			NVARCHAR(80),
		AgentNameDisplay	NVARCHAR(300),
		AccountType			VARCHAR(10),
		AgentType			VARCHAR(15),
		AgentTypeName		NVARCHAR(50),
		LevelType			NVARCHAR(50),
		BirthDate			VARCHAR(4),
		IsBirthday			CHAR(1),
		CreateDate			DATETIME2(7),
		IsNewAgent			CHAR(1),
		StoreLock			CHAR(1),
		LineGrp				NVARCHAR(10),
		ViewGrp				NVARCHAR(10),
		StoreCashChip		NUMERIC(22, 4),
		CapitalAmt			NUMERIC(22, 4),
		MthInterestAmt		NUMERIC(22, 4),
		IsHighlyValued		CHAR(1),
		CheckInDT			DATETIME2(7),
		StayTime			BIGINT,
		PitAuthType			VARCHAR(10),
		CustType			VARCHAR(10),
		CustNameDisplay		NVARCHAR(500),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		CardCode			NVARCHAR(5),
		ShowType			VARCHAR(3),
		SetType				VARCHAR(5),
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		TelBetSessionID		BIGINT,
		CurrCode			VARCHAR(3),
		ChipCode			VARCHAR(10),
		PlayType			VARCHAR(15),
		AgentTranType		VARCHAR(1),
		TableRID			BIGINT,
		TableCName			NVARCHAR(20),
		SeatType			VARCHAR(5),
		SeatID				INT,		
		SeatStatus			CHAR(1),
		SeatDisplay			NVARCHAR(50),
		OccupiedTable		CHAR(1),
		OccupiedRoom	CHAR(1),  -- added on 10/10/2019
		TableUpAmt			NUMERIC(18,4),
		AmtM				NUMERIC(18,4),
		AmtC				NUMERIC(18,4),
		AmtNN				NUMERIC(18,4),
		AmtDisplay			VARCHAR(200),
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4),
		CurrTableAmt		NUMERIC(18,4),
		TmpTableAmt			NUMERIC(18,4),
		IsShiftSum			CHAR(1),
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,	
		IsStar				CHAR(1),
		PitStatus			CHAR(1),
		PitAuthTypeDisplay	VARCHAR(10),
		CustTypeDisplay		VARCHAR(10),
		FxRate				NUMERIC(12,6),
		AgentStaffName		NVARCHAR(50),
		AgentCode			NVARCHAR(20),
		PreviousTableRID	BIGINT,
		AuthCustType		VARCHAR(10),
		AuthReferRID		BIGINT,
		AuthName_Display	NVARCHAR(110),
		HaveIVR				CHAR(1),
		FollowName			NVARCHAR(500),
		RequestRID			BIGINT,
		RequestStatus		VARCHAR(1),
		Remark				NVARCHAR(500)
		SMSRemark			NVARCHAR(500),
		PitDate				DATE,
		IsNewShift			VARCHAR(1),
		LastTableAmt		NUMERIC(18,4),  
		LastTableAmtDisplay	VARCHAR(50),
		PitContactRID		BIGINT,
		RollTranStatus		VARCHAR(1),
		DefaultCheckInDateTime	DATETIME2(7),
		IsEnableContact		CHAR(1),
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
		CheckInDT			DATETIME2(7),
		PitAuthType			VARCHAR(10),
		CustType			VARCHAR(10),
		CustNameDisplay		NVARCHAR(500),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		CardCode			NVARCHAR(5),
		ShowType			VARCHAR(3),
		SetType				VARCHAR(5),
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		TelBetSessionID		BIGINT,
		CurrCode			VARCHAR(3),
		ChipCode			VARCHAR(10),
		PlayType			VARCHAR(15),
		AgentTranType		VARCHAR(1),
		TableRID			BIGINT,
		TableCName			NVARCHAR(20),
		SeatType			VARCHAR(5),
		SeatID				INT,		
		SeatStatus			CHAR(1),
		SeatDisplay			NVARCHAR(50),
		OccupiedTable		CHAR(1),
		OccupiedRoom	CHAR(1),  -- added on 10/10/2019
		TableUpAmt			NUMERIC(18,4),
		AmtM				NUMERIC(18,4),
		AmtC				NUMERIC(18,4),
		AmtNN				NUMERIC(18,4),
		AmtDisplay			VARCHAR(200),
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4),
		CurrTableAmt		NUMERIC(18,4),
		TmpTableAmt			NUMERIC(18,4),
		IsShiftSum			CHAR(1),
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,
		IsHighlyValued		CHAR(1),
		IsStar				CHAR(1),
		PitStatus			CHAR(1),
		FxRate				NUMERIC(12,6),
		AgentStaffName		NVARCHAR(50),
		PreviousTableRID	BIGINT,
		AuthCustType		VARCHAR(10),
		AuthReferRID		BIGINT,
		AuthName_Display	NVARCHAR(110),
		HaveIVR				CHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500),
		PitDate				DATE,
		IsNewShift			VARCHAR(1),
		LastTableAmt		NUMERIC(18,4),  
		LastTableAmtDisplay	VARCHAR(50),
		PitContactRID		BIGINT,
		RollTranStatus		VARCHAR(1),
		IsEnableContact		CHAR(1),
		ProgramCentreRID	BIGINT,  -- added on 17/01/2020
		ProgramRefNo		VARCHAR(14), -- added on 17/01/2020
		ProgramDisplay		NVARCHAR(44), -- added on 30/01/2020
		ContactType			VARCHAR(50), -- added on 30/01/2020
		Seq					INT
	)

	CREATE TABLE #sAgentLst (
		AgentCodeIn			VARCHAR(14),
		AgentCode			NVARCHAR(20),
		AgentCodeDisplay	NVARCHAR(30),
		AgentCName			NVARCHAR(50),
		NickName			NVARCHAR(80),
		AccountType			VARCHAR(10),
		AgentType			VARCHAR(15),
		AgentTypeName		NVARCHAR(50),
		LevelType			NVARCHAR(50),
		BirthDate			VARCHAR(4),
		CreateDate			DATETIME2(7),
		StoreLock			CHAR(1),
		LineGrp				NVARCHAR(10),
		ViewGrp				NVARCHAR(10),
		StoreCashChip		NUMERIC(22, 4),
		CapitalAmt			NUMERIC(22, 4),
		MthInterestAmt		NUMERIC(22, 4)
	)
	CREATE CLUSTERED INDEX idx_sAgentLst ON #sAgentLst(AgentCodeIn)

	CREATE TABLE #sAgentRollLst (
		AgentCodeIn			VARCHAR(14),
		CageCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		RollInDateTime		DATETIME2(7),
		CardCode			NVARCHAR(5),
		ShowType			VARCHAR(3),
		SetType				VARCHAR(5),
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		TelBetSessionID		BIGINT,
		CurrCode			VARCHAR(3),
		ChipCode			VARCHAR(10),
		PlayType			VARCHAR(15),
		FxRate				NUMERIC(12,6),
		AgentTranType		VARCHAR(1),
		IsHighlyValued		VARCHAR(1),
		IsStar				VARCHAR(1),
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,
		RollTranStatus		CHAR(1),
		AgentStaffName		NVARCHAR(50),
		ProgramCentreRID	BIGINT,  -- added on 17/01/2020
		ProgramRefNo		VARCHAR(14), -- added on 17/01/2020
		ProgramDisplay		NVARCHAR(44) -- added on 30/01/2020

	)
	CREATE CLUSTERED INDEX idx_sAgentRollLst ON #sAgentRollLst(AgentCodeIn)

	CREATE TABLE #sPitTranList (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		CheckInDT			DATETIME2(7),
		CheckOutPitDate		DATE,
		PitAuthType			VARCHAR(10),
		AgentType			VARCHAR(10),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		TableRID			BIGINT,
		TableCName			NVARCHAR(20),
		SeatType			VARCHAR(5),
		SeatID				INT,
		OccupiedTable		CHAR(1),
		OccupiedRoom	    CHAR(1),  -- added on 10/10/2019
		TableUpAmt			NUMERIC(18,4),
		SeatStatus			CHAR(1),
		PitStatus			CHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500),
		PitDate				DATE,
		IsNewShift			VARCHAR(1),
		IsEnableContact		CHAR(1),
		CurrCode			varchar(3),
		ProgramCentreRID	BIGINT,  -- added on 17/01/2020
		ContactType			VARCHAR(50) -- added on 30/01/2020
	)

	CREATE TABLE #sPitTranPreviousSeat (
		PitTranRID			BIGINT,
		PreviousTableRID	BIGINT
	)

	CREATE TABLE #sPitCapital (
		PitTranRID			BIGINT,
		Amt_M				NUMERIC(18,4),
		Amt_M_Display		VARCHAR(20),
		Amt_C				NUMERIC(18,4),
		Amt_C_Display		VARCHAR(20),
		Amt_NN				NUMERIC(18,4),
		Amt_NN_Display		VARCHAR(20)
	)

	CREATE TABLE #sPitWinLoss (
		PitTranRID			BIGINT,
		PitDate				DATE,
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4),
		CurrTableAmt		NUMERIC(18,4),
		TmpTableAmt			NUMERIC(18,4),
		IsShiftSum			CHAR(1)
	)

	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
		CustNickName		NVARCHAR(50),
		CustName_Display	NVARCHAR(110),
		HaveIVR				CHAR(1),
		IsCust				CHAR(1),
		IsNotCustCount		INT
	)

	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		CustName_Display	NVARCHAR(500),
		IsCust				CHAR(1)	
	)

	CREATE TABLE #sPitAuthList (
		PitTranRID			BIGINT,	
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		AuthName_Display	NVARCHAR(110),
		HaveIVR				CHAR(1)
	)

	CREATE TABLE #sFollowList (
		TableRID		BIGINT
	)

	CREATE TABLE #sTmpUsrList (
		TableRID		BIGINT,
		FollowBy		BIGINT,
		UsrCName		NVARCHAR(40)
	)

	CREATE TABLE #sTableFollowList (
		TableRID		BIGINT,
		UsrCName		NVARCHAR(500)
	)

	CREATE TABLE #sRequestList (
		PitTranRID			BIGINT,
		RequestRID			BIGINT,
		RequestStatus		VARCHAR(1)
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

	CREATE TABLE #sPitTranCapital (
		PitTranRID		BIGINT,
		Amt				NUMERIC(18,4),
		AmtType	        varchar(10),
		RecStatus		CHAR(1),
		PitDate			DATE,
		CurrCode		VARCHAR(3)
	)
	
	CREATE TABLE #sPitNeedContactList (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14)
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
	)		
	
	INSERT INTO #sExcludeLineGrp	
	EXEC Rollsmary.spq.GetPlaceExcludeLineGrp @pCompNo = @sCompNo,      -- int
                                @pCageCodeIn = @sCageCodeIn, -- varchar(14)
                                @pLineGrp = '',   -- nvarchar(10)
                                @pYearMth = ''     -- varchar(6)

	SELECT TOP 1 @sPlaceExcludeLineGrp = selg.wPlaceExcludeLineGrp FROM #sExcludeLineGrp selg

	SELECT 
		@sCurrPitDate = ps.PitDate
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @sCompNo
		AND ps.CageCodeIn = @sCageCodeIn
		AND ps.EndDT = dbo.fnShiftCurrEndDT()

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

	-- 拎PitTran Data
	INSERT INTO #sPitTranList
	(
	    PitTranRID,
	    AgentCodeIn,
	    CheckInDT,
		CheckOutPitDate,
	    PitAuthType,
	    AgentType,
	    RollTranNo,
		RollTranSection,
	    TableRID,
	    TableCName,
	    SeatType,
	    SeatID,
	    OccupiedTable,
		OccupiedRoom,  -- added on 10/10/2019
	    TableUpAmt,
	    SeatStatus,
	    PitStatus,
	    Remark,
	    SMSRemark,
	    PitDate,
	    IsNewShift,
		IsEnableContact,
		CurrCode,
		ProgramCentreRID,
		ContactType
	)
	SELECT 
		pts.PitTranRID,
		pt.AgentCodeIn,
		pt.CheckInDT,
		pt.CheckOutPitDate,
		pt.PitAuthType,
		pt.AgentType,
		pt.RollTranNo,
		pt.RollTranSection,
		pts.TableRID,
		mt.wTableCName,
		pts.SeatType,
		pts.SeatID,
		pts.OccupiedTable,
		pts.OccupiedRoom,  -- added on 10/10/2019
		pts.TableUpAmt,
		pts.RecStatus AS SeatStatus,
		pt.RecStatus AS PitStatus,
		pt.Remark,
		pt.SMSRemark,
		pt.PitDate,
		CASE WHEN pt.PitDate > @sCurrPitDate THEN 'Y' ELSE 'N' END AS IsNewShift,
		pt.IsEnableContact,
		pt.CurrCode,
		ISNULL(pcd.ProgramCentreRID,0 ) AS ProgramCentreRID,
		pt.ContactType
	FROM dbo.PitTran pt
	INNER JOIN dbo.PitTranSeat pts
		ON pts.PitTranRID = pt.RowID
	INNER JOIN RollsMary.dbo.mTable mt
		ON mt.RowID = pts.TableRID
		AND mt.wCompNo = pt.CompNo
		AND mt.wCageCodeIn = pt.CageCodeIn	
	LEFT JOIN dbo.ProgramCentreDtl pcd -- added on 17/01/2020
		ON pt.RowID = pcd.RefRID AND pcd.RecType = 'PIT'
	WHERE 
		pt.RecStatus = 'A'
		AND pts.RecStatus IN ('A', 'P')
		AND pt.CompNo = @sCompNo
		AND pt.CageCodeIn = @sCageCodeIn


	-- 拎轉碼卡
	INSERT INTO #sAgentRollLst
	(
	    AgentCodeIn,
	    CageCodeIn,
	    RollTranNo,
		RollTranSection,
	    RollInDateTime,
	    CardCode,
	    ShowType,
	    SetType,
	    RefNoOperate,
	    RefNoBPlay,
	    TelBetSessionID,
	    CurrCode,
	    ChipCode,
	    PlayType,
	    FxRate,
	    AgentTranType,
	    IsHighlyValued,
	    IsStar,
	    OnSiteContactBy,
	    FollowBy,
	    RollTranStatus,
	    AgentStaffName,
		ProgramCentreRID,  -- added on 17/01/2020
		ProgramRefNo, -- added on 17/01/2020
		ProgramDisplay -- added on 30/01/2020
	)
	SELECT 
		DISTINCT
		ert.wAgentCodeIn,
		ert.wCageCodeIn,
		ert.wTranNo,
		ISNULL(ertd.wSection, 1) ,
		ert.wInDateTime,
		ert.wCardCode,
		ISNULL(ert.wShowType, '') AS wShowType,		
		'',
		ISNULL(ert.wRefNoOperate, ''),
		ISNULL(ert.wRefNoBPlay, ''),
		ISNULL(ert.wTelbSessionID, 0),
		ert.wCurrCode,
		ert.wChipCode,
		ISNULL(ert.wPlayType, ''),
		ert.wFxRate,
		(CASE WHEN ISNULL(ert.wRefNoOperate,'') <> '' THEN 'Y' WHEN ISNULL(ert.wRefNoBPlay,'') <> '' THEN 'B' WHEN ISNULL(ert.wCurrCode,'') = 'CNY' THEN 'R' ELSE '' END),
		ISNULL(mai.wValue, 'N'),
		ISNULL(mai2.wValue, 'N'),
		ISNULL(emcn.wOnSiteContactBy, 0),
		ISNULL(emcn.wFollowBy, 0),
		ert.wStatus,
		ISNULL(ert.wAgentStaffName, ''),
		ISNULL(pcd.ProgramCentreRID, 0) AS ProgramCentreRID, -- added on 17/01/2020
		ISNULL(pcen.RefNo, '') AS ProgramRefNo, -- added on 17/01/2020 , updated on 20/01/2020
		ISNULL(p.ProgramName, N'') + 
		CASE WHEN pcen.CustType = 'OWNER' THEN  N' 戶主'
			WHEN pcen.CustType = 'BOSS' THEN  N' 幕老'
			WHEN pcen.CustType IN ('CUST','WALKIN') THEN N' ' + ISNULL(pcen.CustName, N'') 
			ELSE N''
			END 
		AS ProgramDisplay -- added on 30/01/2020
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN Rollsmary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ert.wAgentCodeIn
	INNER JOIN RollsMary.dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	LEFT JOIN #sPitTranList sptl 
		ON ert.wTranNo = sptl.RollTranNo
	LEFT JOIN RollsMary.dbo.eMDContactNotes emcn
		ON emcn.wRollTranNo = ert.wTranNo
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai
		ON mai.wAgentCodeIn = ert.wAgentCodeIn
		AND mai.wType = 'HIGHLY_VALUED'
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai2
		ON mai2.wAgentCodeIn = ert.wAgentCodeIn
		AND mai2.wType = 'STAR'
	LEFT JOIN RollsMary.dbo.eRollingCentreDtl ercd -- added on 17/01/2020
		ON ert.wTranNo = ercd.wRefNo
		AND ercd.wType = 'ROLLING'
		AND ercd.wStatus = 'O'
	LEFT JOIN RollsMary.dbo.eRollingCentre erc
		ON erc.wBatchGuid = ercd.wBatchGuid
	LEFT JOIN dbo.ProgramCentreDtl pcd -- added on 17/01/2020
		ON ert.wTranNo = pcd.RefNo
	LEFT JOIN dbo.ProgramCentre pcen -- added on 17/01/2020
		ON pcd.ProgramCentreRID = pcen.RowID
		AND pcd.RecType = 'ROLLING'
	LEFT JOIN dbo.Program p
		ON p.RowID = pcen.ProgramRID
	WHERE 
		(
			ISNULL(ert.wStatus_SMS, '') = ''
			OR ISNULL(ert.wStatus_Place, '') = '')
		AND 
		(
			ert.wStatus = 'O' 
			OR sptl.PitTranRID IS NOT NULL
			OR (ert.wStatus = 'C' AND ert.wOutDateTime >= DATEADD(HOUR, -1, @sNowDateTime)))
		AND ert.wCompNo = @sCompNo
		AND (@sCageCodeIn = '' OR ert.wCageCodeIn = @sCageCodeIn OR @sCompNo IN(10,54)) -- OP #29169 [柬埔寨西港] & [柬埔寨西港2] 帳房開數都統一開到 [柬埔寨西港] 場面管理V3上面
		AND (CHARINDEX(ma.wLineGrp, @sPlaceExcludeLineGrp) <= 0)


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


	;WITH ctePreviousSeat AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY pts.PitTranRID ORDER BY pts.CrtTimestamp DESC) AS RowNum,
			pts.PitTranRID,
			pts.TableRID 
		FROM #sPitTranList sptl
		INNER JOIN dbo.PitTranSeat pts
			ON pts.PitTranRID = sptl.PitTranRID
		WHERE 
			sptl.SeatStatus = 'P'
			AND pts.RecStatus = 'T'
	)
	INSERT INTO #sPitTranPreviousSeat
	(
	    PitTranRID,
	    PreviousTableRID
	)
	SELECT 
        cps.PitTranRID,
        cps.TableRID 
	FROM ctePreviousSeat cps
	WHERE cps.RowNum = 1

	/*
		CAPITAL :
		(計M)								(計C)								(計NN)
		M		- M							C		- C							CH		- 泥
		SM		- 存M						WC		- WC
		WKM		- 工作碼(M)					CC		- 卡C
											CA		- 現	
											CCRD	- 碌卡
											WKC		- 工作碼(卡C)
		
		------------------------------------------------------------------------------------------
		LEAVE :
		(計M)							   (計C)									(計NN)
		M		- M						   WC		- WC						CH		- 泥
		OM		- 舊M					   CA		- 現
		WKM		- 工作碼(M)				   WKC		- 工作碼(卡C)
										   NIL		- 空白
		

	*/

	-- 拎本金
	INSERT INTO #sPitTranCapital
	(
	    PitTranRID,
	    Amt,
	    AmtType,
	    RecStatus,
	    PitDate,
		CurrCode
	)
	SELECT 
		ptc.PitTranRID,
		ptc.Amt,
		ptc.AmtType,
		ptc.RecStatus,
		ptc.PitDate,
		sptl.CurrCode
	FROM dbo.PitTranCapital ptc
	INNER JOIN #sPitTranList sptl
		ON sptl.PitTranRID = ptc.PitTranRID
	WHERE 
		ptc.RecType = 'CAPITAL'
		AND ptc.RecStatus = 'A'
	

	;WITH cteCapitalAmt AS (
		SELECT 
			ptc.PitTranRID,
			SUM(CASE WHEN ptc.AmtType IN ('M', 'SM', 'WKM') THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_M,
			SUM(CASE WHEN ptc.AmtType IN ('C', 'WC', 'CC', 'CA', 'CCRD', 'WKC') THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_C,
			SUM(CASE WHEN ptc.AmtType = 'CH' THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_NN
		FROM #sPitTranCapital ptc
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = ptc.PitTranRID
		WHERE ptc.RecStatus = 'A'
		GROUP BY 
			ptc.PitTranRID
	)
	INSERT INTO #sPitCapital
	(
	    PitTranRID,
	    Amt_M,
	    Amt_M_Display,
	    Amt_C,
	    Amt_C_Display,
		Amt_NN,
	    Amt_NN_Display
	)
	SELECT 
		cca.PitTranRID,
        cca.Amt_M,
		CASE WHEN cca.Amt_M > 0 THEN CAST(FORMAT(cca.Amt_M , '0.####') AS VARCHAR(10)) + 'M + ' ELSE '' END,
        cca.Amt_C,
		CASE WHEN cca.Amt_C > 0 THEN CAST(FORMAT(cca.Amt_C , '0.####') AS VARCHAR(10)) + 'C + ' ELSE '' END,
		cca.Amt_NN,
		CASE WHEN cca.Amt_NN > 0 THEN CAST(FORMAT(cca.Amt_NN , '0.####') AS VARCHAR(10)) + 'NN + ' ELSE '' END
	FROM cteCapitalAmt cca


	-- 拎Rolling & WinLoss
	;WITH cteMaxPitRollDate AS (
		SELECT 
			ptr.PitTranRID,
			MAX(ptr.PitDate) AS PitDate
		FROM dbo.PitTranRoll ptr
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = ptr.PitTranRID
		WHERE 
			ptr.RecStatus = 'A'
		GROUP BY
			ptr.PitTranRID
	),
	cteMaxPitRoll AS (
		SELECT 
			ptr.PitTranRID,
			ptr.PitDate,
			MAX(ptr.CrtTimestamp) AS CrtTimestamp
		FROM dbo.PitTranRoll ptr
		INNER JOIN cteMaxPitRollDate sptl
			ON sptl.PitTranRID = ptr.PitTranRID
			AND sptl.PitDate = ptr.PitDate
		WHERE 
			ptr.RecStatus = 'A'
		GROUP BY
			ptr.PitTranRID,
			ptr.PitDate
	)
	INSERT INTO #sPitWinLoss
	(
	    PitTranRID,
	    PitDate,
	    Rolling,
	    WinLoss,
	    TableAmt,
	    CurrTableAmt,
	    TmpTableAmt,
	    IsShiftSum
	)
	SELECT 
		ptr.PitTranRID,
		ptr.PitDate,
		ptr.Rolling,
		ptr.WinLoss,
		0 AS TableAmt,
		ptr.TableAmt AS CurrTableAmt,
		ptr.TmpTableAmt,
		ptr.IsShiftSum
	FROM dbo.PitTranRoll ptr
	INNER JOIN cteMaxPitRoll sptl
		ON sptl.PitTranRID = ptr.PitTranRID
		AND sptl.CrtTimestamp = ptr.CrtTimestamp
		AND sptl.PitDate = ptr.PitDate
	
	UPDATE spwl 
	SET 
		spwl.WinLoss = ptr.WinLoss,
		spwl.TableAmt = ptr.TableAmt
	FROM #sPitTranList sptl
	INNER JOIN dbo.PitTranRoll ptr
		ON ptr.PitTranRID = sptl.PitTranRID
	INNER JOIN #sPitWinLoss spwl
		ON spwl.PitTranRID = sptl.PitTranRID
	WHERE 
		ptr.RecStatus = 'A'
		AND ptr.IsShiftSum = 'Y'
		 

	INSERT INTO #sPitCustTmpList
	(
	    PitTranRID,
	    CustType,
	    ReferRID,
	    CustName,
	    CustNickName,
		CustName_Display,
		HaveIVR,
		IsCust,
		IsNotCustCount
	)
	SELECT 		
        ptc.PitTranRID,
        ptc.CustType,
        ptc.ReferRID,
        ptc.CustName,
		ISNULL(ptc.NickName, ''),
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN ' (' + ptc.NickName + ')' ELSE '' END,
		'N',
		IsCust,
		0
	FROM dbo.PitTranCust ptc
	INNER JOIN #sPitTranList sptl
		ON sptl.PitTranRID = ptc.PitTranRID

	;WITH ctePitTranCustIsCustList AS (
	SELECT 
	PitTranRID,
	COUNT(1) AS IsNotCustCount FROM #sPitCustTmpList
	WHERE IsCust = 'N'
	GROUP BY PitTranRID
	)
	

	UPDATE spctl 
	SET spctl.IsNotCustCount = cptcil.IsNotCustCount
	FROM #sPitCustTmpList spctl
	INNER JOIN ctePitTranCustIsCustList cptcil
	ON cptcil.PitTranRID = spctl.PitTranRID


	-- 拎戶主, 幕老, 伙記名
	UPDATE spctl
	SET
        spctl.CustName = ma.wCName,
        spctl.CustNickName = ma.wNickName,
		spctl.CustName_Display = ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END,
		spctl.HaveIVR = CASE WHEN ISNULL(ma.wIVRPwd, '') = '' THEN 'N' ELSE 'Y' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType IN ('OWNER', 'BOSS', 'AUTH')


	-- 拎電投名
	UPDATE spctl
	SET
        spctl.CustName = mc.wTelbCustomerID ,   
		spctl.CustName_Display = mc.wTelbCustomerID 
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mcustomer mc
		ON mc.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType IN ('TELBCUST')

	-- 拎實名客人
	UPDATE spctl
	SET
        spctl.CustName = c.CustName,
        spctl.CustNickName = c.NickName,
		CustName_Display = c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN dbo.Customer c
		ON spctl.ReferRID = c.RowID
	WHERE 
		spctl.CustType IN ('CUST')

	INSERT INTO #sPitCustList
	(
	    PitTranRID,
	    CustType,
	    CustName_Display,
		IsCust
	)	
	SELECT 
		spctl.PitTranRID,
		spctl.CustType,
		STRING_AGG(spctl.CustName_Display, '、 '),
		spctl.IsCust
	FROM #sPitCustTmpList spctl
	GROUP BY 
		spctl.PitTranRID,
		spctl.CustType,
		spctl.IsCust
	

	;WITH cteTmpList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY spctl.PitTranRID, spctl.CustType ORDER BY spctl.HaveIVR DESC) AS RowNum,
			spctl.PitTranRID,
			spctl.CustType,
			spctl.ReferRID,
			spctl.CustName_Display,
			spctl.HaveIVR 
		FROM #sPitCustTmpList spctl
		WHERE 
			--spctl.CustType IN ('OWNER', 'BOSS', 'AUTH')
			 ((spctl.CustType IN ('OWNER', 'BOSS', 'AUTH') AND Iscust = 'N') OR (spctl.CustType IN ('BOSS', 'OWNER') AND Iscust = 'Y' AND spctl.IsNotCustCount = 0))
	)

	INSERT INTO #sPitAuthList
	(
	    PitTranRID,
	    CustType,
	    ReferRID,
	    AuthName_Display,
	    HaveIVR
	)
	SELECT 
        ctl.PitTranRID,
        ctl.CustType,
        ctl.ReferRID,
        ctl.CustName_Display,
        ctl.HaveIVR 
	FROM cteTmpList ctl
	WHERE ctl.RowNum = 1


	;WITH cteCustFollowList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY pttf.TableRID ORDER BY pttf.CrtTimestamp DESC) AS RowNum,
			pttf.CrtTimestamp,
			pttf.TableRID,
			pttf.RecStatus
		FROM dbo.PitTranTableFollow pttf
		WHERE 
			pttf.CompNo = @sCompNo
			AND pttf.CageCodeIn = @sCageCodeIn
			AND pttf.FollowBy = @sFollowBy		
		GROUP BY 
				pttf.CrtTimestamp,
				pttf.TableRID,
				pttf.RecStatus
	)
	INSERT INTO #sFollowList
	(
	    TableRID
	)
	SELECT 
		ccf.TableRID
	FROM cteCustFollowList ccf
	WHERE 
		ccf.RowNum = 1
		AND ccf.RecStatus = 'A'

	;WITH cteFollowList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY pttf.TableRID, pttf.FollowBy ORDER BY pttf.CrtTimestamp DESC) AS RowNum,
			pttf.TableRID, pttf.FollowBy, mu.wCName, pttf.RecStatus
		FROM dbo.PitTranTableFollow pttf
		INNER JOIN Rollsmary.dbo.mTable mt
			ON mt.wCompNo = pttf.CompNo
			AND mt.wCageCodeIn = pttf.CageCodeIn
			AND mt.RowID = pttf.TableRID
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = pttf.FollowBy
		WHERE
			pttf.CompNo = @sCompNo
			AND pttf.CageCodeIn = @sCageCodeIn
			AND mt.wStatus = 'O'	
	)
	INSERT INTO #sTmpUsrList
	(
	    TableRID,
	    FollowBy,
	    UsrCName
	)
	SELECT 
		cfl.TableRID, cfl.FollowBy, cfl.wCName
	FROM cteFollowList cfl
	WHERE 
		cfl.RowNum = 1
		AND cfl.RecStatus = 'A'
	

	INSERT INTO #sTableFollowList
	(
	    TableRID,
	    UsrCName
	)
	SELECT 
		stul.TableRID,
		STRING_AGG(stul.UsrCName, N'、 ') AS UsrCName
	FROM #sTmpUsrList stul
	GROUP BY 
		stul.TableRID

	-- 拎相關Request
	;WITH cteRequestList AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY ptr.ReferRID ORDER BY ptr.CrtTimestamp DESC) AS RowNum,
			ptr.ReferRID,
			ptr.RowID,
			ptr.RecStatus
		FROM dbo.PitTranRequest ptr
		INNER JOIN #sPitTranList sptl
			ON ptr.ReferRID = sptl.PitTranRID
		WHERE 
			ptr.ReferTable = 'PITTRAN'
	)
	INSERT INTO #sRequestList
	(
	    PitTranRID,
	    RequestRID,
	    RequestStatus
	)	
	SELECT
        crl.ReferRID,
        crl.RowID,
        crl.RecStatus 
	FROM cteRequestList crl
	WHERE crl.RowNum = 1

	--計LastTableAmt = 上更tableamt+本更capitalAMT 
	DECLARE @sPrePitDate DATE
	SELECT TOP 1 @sPrePitDate = pts.PitDate 	
	FROM dbo.PitShift pts
	WHERE 
		pts.CompNo = @sCompNo 
		AND pts.CageCodeIn = @sCageCodeIn 
		AND pts.PitDate < @sCurrPitDate
	ORDER BY pts.PitDate DESC
	
	
	INSERT INTO #sCurrCapitalAmt
	(
		PitTranRID,
		CapitalAmt
	)
	SELECT 
		stpc.PitTranRID,
		SUM(stpc.Amt) 
	FROM #sPitTranCapital stpc
	INNER JOIN #sPitTranList spl 
		ON spl.PitTranRID = stpc.PitTranRID	
	WHERE  
		stpc.PitDate = @sCurrPitDate
	GROUP BY stpc.PitTranRID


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

	-- 在場客人
	INSERT INTO #sDataList
	(
	    PitTranRID,
	    AgentCodeIn,
	    CheckInDT,
	    PitAuthType,
	    CustType,
	    CustNameDisplay,
	    RollTranNo,
		RollTranSection,
	    CardCode,
	    ShowType,
	    SetType,
	    RefNoOperate,
	    RefNoBPlay,
	    TelBetSessionID,
	    CurrCode,
	    ChipCode,
	    PlayType,
	    AgentTranType,
	    TableRID,
	    TableCName,
	    SeatType,
	    SeatID,
	    SeatStatus,
	    SeatDisplay,
	    OccupiedTable,
		OccupiedRoom,  -- added on 10/10/2019
	    TableUpAmt,
	    AmtM,
	    AmtC,
	    AmtNN,
	    AmtDisplay,
	    Rolling,
	    WinLoss,
	    TableAmt,
	    CurrTableAmt,
	    TmpTableAmt,
	    IsShiftSum,
	    OnSiteContactBy,
	    FollowBy,
	    IsHighlyValued,
	    IsStar,
	    PitStatus,
	    FxRate,
	    AgentStaffName,
	    PreviousTableRID,
	    AuthCustType,
	    AuthReferRID,
	    AuthName_Display,
	    HaveIVR,
	    Remark,
	    SMSRemark,
	    PitDate,
	    IsNewShift,
		LastTableAmt,
		LastTableAmtDisplay,
		PitContactRID,
		RollTranStatus,
		IsEnableContact,
		ProgramCentreRID,  -- added on 17/01/2020
		ProgramRefNo, -- added on 17/01/2020
		ProgramDisplay, -- added on 30/01/2020
		ContactType, -- added on 30/01/2020
	    Seq
	)
	SELECT 
		sptl.PitTranRID,
        sptl.AgentCodeIn,
		sptl.CheckInDT,
        sptl.PitAuthType,
		ISNULL(spcl.CustType, ''),
		ISNULL(spcl.CustName_Display, ''),
        sptl.RollTranNo,	
		sptl.RollTranSection,	
        ISNULL(sarl.CardCode, ''),
        ISNULL(sarl.ShowType, ''),
        ISNULL(sarl.SetType, ''),
        ISNULL(sarl.RefNoOperate, ''),
        ISNULL(sarl.RefNoBPlay, ''),
		ISNULL(sarl.TelBetSessionID, 0),
        ISNULL(sarl.CurrCode, ''),
        ISNULL(sarl.ChipCode, ''),
        ISNULL(sarl.PlayType, ''),
        ISNULL(sarl.AgentTranType, ''),
		sptl.TableRID,
		sptl.TableCName,
        sptl.SeatType,
        sptl.SeatID,
		sptl.SeatStatus,
		sptl.TableCName + ' (' + CASE WHEN sptl.SeatType = 'SIT' THEN CAST(sptl.SeatID AS VARCHAR(1)) ELSE N'企' END + ')' AS Seat_Display,
        sptl.OccupiedTable,
		sptl.OccupiedRoom,  -- added on 10/10/2019
		sptl.TableUpAmt,
        ISNULL(spc.Amt_M, 0) AS Amt_M,
        ISNULL(spc.Amt_C, 0) AS Amt_C,
		ISNULL(spc.Amt_NN, 0) AS Amt_NN,
		CASE WHEN spc.PitTranRID IS NULL THEN
			''
		ELSE
			LEFT(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display, 
			CASE WHEN (LEN(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display) - 2) > 0 THEN LEN(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display) - 2 ELSE 0 END)
		END AS Amt_Display,
        ISNULL(spwl.Rolling, 0) AS Rolling,
        ISNULL(spwl.WinLoss, 0) AS WinLoss,
        ISNULL(spwl.TableAmt, 0) AS TableAmt,
		ISNULL(spwl.CurrTableAmt, 0) AS CurrTableAmt,
		ISNULL(spwl.TmpTableAmt, 0) AS TmpTableAmt,
        ISNULL(spwl.IsShiftSum, 'N') AS IsShiftSum,
		ISNULL(sarl.OnSiteContactBy, 0),
		ISNULL(sarl.FollowBy, 0),
		ISNULL(sarl.IsHighlyValued, 'N'),
		ISNULL(sarl.IsStar, 'N'),
		sptl.PitStatus,
		ISNULL(sarl.FxRate, 0),
		ISNULL(sarl.AgentStaffName, ''),
		ISNULL(sptps.PreviousTableRID, 0),
		ISNULL(spal.CustType, ''),
		ISNULL(spal.ReferRID, 0),
		ISNULL(spal.AuthName_Display, ''),
		ISNULL(spal.HaveIVR, 'N'),
		sptl.Remark,
		sptl.SMSRemark,
		sptl.PitDate,
		sptl.IsNewShift,
		ISNULL(pta.TableAmt,0) + ISNULL(scca.CapitalAmt,0) ,
		FORMAT((ISNULL(pta.TableAmt,0)/10000), '0.####') + ' + ' + FORMAT((ISNULL(scca.CapitalAmt,0)/10000) , '0.####'),
		ISNULL(pc.RowID, 0),
		ISNULL(sarl.RollTranStatus, 'O'),
		sptl.IsEnableContact,
		sptl.ProgramCentreRID, -- added on 17/01/2020
		ISNULL(pcen.RefNo,'')  AS ProgramRefNo, -- added on 17/01/2020 , updated on 20/01/2020
		ISNULL(p.ProgramName, N'') +
		CASE WHEN pcen.CustType = 'OWNER' THEN  N' 戶主'
			WHEN pcen.CustType = 'BOSS' THEN  N' 幕老'
			WHEN pcen.CustType IN ('CUST','WALKIN') THEN N' ' + ISNULL(pcen.CustName, N'') 
			ELSE N''
			END 
		AS ProgramDisplay, -- added on 30/01/2020
		sptl.ContactType, -- added on 30/01/2020
		CASE WHEN sptl.PitStatus = 'P' THEN 21 ELSE 25 END - CASE WHEN sarl.IsHighlyValued = 'Y' THEN 10 ELSE 0 END - CASE WHEN sptl.SeatStatus = 'P' THEN 20 ELSE 0 END 
	FROM #sPitTranList sptl
	LEFT JOIN #sAgentRollLst sarl
		ON sarl.AgentCodeIn = sptl.AgentCodeIn
		AND sarl.RollTranNo = sptl.RollTranNo
		AND sarl.RollTranSection = sptl.RollTranSection
	LEFT JOIN #sPitCustList spcl
		ON spcl.PitTranRID = sptl.PitTranRID
		AND spcl.IsCust = 'Y'
	LEFT JOIN #sPitCapital spc
		ON spc.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitWinLoss spwl
		ON spwl.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitTranPreviousSeat sptps
		ON sptps.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitAuthList spal
		ON spal.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sCurrCapitalAmt scca
		ON scca.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPrevTableTAmt pta
		ON pta.PitTranRID = sptl.PitTranRID
	LEFT JOIN dbo.PitContact pc
		ON pc.PitTranRID = sptl.PitTranRID AND pc.RecStatus = 'A'
	LEFT JOIN dbo.ProgramCentre pcen -- added on 17/01/2020
		ON sptl.ProgramCentreRID = pcen.RowID
	LEFT JOIN dbo.Program p
		ON p.RowID = pcen.ProgramRID
	--WHERE 
	--	((sptl.AgentType = 'AGENT' AND spcl.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
	--	OR sptl.AgentType = 'GAMBLERS' AND spcl.CustType IN ('OWNER', 'BOSS'))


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


	IF (@sIsShiftCut = 'N') BEGIN
		;WITH ctePitRoll AS (
			SELECT 
				pt.AgentCodeIn,
				pt.RollTranNo , 
				pt.RollTranSection
			FROM dbo.PitTran pt
			WHERE 
				pt.CompNo = @sCompNo
				AND pt.CageCodeIn = @sCageCodeIn
				AND pt.RecStatus <> 'D'
		)
		-- 轉碼卡入場客人
		INSERT INTO #sDataList
		(
		    PitTranRID,
		    AgentCodeIn,
		    CheckInDT,
		    PitAuthType,
		    CustType,
		    CustNameDisplay,
		    RollTranNo,
			RollTranSection,
		    CardCode,
		    ShowType,
		    SetType,
		    RefNoOperate,
		    RefNoBPlay,
		    TelBetSessionID,
		    CurrCode,
		    ChipCode,
		    PlayType,
		    AgentTranType,
		    TableRID,
		    TableCName,
		    SeatType,
		    SeatID,
		    SeatStatus,
		    SeatDisplay,
		    OccupiedTable,
			OccupiedRoom,  -- added on 10/10/2019
		    TableUpAmt,
		    AmtM,
		    AmtC,
		    AmtNN,
		    AmtDisplay,
		    Rolling,
		    WinLoss,
		    TableAmt,
		    CurrTableAmt,
		    TmpTableAmt,
		    IsShiftSum,
		    OnSiteContactBy,
		    FollowBy,
		    IsHighlyValued,
		    IsStar,
		    PitStatus,
		    FxRate,
		    AgentStaffName,
		    PreviousTableRID,
		    AuthCustType,
		    AuthReferRID,
		    AuthName_Display,
		    HaveIVR,
		    Remark,
		    SMSRemark,
		    PitDate,
		    IsNewShift,
			LastTableAmt,
			LastTableAmtDisplay,
			PitContactRID,
			RollTranStatus,
			IsEnableContact,
			ProgramCentreRID,  -- added on 17/01/2020
			ProgramRefNo, -- added on 17/01/2020
			ProgramDisplay, -- added on 30/01/2020
			ContactType, -- added on 30/01/2020
		    Seq
		)
		SELECT 
			0 AS PitTranRID,
			sarl.AgentCodeIn,
			sarl.RollInDateTime AS CheckInDT,
			'' AS PitAuthType,
			'' AS CustType,
			'' AS CustNameDisplay,
			sarl.RollTranNo,
			sarl.RollTranSection,
			sarl.CardCode,
			sarl.ShowType,
			'NORM' AS SetType,
			sarl.RefNoOperate,
			sarl.RefNoBPlay,
			sarl.TelBetSessionID,
			sarl.CurrCode,
			sarl.ChipCode,
			sarl.PlayType,
			sarl.AgentTranType,
			0 AS TableRID,
			'' AS TableCName,
			'' AS SeatType,
			0 AS SeatID,
			'N' AS SeatStatus,
			'' AS SeatDisplay,
			'N' AS OccupiedTable,
			'N' AS OccupiedRoom,  -- added on 10/10/2019
			0 AS TableUpAmt,
			0 AS Amt_M,
			0 AS Amt_C,
			0 AS Amt_NN,
			'' AS AmtDisplay,
			0 AS Rolling,
			0 AS WinLoss,
			0 AS TableAmt,
			0 AS CurrTableAmt,
			0 AS TmpTableAmt,
			'N' AS IsShiftSum,
			sarl.OnSiteContactBy,
			sarl.FollowBy,
			sarl.IsHighlyValued,
			sarl.IsStar,
			'A' AS PitStatus,
			sarl.FxRate,
			sarl.AgentStaffName,
			0 AS PreviousTableRID,
			'' AS AuthCustType,
			0 AS AuthReferRID,
			'' AS AuthName_Display,
			'N' AS HaveIVR,
			'' AS Remark,
			'' AS SMSRemark,
			@sCurrPitDate AS PitDate,
			'N' AS IsNewShift,
			0,
			'',
			0,
			RollTranStatus,
			'N',
			sarl.ProgramCentreRID, -- added on 17/01/2020
			sarl.ProgramRefNo, -- added on 17/01/2020
			sarl.ProgramDisplay, -- added on 30/01/2020
			'' AS ContactType, -- added on 30/01/2020
			22 - CASE WHEN sarl.IsHighlyValued = 'Y' THEN 10 ELSE 0 END + CASE WHEN sarl.RollTranStatus = 'C' THEN 1 ELSE 0 END
		FROM #sAgentRollLst sarl
		LEFT JOIN ctePitRoll sptl
			ON sptl.AgentCodeIn = sarl.AgentCodeIn
			AND sptl.RollTranNo = sarl.RollTranNo
			AND sptl.RollTranSection = sarl.RollTranSection
		WHERE 
			sptl.RollTranNo IS NULL
		
	END
	

	-- 拎回Agent data
	;WITH cteAgentList AS (
		SELECT 
			DISTINCT sdl.AgentCodeIn 
		FROM #sDataList sdl
	)
	INSERT INTO #sAgentLst
	(
	    AgentCodeIn,
		AgentCode,
	    AgentCodeDisplay,
	    AgentCName,
	    NickName,
	    AccountType,
	    AgentType,
		AgentTypeName,
	    LevelType,
		BirthDate,
	    CreateDate,
	    StoreLock,
	    LineGrp,
	    ViewGrp,
	    StoreCashChip,
	    CapitalAmt,
	    MthInterestAmt
	)
	SELECT 
		ma.wAgentCodeIn,
		ma.wAgentCode,
		ma.wAgentCode_Display,
		ma.wCName,
		ISNULL(ma.wNickName, ''),
		ma.wAccountType,
		ISNULL(ma.wAgentType, ''),
		ISNULL(mlu2.wTitle, '') AS AgentTypeName,
		ISNULL(mlu.wTitle, '') AS LevelTypeName,
		CASE WHEN ma.wBirthDate IS NULL THEN '' ELSE RIGHT('00' + CAST(MONTH(ma.wBirthDate) AS VARCHAR(2)), 2) + RIGHT('00' + CAST(DAY(ma.wBirthDate) AS VARCHAR(2)), 2) END,
		ma.wCreateDate,
		ma.wStoreLock,
		ma.wLineGrp,
		ma.wViewGrp,
		SUM(ISNULL(mab.wStoreCashChip, 0)) AS wStoreCashChip,
		SUM(ISNULL(mab.wCapitalAmt, 0)) AS wCapitalAmt,
		SUM(ISNULL(mab.wMthInterestAmt, 0)) AS wMthInterestAmt
	FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)
	INNER JOIN cteAgentList sdl
		ON ma.wAgentCodeIn = sdl.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgentBal mab WITH (NOLOCK)
		ON mab.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wType = 'AGENTLEVEL' 
		AND mlu.wCode = ma.wLevelType
	LEFT JOIN RollsMary.dbo.mLookUp mlu2
		ON mlu2.wType = 'AGENTTYPE' 
		AND mlu2.wCode = ma.wAgentType
	GROUP BY 
		ma.wAgentCodeIn,
		ma.wAgentCode,
        ma.wAgentCode_Display,
        ma.wCName,
        ma.wNickName,
        ma.wAccountType,
        ma.wAgentType,
        mlu2.wTitle,
        mlu.wTitle,
        ma.wCreateDate,
		CASE WHEN ma.wBirthDate IS NULL THEN '' ELSE RIGHT('00' + CAST(MONTH(ma.wBirthDate) AS VARCHAR(2)), 2) + RIGHT('00' + CAST(DAY(ma.wBirthDate) AS VARCHAR(2)), 2) END,
        ma.wStoreLock,
        ma.wLineGrp,
        ma.wViewGrp

	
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
	INNER JOIN #sPitTranCapital slptc
		ON slptc.PitTranRID = snncl.PitTranRID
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
	SELECT snncl.PitTranRID , snncl.AgentCodeIn, '' 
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
			AND (DATEPART(d, ma.wBirthDate) = DATEPART(d, @sNow) AND DATEPART(m, ma.wBirthDate) = DATEPART(m, @sNow))))
		AND spncl.AgentCodeIn IS NULL
		AND sdl.PitStatus = 'A'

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



	-- temp table for default CheckInDateTime
	;WITH cteMaxSectionRollTran AS(
		SELECT 
			ertd.wTranNo AS RollTranNo,
			MAX(ertd.wSection) AS MaxSection
		FROM RollsMary.dbo.eRollTranDtl ertd
		INNER JOIN #sDataList sdl
			ON ertd.wTranNo = sdl.RollTranNo
		GROUP BY ertd.wTranNo
	),
	cteFirstCheckInDTInSection AS (
		SELECT
			ertd.wTranNo AS RollTranNo,
			MIN(ertd.wRollDateTime) AS DefaultCheckInDateTime
        FROM RollsMary.dbo.eRollTranDtl ertd
		INNER JOIN cteMaxSectionRollTran cmsrt
			ON cmsrt.RollTranNo = ertd.wTranNo 
			AND ertd.wSection = cmsrt.MaxSection
		GROUP BY
			 ertd.wTranNo, ertd.wSection
	),
	-- 禮遇或訂務 (戶口名稱變紅)
	-- OP# 36018 (10/01/2020)
	--條件

	--禮遇清單 (會籍部的禮遇還沒有被領取的) [需要做多一條新的API, sync 曬D 戶口有無禮遇既數據過來, 直接拿個個table]
	--送禮/特批管理 開場的那一天內 "00:00 開始 到現在 (用禮遇日期)"
	--有客人已經訂了貨物, 在進場的場館內已到貨 #35492  < 參考這個OP
	--有任何訂務 狀態是在 "處理中" / "進行中" (可以用行程內訂務的狀態)
	cteAgentBenefits AS(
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
		gt.wDate BETWEEN sptl.PitDate AND ISNULL(sptl.CheckOutPitDate, @sNow)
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
	SELECT DISTINCT
		sr.PitTranRID,
        sr.AgentCodeIn,
        sal.AgentCodeDisplay,
        sal.AgentCName,
        sal.NickName,
		sal.AgentCodeDisplay + sr.CardCode + ' ' + sal.AgentCName + ' ' + CASE WHEN sal.NickName <> '' THEN ' (' + sal.NickName + ')' ELSE '' END + CASE WHEN ISNULL(sr.RollTranSection, 0) != 0 THEN ' (' + CAST(sr.RollTranSection AS VARCHAR(3)) + ')' ELSE '' END + CASE WHEN ISNULL(sr.ProgramCentreRID, 0) = 0 THEN '' ELSE ' - (' + sr.ProgramRefNo + ')' END AS AgentNameDisplay,
        sal.AccountType,		-- 級別 (新太陽, 卓越, etc)
        sal.AgentType,			-- 玩家 / 代理
		sal.AgentTypeName,
        ISNULL(sal.LevelType, '') AS LevelType,
		sal.BirthDate,
		CASE WHEN LEFT(sal.BirthDate, 2) = RIGHT('00' + CAST(MONTH(@sNow) AS VARCHAR(2)), 2) THEN 'Y' ELSE 'N' END AS IsBirthday,
		sal.CreateDate,
        CASE WHEN DATEDIFF(DAY, sal.CreateDate, @sNow) < 15 THEN 'Y' ELSE 'N' END AS IsNewAgent,			-- 新開戶
        sal.StoreLock,			-- 鎖卡
        sal.LineGrp,
        ISNULL(sal.ViewGrp, '') AS ViewGrp,
        sal.StoreCashChip,		-- 大額 StoreCashChip + MthInterestAmt >= 10000000
        sal.CapitalAmt,			-- 股東
        sal.MthInterestAmt,		-- 股息
		sr.IsHighlyValued,		-- 高度重視		
        sr.CheckInDT,
		DATEDIFF(MINUTE, sr.CheckInDT, @sNowDateTime) AS StayTime,		-- 留枱時間 (分鐘)
        sr.PitAuthType,
        sr.CustType,
        sr.CustNameDisplay,
        sr.RollTranNo,
		sr.RollTranSection,
        sr.CardCode,
        sr.ShowType,
        sr.SetType,
        sr.RefNoOperate,
        sr.RefNoBPlay,
		sr.TelBetSessionID,
        sr.CurrCode,
        sr.ChipCode,
        sr.PlayType,
        sr.AgentTranType,
        sr.TableRID,
        sr.TableCName,
        sr.SeatType,
        sr.SeatID,
        sr.SeatStatus,
        sr.SeatDisplay,
        sr.OccupiedTable,
		sr.OccupiedRoom,  -- added on 10/10/2019
        sr.TableUpAmt,
        sr.AmtM,
        sr.AmtC,
        sr.AmtNN,
        sr.AmtDisplay,
        sr.Rolling,
        sr.WinLoss,
        sr.TableAmt,
		sr.CurrTableAmt,
		sr.TmpTableAmt,
        sr.IsShiftSum,
        sr.OnSiteContactBy,
        sr.FollowBy,
		sr.IsStar,				-- 星級
		ISNULL(sr.PitStatus, '') AS PitStatus,
		sr.PitAuthType AS PitAuthTypeDisplay,
		sr.CustType AS CustTypeDisplay,
		sr.FxRate,
		sr.AgentStaffName,
		sal.AgentCode,
		sr.PreviousTableRID,
		sr.AuthCustType,
		sr.AuthReferRID,
		sr.AuthName_Display,
		sr.HaveIVR,
		ISNULL(stfl.UsrCName, '') AS FollowName,		
		ISNULL(srl.RequestRID, 0) AS RequestRID,
		ISNULL(srl.RequestStatus, '') AS RequestStatus,
		sr.Remark,
		sr.SMSRemark,
		sr.PitDate,
		sr.IsNewShift,
		sr.LastTableAmt,
		sr.LastTableAmtDisplay,
		sr.PitContactRID,
		sr.RollTranStatus,
		cfcidt.DefaultCheckInDateTime,
		CASE WHEN spncl.AgentCodeIn IS NOT NULL THEN 'Y' ELSE sr.IsEnableContact END AS IsEnableContact,
		sr.ProgramCentreRID, -- added on 17/01/2020
		sr.ProgramDisplay, -- added on 30/01/2020
		sr.ContactType, -- added on 30/01/2020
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
        sr.Seq 
	FROM #sDataList sr
	INNER JOIN #sAgentLst sal
		ON sal.AgentCodeIn = sr.AgentCodeIn
	LEFT JOIN #sFollowList sfl
		ON sfl.TableRID = sr.TableRID
	LEFT JOIN #sTableFollowList stfl
		ON stfl.TableRID = sr.TableRID
	LEFT JOIN #sRequestList srl
		ON srl.PitTranRID = sr.PitTranRID
	LEFT JOIN cteFirstCheckInDTInSection cfcidt
		ON sr.RollTranNo = cfcidt.RollTranNo
	LEFT JOIN #sPitNeedContactList spncl 
		ON (spncl.AgentCodeIn = '' OR spncl.AgentCodeIn = sr.AgentCodeIn) AND (spncl.PitTranRID = 0 OR spncl.PitTranRID = sr.PitTranRID) AND (spncl.RollTranNo = '' OR spncl.RollTranNo = sr.RollTranNo)
	LEFT JOIN cteAgentBenefits cab -- added on 13/01/2020
		ON sr.AgentCodeIn = cab.AgentCodeIn
	LEFT JOIN cteAgentGift cag -- added on 13/01/2020
		ON sr.AgentCodeIn = cag.AgentCodeIn
	LEFT JOIN ctePurchase cp -- added on 13/01/2020
		ON sr.AgentCodeIn = cp.AgentCodeIn AND cp.wQty > 0
	LEFT JOIN cteAgentActivity caa -- added on 13/01/2020
		ON sr.AgentCodeIn = caa.AgentCodeIn
	WHERE
		(@sIsShiftCut = 'N' OR 
		(@sIsShiftCut = 'Y' AND sfl.TableRID IS NOT NULL AND sr.PitDate <= @sCurrPitDate))
	ORDER BY sr.Seq
	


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

	IF OBJECT_ID('tempdb..#sFollowList') IS NOT NULL 
		DROP TABLE #sFollowList

	IF OBJECT_ID('tempdb..#sPitTranPreviousSeat') IS NOT NULL 
		DROP TABLE #sPitTranPreviousSeat

	IF OBJECT_ID('tempdb..#sTmpUsrList') IS NOT NULL 
		DROP TABLE #sTmpUsrList

	IF OBJECT_ID('tempdb..#sTableFollowList') IS NOT NULL 
		DROP TABLE #sTableFollowList

	IF OBJECT_ID('tempdb..#sPitAuthList') IS NOT NULL 
		DROP TABLE #sPitAuthList

	IF OBJECT_ID('tempdb..#sRequestList') IS NOT NULL 
		DROP TABLE #sRequestList

	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL 
		DROP TABLE #sExcludeLineGrp

	IF OBJECT_ID('tempdb..#sCurrCapitalAmt') IS NOT NULL 
		DROP TABLE #sCurrCapitalAmt

	IF OBJECT_ID('tempdb..#sPrevTableTAmt') IS NOT NULL 
		DROP TABLE #sPrevTableTAmt

	IF OBJECT_ID('tempdb..#sPitTranCapital') IS NOT NULL 
		DROP TABLE #sPitTranCapital

	IF OBJECT_ID('tempdb..#sPitNeedContactList') IS NOT NULL 
		DROP TABLE #sPitNeedContactList	

	IF OBJECT_ID('tempdb..#sNoNeedContactDataList') IS NOT NULL 
		DROP TABLE #sNoNeedContactDataList		

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL 
		DROP TABLE #sCurrRate			
		
END

GO
