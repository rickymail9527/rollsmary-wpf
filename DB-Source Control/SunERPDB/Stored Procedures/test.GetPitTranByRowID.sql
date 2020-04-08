SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetPitTranByRowID]
	/*
		exec [test].[GetPitTranByRowID] 80000000010080
	*/
	@pPitTranRID			BIGINT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
	DECLARE @sResult TABLE (
		PitTranRID				BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		PitDate					DATE,
		PitYear					VARCHAR(4),
		PitMonth				VARCHAR(2),
		CheckInDT				DATETIME2(7),
		CheckOutDT				DATETIME2(7),		-- null
		AgentCodeIn				VARCHAR(14),
		AgentNameDisplay		NVARCHAR(200),
		CustType				VARCHAR(10),
		CustNameDisplay		NVARCHAR(500),
		TableRID				BIGINT,
		SeatType				VARCHAR(5),
		OccupiedTable			CHAR(1),
		SeatID					INT,
		TableUpAmt				NUMERIC(18,4),
		Seat_Display			NVARCHAR(100),
		Rolling					NUMERIC(18,4),
		WinLoss					NUMERIC(18,4),
		TableAmt				NUMERIC(18,4),
		PitAuthType				VARCHAR(10),
		AgentType				VARCHAR(15),
		MDAgentType				VARCHAR(15),
		RollTranNo				VARCHAR(14),
		AgentStaffName			NVARCHAR(50),
		CurrCode				VARCHAR(3),
		ChipCode				VARCHAR(10),
		PlayType				VARCHAR(10),
		FxRate					NUMERIC(12,6),
		OperateType				VARCHAR(5),
		RouteUsrID				VARCHAR(50),
		Remark					NVARCHAR(500),
		SMSRemark				NVARCHAR(500),
		BPlayRefNo				VARCHAR(200),
		StayTime				BIGINT,
		RecStatus				CHAR(1),
		UpdBy					BIGINT,
		UpdDT					DATETIME2(7)
	)
	/*SELECT * FROM @sResult AS sr;
	RETURN;
	--*/

	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
		CustNickName		NVARCHAR(50),
		CustNameDisplay	NVARCHAR(110)
	)

	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		CustNameDisplay	NVARCHAR(500)
	)

	CREATE TABLE #sPitWinLoss (
		PitTranRID			BIGINT,
		PitDate				DATE,
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4),
		IsShiftSum			CHAR(1)
	)

	INSERT INTO #sPitCustTmpList
	(
	    PitTranRID,
	    CustType,
	    ReferRID,
	    CustName,
	    CustNickName,
		CustNameDisplay
	)
	SELECT 		
        ptc.PitTranRID,
        ptc.CustType,
        ptc.ReferRID,
        ptc.CustName,
		ptc.NickName,
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN ' (' + ptc.NickName + ')' ELSE '' END
	FROM dbo.PitTranCust ptc
	WHERE ptc.PitTranRID = @pPitTranRID
	
	-- 拎戶主, 幕老, 伙記名
	UPDATE spctl
	SET
        spctl.CustName = ma.wCName,
        spctl.CustNickName = ma.wNickName,
		CustNameDisplay = ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType IN ('OWNER', 'BOSS', 'STAFF')

	-- 拎實名客人
	UPDATE spctl
	SET
        spctl.CustName = c.CustName,
        spctl.CustNickName = c.NickName,
		CustNameDisplay = c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN dbo.Customer c
		ON spctl.ReferRID = c.RowID
	WHERE 
		spctl.CustType IN ('CUST')

	INSERT INTO #sPitCustList
	(
	    PitTranRID,
	    CustType,
	    CustNameDisplay
	)	
	SELECT 
		spctl.PitTranRID,
		spctl.CustType,
		STUFF(
			(SELECT 
				spctl2.CustNameDisplay + N'、 '
				FROM #sPitCustTmpList spctl2
				WHERE 
					spctl2.PitTranRID = spctl.PitTranRID
					AND spctl2.CustType = spctl.CustType
				FOR XML PATH (''))
				, 1, 0, '')  AS CustNameDisplay
	FROM #sPitCustTmpList spctl

	UPDATE srll SET srll.CustNameDisplay = REPLACE(LEFT(srll.CustNameDisplay, LEN(srll.CustNameDisplay)-1), '+', '')
	FROM #sPitCustList srll
		

	-- 拎Rolling & WinLoss
	INSERT INTO #sPitWinLoss
	(
	    PitTranRID,
		PitDate,
	    Rolling,
	    WinLoss,
	    TableAmt,
		IsShiftSum
	)
	SELECT 
		ptr.PitTranRID,
		ptr.PitDate,
		ptr.Rolling,
		ptr.WinLoss,
		ptr.TableAmt,
		ptr.IsShiftSum
	FROM dbo.PitTranRoll ptr
	WHERE 
		ptr.RecStatus = 'A'
		AND ptr.IsShiftSum = 'Y'
		AND ptr.PitTranRID = @pPitTranRID

	;WITH ctePitSum AS (
		SELECT 
			ptr.PitTranRID,
			ptr.PitDate,
			ptr.Rolling,
			ptr.WinLoss,
			ptr.TableAmt,
			ptr.IsShiftSum
		FROM dbo.PitTranRoll ptr
		WHERE 
			ptr.RecStatus = 'A'
			AND ptr.IsShiftSum = 'N'
			AND ptr.PitTranRID = @pPitTranRID
	)
	UPDATE spwl
	SET 
		spwl.Rolling = cps.Rolling,
		spwl.WinLoss = cps.WinLoss,
		spwl.TableAmt = cps.TableAmt,
		spwl.IsShiftSum = cps.IsShiftSum
	FROM ctePitSum cps
	INNER JOIN #sPitWinLoss spwl
		ON spwl.PitTranRID = cps.PitTranRID
	WHERE 
		cps.PitDate > spwl.PitDate
	
	INSERT INTO @sResult
	SELECT 
		pt.RowID AS PitTranRID,
        pt.CompNo,
        pt.CageCodeIn,
        pt.PitDate,
        pt.PitYear,
        pt.PitMonth,
        pt.CheckInDT,
        pt.CheckOutDT,
        pt.AgentCodeIn,
		ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' END AS AgentNameDisplay,
		spcl.CustType,
        spcl.CustNameDisplay,
		pts.TableRID,
        pts.SeatType,
        pts.OccupiedTable,
        pts.SeatID,
        pts.TableUpAmt,
		mt.wTableCName + ' (' + CASE WHEN pts.SeatType = 'SIT' THEN '' ELSE N'企' END + CAST(pts.SeatID AS VARCHAR(1)) + ')' AS Seat_Display,
		ISNULL(spwl.Rolling, 0) AS Rolling,
        ISNULL(spwl.WinLoss, 0) AS WinLoss,
        ISNULL(spwl.TableAmt, 0) AS TableAmt,
        pt.PitAuthType,
        pt.AgentType,
        pt.MDAgentType,
        pt.RollTranNo,
        pt.AgentStaffName,
        pt.CurrCode,
        pt.ChipCode,
        pt.PlayType,
        pt.FxRate,
        pt.OperateType,
        pt.RouteUsrID,
        pt.Remark,
        pt.SMSRemark,
		ert.wRefNoBPlay AS BPlayRefNo,
		DATEDIFF(MINUTE, pt.CheckInDT, dbo.fnUTC8Now()) AS StayTime,		-- 留枱時間 (分鐘)
        pt.RecStatus,
        pt.UpdBy,
        pt.UpdDT
	FROM dbo.PitTran pt
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = pt.AgentCodeIn
	INNER JOIN RollsMary.dbo.eRollTran ert
		ON ert.wTranNo = pt.RollTranNo
	LEFT JOIN #sPitCustList spcl
		ON pt.RowID = spcl.PitTranRID
	LEFT JOIN dbo.PitTranSeat pts
		ON pt.RowID = pts.PitTranRID
		AND pts.RecStatus = 'A'
	LEFT JOIN #sPitWinLoss spwl
		ON pt.RowID = spwl.PitTranRID
	LEFT JOIN RollsMary.dbo.mTable mt
		ON mt.RowID = pts.TableRID
		AND mt.wCompNo = pt.CompNo
		AND mt.wCageCodeIn = pt.CageCodeIn
	WHERE 
		pt.RowID = @pPitTranRID
		AND((pt.AgentType = 'AGENT' AND spcl.CustType IN ('CUST', 'WALKIN'))
		OR pt.AgentType = 'GAMBLERS' AND spcl.CustType IN ('OWNER', 'BOSS'))

	SELECT * FROM @sResult AS sr;

	IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL 
		DROP TABLE #sPitCustTmpList

	IF OBJECT_ID('tempdb..#sPitCustList') IS NOT NULL 
		DROP TABLE #sPitCustList

	IF OBJECT_ID('tempdb..#sPitWinLoss') IS NOT NULL 
		DROP TABLE #sPitWinLoss
END




GO
