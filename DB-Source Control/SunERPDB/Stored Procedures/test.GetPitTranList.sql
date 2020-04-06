SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetPitTranList] (
	/*
	版面：iPad場面平面圖客人List

	EXEC [test].[GetPitTranList] 80, '8000000001'
	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentCName			NVARCHAR(50),
		OperatorName		NVARCHAR(50),
		PitStatus			CHAR(1),
		TableCName			NVARCHAR(20),
		CustomerName        NVARCHAR(50),
		CheckInDT			DATETIME2(7),		
		CheckOutDT			DATETIME2(7),
		CapitalDisplay      VARCHAR(200),
		LeaveDisplay		VARCHAR(200),
		AgentTranType		VARCHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500),
		MachineName		    nvarchar(100),
		CurrCode            VARCHAR(3),
		TotalCapitalAmt     Numeric(18,4),
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),         
		RollTranStatus      CHAR(1),
		RollTranNo			VARCHAR(14),
		TelBetSessionID     BIGINT,		
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,	
		PitPadStaffCName	NVARCHAR(30),
		PitPadUpdBy         BIGINT,
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		Seq					INT
	)
	--*/

	CREATE TABLE #sDataList (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		OperatorName		NVARCHAR(50),
		PitStatus			CHAR(1),
		TableCName			NVARCHAR(20),
		CustomerName        NVARCHAR(50),
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		CapitalDisplay      VARCHAR(200),
		LeaveDisplay		VARCHAR(200),
		AgentTranType		VARCHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500),
		MachineName		    nvarchar(100),
		CurrCode            VARCHAR(3),
		TotalCapitalAmt     Numeric(18,4),
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		RollTranStatus      CHAR(1),
		RollTranNo			VARCHAR(14),
		TelBetSessionID     BIGINT,
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,
		PitPadStaffCName	NVARCHAR(30),
		PitPadUpdBy         BIGINT,
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		Seq					INT
	)

	CREATE TABLE #sAgentLst (
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentCName			NVARCHAR(50),
	)
	CREATE CLUSTERED INDEX idx_sAgentLst ON #sAgentLst(AgentCodeIn)

	CREATE TABLE #sAgentRollLst (
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		CurrCode			VARCHAR(3),
		AgentTranType		VARCHAR(1),
		RefNoOperate		VARCHAR(200),
		RefNoBPlay			VARCHAR(200),
		TelBetSessionID     BIGINT,
		IsHighlyValued		VARCHAR(1),
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT,
		RollTranStatus		CHAR(1)
	)
	CREATE CLUSTERED INDEX idx_sAgentRollLst ON #sAgentRollLst(AgentCodeIn)

	CREATE TABLE #sPitTranList (
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		RollTranNo			VARCHAR(14),		
		PitStatus			CHAR(1),
		Remark				NVARCHAR(500),
		SMSRemark			NVARCHAR(500)
	)

	CREATE TABLE #sPitTranSeat (
		PitTranRID			BIGINT,
		TableRID			BIGINT,
		TableCName			NVARCHAR(20),
	)

	CREATE TABLE #sPitCapital (
		PitTranRID					BIGINT,
		TotalCapitalAmt				NUMERIC(18,4),
		LeaveAmt					NUMERIC(18,4),
		CapitalAmt_M_Display		VARCHAR(20),
		CapitalAmt_C_Display		VARCHAR(20),
		CapitalAmt_NN_Display		VARCHAR(20),
		LeaveAmt_M_Display			VARCHAR(20),
		LeaveAmt_C_Display			VARCHAR(20),
		LeaveAmt_NN_Display			VARCHAR(20),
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
		CustName_Display	NVARCHAR(110)
	)

	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		CustName_Display	NVARCHAR(500),
		OperatorName		NVARCHAR(500)
	)
	DECLARE 
		@sNowDateTime		DATETIME2(7),
		@sShiftStartTime	DATETIME2(7)


	SELECT 
		@sShiftStartTime = ps.StartDT 
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @pCompNo
		AND ps.CageCodeIn = @pCageCodeIn
		AND ps.EndDT = [dbo].[fnShiftCurrEndDT]()

	INSERT INTO #sAgentRollLst
	(
		AgentCodeIn,
		RollTranNo,
		CurrCode,
		AgentTranType,
		RefNoOperate,
		RefNoBPlay,
		TelBetSessionID,
		IsHighlyValued,
		OnSiteContactBy,
		FollowBy,
		RollTranStatus
	)
	SELECT 
		ert.wAgentCodeIn,
		ert.wTranNo,
		ert.wCurrCode,
		(CASE WHEN ISNULL(ert.wRefNoOperate, '') <> '' THEN 'Y' WHEN ISNULL(ert.wRefNoBPlay, '') <> '' THEN 'B' WHEN ISNULL(ert.wCurrCode, '') = 'CNY' THEN 'R' ELSE '' END),
		ISNULL(ert.wRefNoOperate, ''),
		ISNULL(ert.wRefNoBPlay, ''),
		ISNULL(ert.wTelbSessionID, 0),
		ISNULL(mai.wValue, 'N'),
		ISNULL(emcn.wOnSiteContactBy, 0),		
		ISNULL(emcn.wFollowBy, 0),
		ert.wStatus
	FROM RollsMary.dbo.eRollTran ert
	LEFT JOIN RollsMary.dbo.eMDContactNotes emcn
		ON emcn.wRollTranNo = ert.wTranNo
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai
	ON mai.wAgentCodeIn = ert.wAgentCodeIn
	AND mai.wType = 'HIGHLY_VALUED'
	WHERE 
		ert.wCompNo = @pCompNo
		AND (@pCageCodeIn = '' OR ert.wCageCodeIn = @pCageCodeIn);

	-- 拎PitTran Data
	INSERT INTO #sPitTranList
	(
		PitTranRID,
		AgentCodeIn,
		CheckInDT,
		CheckOutDT,
		RollTranNo,
		PitStatus,
		Remark,
		SMSRemark
	)
	SELECT 
		pt.RowID,
		pt.AgentCodeIn,
		pt.CheckInDT,
		pt.CheckOutDT,
		pt.RollTranNo,
		pt.RecStatus AS PitStatus,
		pt.Remark,
		pt.SMSRemark
	FROM dbo.PitTran pt
	WHERE 
		pt.CompNo = @pCompNo
		AND pt.CageCodeIn = @pCageCodeIn
		AND 
			(pt.RecStatus = 'A'  -- 在場
			OR (pt.RecStatus = 'T' AND pt.CheckOutDT >= @sShiftStartTime)) -- 已離場
		

	-- 拎賭枱資料
	INSERT INTO #sPitTranSeat
	(
	    PitTranRID,
	    TableRID,
	    TableCName
	)
	SELECT 
		pts.PitTranRID,
		pts.TableRID,
		mt.wTableCName
	FROM dbo.PitTranSeat pts
	INNER JOIN #sPitTranList sptl
		ON sptl.PitTranRID = pts.PitTranRID
	INNER JOIN RollsMary.dbo.mTable mt
		ON mt.RowID = pts.TableRID
		AND mt.wCompNo = @pCompNo
		AND mt.wCageCodeIn = @pCageCodeIn
	WHERE 
		pts.RecStatus = 'A'


	-- 拎本金
	;WITH cteCapitalAmt AS (
		SELECT 
			ptc.PitTranRID,
			SUM(CASE WHEN ptc.AmtType IN ( 'M', 'MM', 'CMM', 'SM', 'WKM' ) AND ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) / 10000 AS CapitalAmt_M,
			SUM(CASE WHEN ptc.AmtType IN ( 'C', 'WC', 'CC', 'CA', 'CCRD', 'WKC' ) AND ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) / 10000 AS CapitalAmt_C,
			SUM(CASE WHEN ptc.AmtType = 'CH' AND ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) / 10000 AS CapitalAmt_NN,
			SUM(CASE WHEN ptc.AmtType IN ( 'M', 'MM', 'CMM', 'SM', 'WKM' ) AND ptc.RecType = 'LEAVE' THEN ptc.Amt ELSE 0 END) / 10000 AS LeaveAmt_M,
			SUM(CASE WHEN ptc.AmtType IN ( 'C', 'WC', 'CC', 'CA', 'CCRD', 'WKC' ) AND ptc.RecType = 'LEAVE' THEN ptc.Amt ELSE 0 END) / 10000 AS LeaveAmt_C,
			SUM(CASE WHEN ptc.AmtType = 'CH' AND ptc.RecType = 'LEAVE' THEN ptc.Amt ELSE 0 END) / 10000 AS LeaveAmt_NN
		FROM dbo.PitTranCapital ptc
		INNER JOIN #sPitTranList sptl
			ON sptl.PitTranRID = ptc.PitTranRID
		GROUP 
		BY ptc.PitTranRID
	)
	INSERT INTO #sPitCapital
	(
		PitTranRID,
		TotalCapitalAmt,
		LeaveAmt,
		CapitalAmt_M_Display,
		CapitalAmt_C_Display,
		CapitalAmt_NN_Display,
		LeaveAmt_M_Display,
		LeaveAmt_C_Display,
		LeaveAmt_NN_Display
	)
	SELECT 
		cca.PitTranRID,
		(cca.CapitalAmt_M + cca.CapitalAmt_C + cca.CapitalAmt_NN) * 10000 AS TotalCapitalAmt,
		(LeaveAmt_M + LeaveAmt_C + LeaveAmt_NN) AS LeaveAmt,
		CASE WHEN cca.CapitalAmt_M > 0 THEN CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_M) AS VARCHAR(10)) + 'M + ' ELSE '' END AS CapitalAmt_MDisplay,
		CASE WHEN cca.CapitalAmt_C > 0 THEN CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_C) AS VARCHAR(10)) + 'C + ' ELSE '' END AS CapitalAmt_CDisplay,
		CASE WHEN cca.CapitalAmt_NN > 0 THEN CAST(CONVERT(DOUBLE PRECISION, cca.CapitalAmt_NN) AS VARCHAR(10)) + 'NN + ' ELSE '' END AS CapitalAmt_NNDisplay,
		CASE WHEN cca.LeaveAmt_M > 0 THEN CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_M) AS VARCHAR(10)) + 'M + ' ELSE '' END AS LeaveAmt_MDisplay,
		CASE WHEN cca.LeaveAmt_C > 0 THEN CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_C) AS VARCHAR(10)) + 'C + ' ELSE '' END AS LeaveAmt_CDisplay,
		CASE WHEN cca.LeaveAmt_NN > 0 THEN CAST(CONVERT(DOUBLE PRECISION, cca.LeaveAmt_NN) AS VARCHAR(10)) + 'NN + ' ELSE '' END AS LeaveAmt_NNDisplay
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
	), cteMaxPitRoll AS (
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
			ptr.PitDate)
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
	FROM dbo.PitTranRoll ptr
	INNER JOIN cteMaxPitRoll sptl
		ON sptl.PitTranRID = ptr.PitTranRID
		AND sptl.CrtTimestamp = ptr.CrtTimestamp
		AND sptl.PitDate = ptr.PitDate;


	INSERT INTO #sPitCustTmpList
	(
		PitTranRID,
		CustType,
		ReferRID,
		CustName,
		CustNickName,
		CustName_Display
	)
	SELECT 
		ptc.PitTranRID,
		ptc.CustType,
		ptc.ReferRID,
		ptc.CustName,
		ptc.NickName AS CustNickName,
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN	' (' + ptc.NickName + ')'	ELSE ''	END AS CustName_Display
	FROM dbo.PitTranCust ptc
	INNER JOIN #sPitTranList sptl
		ON sptl.PitTranRID = ptc.PitTranRID;

	
	
	-- 拎WALKIN客人名
	UPDATE spctl
	SET CustName_Display = spctl.CustName + CASE WHEN spctl.CustNickName <> '' THEN	' (' + spctl.CustNickName + ')'	ELSE ''	END
	FROM #sPitCustTmpList spctl
	WHERE spctl.CustType IN ( 'WALKIN' );
		
	--SELECT * FROM #sPitCustTmpList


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

	-- 拎實名客人
	UPDATE spctl
	SET spctl.CustName = c.CustName,
		spctl.CustNickName = c.NickName,
		CustName_Display = c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')'	ELSE ''	END
	FROM #sPitCustTmpList spctl
	INNER JOIN dbo.Customer c
		ON spctl.ReferRID = c.RowID
	WHERE 
		spctl.CustType IN ( 'CUST' );


	INSERT INTO #sPitCustList
	(
		PitTranRID,
		CustType,
		CustName_Display,
		OperatorName
	)
	SELECT 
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
		CASE WHEN spctl.CustType NOT IN ( 'WALKIN', 'CUST' ) THEN
			STUFF(
			(
				SELECT spctl2.CustName_Display + N'、 '
				FROM #sPitCustTmpList spctl2
				WHERE spctl2.PitTranRID = spctl.PitTranRID
						AND spctl2.CustType = spctl.CustType
				FOR XML PATH('')
			), 1, 0, '') ELSE '' END AS OperatorName
	FROM #sPitCustTmpList spctl;
	
	UPDATE srll
	SET 
		srll.CustName_Display = REPLACE(LEFT(srll.CustName_Display, LEN(srll.CustName_Display) - 1), '+', ''),
		srll.OperatorName = CASE WHEN srll.OperatorName <> '' THEN REPLACE(LEFT(srll.OperatorName, LEN(srll.OperatorName) - 1), '+', '') ELSE srll.OperatorName END
	FROM #sPitCustList srll;

	--拎MacAddress同updDt
	;WITH ctePitLatestRecord AS (
		SELECT 
			MAX(ptsms.CrtTimestamp) AS CrtTimestamp,
			ptsms.PitTranRID
		FROM dbo.PitTranSMS ptsms
		INNER JOIN #sPitTranList sdl
			ON sdl.PitTranRID = ptsms.PitTranRID
		WHERE ptsms.InputType = 'PITPAD'
		GROUP BY ptsms.PitTranRID
	), 
	ctePitMachineData AS (
		SELECT 
			ptsms.PitTranRID,
			pr.MachineName,
			ptsms.UpdBy,
			mu.wCName
		FROM dbo.PitTranSMS ptsms
		INNER JOIN #sPitTranList sdl
			ON sdl.PitTranRID = ptsms.PitTranRID
		INNER JOIN ctePitLatestRecord cplr
			ON cplr.CrtTimestamp = ptsms.CrtTimestamp
		INNER JOIN dbo.PitRegister pr
			ON pr.MacAddress = ptsms.MacAddress
		LEFT JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = ptsms.UpdBy
		WHERE 
			ptsms.InputType = 'PITPAD'
	)
	INSERT INTO #sDataList
	(
	    PitTranRID,
	    AgentCodeIn,
	    OperatorName,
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
	    MachineName,
	    CurrCode,
	    TotalCapitalAmt,
	    Rolling,
	    WinLoss,
	    RollTranStatus,
	    RollTranNo,
	    TelBetSessionID,
	    OnSiteContactBy,
	    FollowBy,
	    PitPadStaffCName,
	    PitPadUpdBy,
		RefNoOperate,
		RefNoBPlay,
		Seq
	)
	SELECT 
		sptl.PitTranRID,
		sptl.AgentCodeIn,
		CASE WHEN ISNULL(spcl.OperatorName, '') = '' THEN '' ELSE spcl.OperatorName END,
		sptl.PitStatus,
		ISNULL(spts.TableCName, ''),
		ISNULL(spcl.CustName_Display, ''),
		sptl.CheckInDT,
		sptl.CheckOutDT,
		CASE WHEN spc.PitTranRID IS NULL THEN 
			''
		ELSE 
			LEFT(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display, 
			CASE WHEN (LEN(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display) - 2) > 0 THEN LEN(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display) - 2 ELSE 0 END)
		END AS CapitalDisplay,
		CASE WHEN spc.PitTranRID IS NULL THEN
			''
		ELSE
			LEFT(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display, 
			CASE WHEN (LEN(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display) - 2) > 0 THEN LEN(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display) - 2 ELSE 0 END)
		END AS LeaveDisplay,
		sarl.AgentTranType,
		sptl.Remark,
		sptl.SMSRemark,
		ISNULL(cpma.MachineName, ''),
		sarl.CurrCode,
		ISNULL(spc.TotalCapitalAmt, 0),
		ISNULL(spwl.Rolling, 0),
		ISNULL(spwl.WinLoss, 0),
		sarl.RollTranStatus,
		sptl.RollTranNo,
		sarl.TelBetSessionID,
		sarl.OnSiteContactBy,
		sarl.FollowBy,
		ISNULL(cpma.wCName, '') AS PitPadStaffCName,
		ISNULL(cpma.UpdBy, 0) AS UpdBy,
		sarl.RefNoOperate,
		sarl.RefNoBPlay,
		1 - CASE WHEN sarl.IsHighlyValued = 'Y' THEN 1 ELSE 0 END
	FROM #sPitTranList sptl
	INNER JOIN #sAgentRollLst sarl
		ON sarl.AgentCodeIn = sptl.AgentCodeIn
		AND sarl.RollTranNo = sptl.RollTranNo
	LEFT JOIN #sPitTranSeat spts
		ON spts.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitCustList spcl
		ON spcl.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitCapital spc
		ON spc.PitTranRID = sptl.PitTranRID
	LEFT JOIN #sPitWinLoss spwl
		ON spwl.PitTranRID = sptl.PitTranRID
	LEFT JOIN ctePitMachineData cpma
		ON sptl.PitTranRID = cpma.PitTranRID;

	SET @sNowDateTime = dbo.fnUTC8Now();
	-- 轉碼卡入場客人
	INSERT INTO #sDataList
	(
		PitTranRID,
		AgentCodeIn,
		OperatorName,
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
		MachineName,
		CurrCode,
		TotalCapitalAmt,
		Rolling,
		WinLoss,
		RollTranStatus,
		RollTranNo,
		TelBetSessionID,
		OnSiteContactBy,
		FollowBy,
		PitPadStaffCName,
		PitPadUpdBy,
		RefNoOperate,
		RefNoBPlay,
		Seq
	)
	SELECT 
		0 AS PitTranRID,
		sarl.AgentCodeIn,
		'' AS OperatorName,
		'' AS PitStatus,
		'' AS TableCName,
		'' AS CustomerName,
		@sNowDateTime AS CheckInDT,
		NULL AS CheckOutDT,
		'' AS CapitalDisplay,
		'' AS LeaveDisplay,
		sarl.AgentTranType AS AgentTranType,
		'' AS Remark,
		'' AS SMSRemark,
		'' AS MachineName,
		sarl.CurrCode AS CurrCode,
		0 AS TotalCapitalAmt,
		0 AS Rolling,
		0 AS WinLoss,
		sarl.RollTranStatus AS RollTranStatus,
		sarl.RollTranNo AS RollTranNo,
		sarl.TelBetSessionID AS TelBetSessionID,
		sarl.OnSiteContactBy AS OnSiteContactBy,
		sarl.FollowBy AS FollowBy,
		'',
		0,
		sarl.RefNoOperate,
		sarl.RefNoBPlay,
		1 - CASE WHEN sarl.IsHighlyValued = 'Y' THEN 1 ELSE 0 END
	FROM #sAgentRollLst sarl
		LEFT JOIN #sPitTranList sptl
			ON sptl.AgentCodeIn = sarl.AgentCodeIn
			   AND sptl.RollTranNo = sarl.RollTranNo
	WHERE sptl.PitTranRID IS NULL
		  AND sarl.RollTranStatus = 'O'

	-- Output
	SELECT 
		sdl.PitTranRID,
		sdl.AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		ma.wCName AS AgentCName,
		sdl.OperatorName,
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
		sdl.MachineName,
		sdl.CurrCode,
		sdl.TotalCapitalAmt,
		sdl.Rolling,
		sdl.WinLoss,
		sdl.RollTranStatus,
		sdl.RollTranNo,
		sdl.TelBetSessionID,
		sdl.OnSiteContactBy,
		sdl.FollowBy,
		sdl.PitPadStaffCName,
		sdl.PitPadUpdBy,
		sdl.RefNoOperate,
		sdl.RefNoBPlay,
		sdl.Seq
	FROM #sDataList sdl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = sdl.AgentCodeIn


	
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
END









GO
