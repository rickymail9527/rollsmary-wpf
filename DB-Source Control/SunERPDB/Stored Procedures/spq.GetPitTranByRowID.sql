SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranByRowID](
	/*
		exec [spq].[GetPitTranByRowID] 80000000010691,'2019-02-28'
	*/
	@pPitTranRID			BIGINT,
	@pPitDate			DATE
)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	--DECLARE
	--@pPitTranRID			BIGINT = 80000000011173,
	--@pPitDate			DATE = ''
/*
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
		CustNameDisplay			NVARCHAR(500),
		TableRID				BIGINT,
		SeatType				VARCHAR(5),
		OccupiedTable			CHAR(1),
		OccupiedRoom			CHAR(1), -- added on 10/10/2019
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
		RollTranSection			INT,
		AgentStaffName			NVARCHAR(50),
		CurrCode				VARCHAR(3),
		ChipCode				VARCHAR(10),
		PlayType				VARCHAR(10),
		PlayTypeDisplay			NVARCHAR(20),
		FxRate					NUMERIC(12,6),
		OperateType				VARCHAR(5),
		RouteUsrID				VARCHAR(50),
		Remark					NVARCHAR(500),
		SMSRemark				NVARCHAR(500),
		BPlayRefNo				VARCHAR(200),
		StayTime				BIGINT,
		RecStatus				CHAR(1),
		Photo					VARBINARY(MAX),  --null
		TmpTableAmt				NUMERIC(18,4),
		UpdByCName				NVARCHAR(50),
		LastTableAmt			NUMERIC(18,4),  
		LastTableAmtDisplay		VARCHAR(50),
		TotalWinLoss			NUMERIC(18,4), 
		IsNextShiftCheckIn		CHAR(1),
		IsNextShiftCheckOut		CHAR(1),
		CheckOutPitDate			DATE,             --null
		UpdBy					BIGINT,
		UpdDT					DATETIME2(7),
		ProgramDisplay			NVARCHAR(44) -- added on 30/01/2020
		IsAnonymous				CHAR(1),
		AnonymousName			VARCHAR(5),
		MemberClubCode			VARCHAR(30), -- added on 27/11/2020
		MemberCodeID			VARCHAR(50), -- added on 27/11/2020
		PitRemark				NVARCHAR(500), -- added on 05/11/2021
		PitTranRollUpdDTStr		VARCHAR(30),
		PitTranSeatUpdDTStr		VARCHAR(30)
	)	
	--*/
	
	DECLARE 
		@sTotalWinLoss		NUMERIC(18,4) = 0,
		@sPrePitDate		DATE, 
		@sCurrCapital		NUMERIC(18,4) = 0, 
		@sPrevTableAmt		NUMERIC(18,4) = 0,
		@sPitTranRollUpdDTStr			VARCHAR(30),
		@sPitTranSeatUpdDTStr			VARCHAR(30);

	
	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
		CustNickName		NVARCHAR(50),
		CustNameDisplay		NVARCHAR(110),
		IsCust				CHAR(1)
	)

	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		CustNameDisplay		NVARCHAR(500),
		IsCust				CHAR(1)
	)

	CREATE TABLE #sPitWinLoss (
		PitTranRID			BIGINT,
		PitDate				DATE,
		Rolling				NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4),
		TmpTableAmt			NUMERIC(18,4),
		IsShiftSum			CHAR(1)
	)

	CREATE TABLE #sPitTran (
		PitTranRID				BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		PitDate					DATE,
		PitYear					VARCHAR(4),
		PitMonth				VARCHAR(2),
		CheckInDT				DATETIME2(7),
		CheckOutDT				DATETIME2(7),		-- null
		AgentCodeIn				VARCHAR(14),
		CustType				VARCHAR(10),
		CustNameDisplay			NVARCHAR(500),
		TableRID				BIGINT,
		SeatType				VARCHAR(5),
		OccupiedTable			CHAR(1),
		OccupiedRoom			CHAR(1), -- added on 10/10/2019
		SeatID					INT,
		TableUpAmt				NUMERIC(18,4),
		Rolling					NUMERIC(18,4),
		WinLoss					NUMERIC(18,4),
		TableAmt				NUMERIC(18,4),
		PitAuthType				VARCHAR(10),
		AgentType				VARCHAR(15),
		MDAgentType				VARCHAR(15),
		RollTranNo				VARCHAR(14),
		RollTranSection			INT,
		AgentStaffName			NVARCHAR(50),
		CurrCode				VARCHAR(3),
		ChipCode				VARCHAR(10),
		PlayType				VARCHAR(10),
		FxRate					NUMERIC(12,6),
		OperateType				VARCHAR(5),
		RouteUsrID				VARCHAR(50),
		Remark					NVARCHAR(500),
		SMSRemark				NVARCHAR(500),		
		RecStatus				CHAR(1),
		TmpTableAmt				NUMERIC(18,4),	
		IsNextShiftCheckIn		CHAR(1),
		IsNextShiftCheckOut		CHAR(1),
		CheckOutPitDate			DATE,
		IsAnonymous				CHAR(1),
		AnonymousName			VARCHAR(5),
		UpdBy					BIGINT,
		UpdDT					DATETIME2(7),
		MemberClubCode			VARCHAR(30), -- added on 27/11/2020
		MemberCodeID			VARCHAR(50), -- added on 27/11/2020
		PitRemark				NVARCHAR(500) -- added on 05/11/2021
	)

	CREATE TABLE #sTmpPitTran(
		RowID				BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		PitDate					DATE,
		PitYear					VARCHAR(4),
		PitMonth				VARCHAR(2),
		CheckInDT				DATETIME2(7),
		CheckOutDT				DATETIME2(7),		-- null
		AgentCodeIn				VARCHAR(14),
		PitAuthType				VARCHAR(10),
		AgentType				VARCHAR(15),
		MDAgentType				VARCHAR(15),
		RollTranNo				VARCHAR(14),
		RollTranSection			INT,
		AgentStaffName			NVARCHAR(50),
		CurrCode				VARCHAR(3),
		ChipCode				VARCHAR(10),
		PlayType				VARCHAR(10),
		FxRate					NUMERIC(12,6),
		OperateType				VARCHAR(5),
		RouteUsrID				VARCHAR(50),
		Remark					NVARCHAR(500),
		SMSRemark				NVARCHAR(500),		
		RecStatus				CHAR(1),
		IsNextShiftCheckIn		CHAR(1),
		IsNextShiftCheckOut		CHAR(1),
		CheckOutPitDate			DATE,
		IsAnonymous				CHAR(1),
		AnonymousName			VARCHAR(5),
		UpdBy					BIGINT,
		UpdDT					DATETIME2(7),
		MemberClubCode			VARCHAR(30), -- added on 27/11/2020
		MemberCodeID			VARCHAR(50), -- added on 27/11/2020
		PitRemark				NVARCHAR(500) -- added on 05/11/2021
	)

	CREATE TABLE #sWinLoss (		
		TotalWinLoss			NUMERIC(18,4)
	)

	CREATE TABLE #sPlayTypeDisplay (
		PlayType			VARCHAR(10),
		PlayTypeDisplay		NVARCHAR(20)
	)

	CREATE TABLE #sRollTranDetail (
	PitTranRID				BIGINT,
	RefNoBPlay				VARCHAR(200),
	RollTranNo				VARCHAR(14),
	Ratio					NUMERIC(18,4)
	)
	INSERT INTO #sTmpPitTran
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    PitYear,
	    PitMonth,
	    CheckInDT,
	    CheckOutDT,
	    AgentCodeIn,
	    PitAuthType,
	    AgentType,
	    MDAgentType,
	    RollTranNo,
		RollTranSection,
	    AgentStaffName,
	    CurrCode,
	    ChipCode,
	    PlayType,
	    FxRate,
	    OperateType,
	    RouteUsrID,
	    Remark,
	    SMSRemark,
	    RecStatus,
	    IsNextShiftCheckIn,
	    IsNextShiftCheckOut,
	    CheckOutPitDate,
		IsAnonymous,
		AnonymousName,
	    UpdBy,
	    UpdDT,
		MemberClubCode, -- added on 27/11/2020
		MemberCodeID, -- added on 27/11/2020
		PitRemark	 -- added on 05/11/2021
	)
	SELECT 
		pt.RowID,
        pt.CompNo,
        pt.CageCodeIn,
        pt.PitDate,
        pt.PitYear,
        pt.PitMonth,
        pt.CheckInDT,
        pt.CheckOutDT,
        pt.AgentCodeIn,
        pt.PitAuthType,
        pt.AgentType,
        pt.MDAgentType,
        pt.RollTranNo,
		pt.RollTranSection,
        pt.AgentStaffName,
        pt.CurrCode,
        pt.ChipCode,
        pt.PlayType,
        pt.FxRate,
        pt.OperateType,
        pt.RouteUsrID,
        pt.Remark,
        pt.SMSRemark,
        pt.RecStatus,
		pt.IsNextShiftCheckIn,
		pt.IsNextShiftCheckOut,
		pt.CheckOutPitDate,
		pt.IsAnonymous,
		pt.AnonymousName,
        pt.UpdBy,
        pt.UpdDT,
		pt.MemberClubCode, -- added on 27/11/2020
		pt.MemberCodeID, -- added on 27/11/2020
		pt.PitRemark	-- added on 05/11/2021
	FROM dbo.PitTran pt
	WHERE RowID = @pPitTranRID

	DECLARE @sIsBackDay CHAR(1) = 'Y',
	@sCurShiftEndDT DATETIME2(7)

	SELECT @sCurShiftEndDT = dbo.fnShiftCurrEndDT()  
	--如果冇入@pPitDate, 拎現更
	IF @pPitDate = ''
	BEGIN
		SELECT 
			@pPitDate = ps.PitDate
		FROM dbo.PitShift ps
		INNER JOIN #sTmpPitTran stpt ON ps.CompNo = stpt.CompNo AND stpt.CageCodeIn = ps.CageCodeIn
		WHERE 
			 ps.EndDT = @sCurShiftEndDT
			OR (ps.PitDate = @pPitDate AND @pPitDate <> '')
			
	END

	SELECT @sIsBackDay = CASE WHEN pts.PitDate = @pPitDate THEN 'N' ELSE 'Y' END
	FROM dbo.PitShift pts 
	INNER JOIN #sTmpPitTran stpt ON pts.CompNo = stpt.CompNo AND stpt.CageCodeIn = pts.CageCodeIn
	WHERE pts.EndDT = @sCurShiftEndDT


	INSERT INTO #sPlayTypeDisplay
	(
	    PlayType,
	    PlayTypeDisplay
	)
	SELECT RecCode, Title FROM dbo.LookUpItem WHERE RecType = 'PIT_PLAY_TYPE'
   
	INSERT INTO #sPitCustTmpList
	(
	    PitTranRID,
	    CustType,
	    ReferRID,
	    CustName,
	    CustNickName,
		CustNameDisplay,
		IsCust
	)
	SELECT 		
        ptc.PitTranRID,
        ptc.CustType,
        ptc.ReferRID,
        ptc.CustName,
		ptc.NickName,
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN ' (' + ptc.NickName + ')' ELSE '' END,
		ptc.IsCust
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

	-- 拎電投名
	UPDATE spctl
	SET
        spctl.CustName = mc.wTelbCustomerID ,   
		spctl.CustNameDisplay = mc.wTelbCustomerID 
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
	    CustNameDisplay,
		IsCust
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
					AND spctl2.IsCust = 'Y'
				FOR XML PATH (''))
				, 1, 0, '')  AS CustNameDisplay,
		spctl.IsCust
	FROM #sPitCustTmpList spctl


	UPDATE srll SET srll.CustNameDisplay = REPLACE(LEFT(srll.CustNameDisplay, LEN(srll.CustNameDisplay)-1), '+', '')
	FROM #sPitCustList srll
	
	
	-- 拎Rolling & WinLoss			
	;WITH cteTmpPitTranRoll AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			ptr.PitDate,
			ptr.Rolling,
			ptr.WinLoss,
			ptr.TableAmt,
			ptr.TmpTableAmt,
			ptr.IsShiftSum
		FROM PitTranRoll ptr		
		WHERE 
			ptr.PitDate = @pPitDate
			AND ptr.PitTranRID = @pPitTranRID
	)	
	INSERT INTO #sPitWinLoss
	(
	    PitTranRID,
		PitDate,
	    Rolling,
	    WinLoss,
	    TableAmt,
		TmpTableAmt,
		IsShiftSum
	)
	SELECT
		TOP 1 
		ptr.PitTranRID,
		ptr.PitDate,
		ptr.Rolling,
		ptr.WinLoss,
		ptr.TableAmt,
		ptr.TmpTableAmt,
		ptr.IsShiftSum
	FROM cteTmpPitTranRoll ptr
	WHERE 
		ptr.RowNum = 1
	
	INSERT INTO #sPitTran
	(
	    PitTranRID,
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    PitYear,
	    PitMonth,
	    CheckInDT,
	    CheckOutDT,
	    AgentCodeIn,
	    CustType,
	    CustNameDisplay,
	    TableRID,
	    SeatType,
	    OccupiedTable,
		OccupiedRoom, -- added on 10/10/2019
	    SeatID,
	    TableUpAmt,
	    Rolling,
	    WinLoss,
	    TableAmt,
	    PitAuthType,
	    AgentType,
	    MDAgentType,
	    RollTranNo,
		RollTranSection,
	    AgentStaffName,
	    CurrCode,
	    ChipCode,
	    PlayType,
	    FxRate,
	    OperateType,
	    RouteUsrID,
	    Remark,
	    SMSRemark,
	    RecStatus,
	    TmpTableAmt,
	    IsNextShiftCheckIn,
	    IsNextShiftCheckOut,
	    CheckOutPitDate,
		IsAnonymous,
		AnonymousName,
	    UpdBy,
	    UpdDT,
		MemberClubCode, -- added on 27/11/2020
		MemberCodeID, -- added on 27/11/2020
		PitRemark	-- added on 05/11/2021
	)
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
		spcl.CustType,
		spcl.CustNameDisplay,
		ISNULL(pts.TableRID, 0) AS TableRID,
		ISNULL(pts.SeatType, '') AS SeatType,
		ISNULL(pts.OccupiedTable, '') AS OccupiedTable,
		ISNULL(pts.OccupiedRoom, '') AS OccupiedRoom, -- added on 10/10/2019
		ISNULL(pts.SeatID, 0) AS SeatID,
		ISNULL(pts.TableUpAmt, 0) AS TableUpAmt,
		ISNULL(spwl.Rolling, 0) AS Rolling,
		ISNULL(spwl.WinLoss, 0) AS WinLoss,
		ISNULL(spwl.TableAmt, 0) AS TableAmt,
		pt.PitAuthType,
		pt.AgentType,
		pt.MDAgentType,
		pt.RollTranNo,
		pt.RollTranSection,
		pt.AgentStaffName,
		pt.CurrCode,
		pt.ChipCode,
		pt.PlayType,
		pt.FxRate,
		pt.OperateType,
		pt.RouteUsrID,
		pt.Remark,
		pt.SMSRemark,
		pt.RecStatus,
		ISNULL(spwl.TmpTableAmt, 0) AS TmpTableAmt,
		pt.IsNextShiftCheckIn,
		pt.IsNextShiftCheckOut,
		pt.CheckOutPitDate,
		pt.IsAnonymous,
		pt.AnonymousName,
		ISNULL(pts2.UpdBy, pt.UpdBy) AS UpdBy,
		ISNULL(pts2.UpdDT, pt.UpdDT) AS UpdDT,
		pt.MemberClubCode, -- added on 27/11/2020
		pt.MemberCodeID, -- added on 27/11/2020
		pt.PitRemark	 -- added on 05/11/2021
	FROM #sTmpPitTran pt
	LEFT JOIN #sPitCustList spcl
		ON pt.RowID = spcl.PitTranRID
		AND spcl.IsCust = 'Y'
	LEFT JOIN dbo.PitTranSeat pts
		ON pt.RowID = pts.PitTranRID
		AND pts.RecStatus IN ('A', 'P')
	LEFT JOIN #sPitWinLoss spwl
		ON pt.RowID = spwl.PitTranRID
	LEFT JOIN dbo.PitTranSMS pts2
		ON pt.RowID = pts2.PitTranRID
		AND pts2.RecStatus = 'A'
	--WHERE 
	--	(
	--		(pt.AgentType = 'AGENT' AND spcl.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
	--		OR pt.AgentType = 'GAMBLERS' AND spcl.CustType IN ('OWNER', 'BOSS'))

	INSERT INTO #sWinLoss
	(
		TotalWinLoss
	)
	EXEC spa.CalWinLoss @pPitTranRID = @pPitTranRID,  -- bigint
						@pTableAmt = 0, -- numeric(18, 4)
						@pIsRecal = 'Y',     -- char(1)
						@pCapitalAmt = 0,
						@pLeaveAmt = 0,
						@pPitDate = '',
						@pIsTotal = 'Y'

	SELECT @sTotalWinLoss = swl.TotalWinLoss FROM #sWinLoss swl


	SELECT 
		TOP 1 @sPrePitDate = pts.PitDate 	
	FROM dbo.PitShift pts
	INNER JOIN #sPitTran spt 
		ON spt.CompNo = pts.CompNo 
		AND spt.CageCodeIn = pts.CageCodeIn
	AND pts.PitDate < @pPitDate
	ORDER BY pts.PitDate DESC

		
	SELECT 
		@sCurrCapital = SUM(pc.Amt) FROM dbo.PitTranCapital pc
	INNER JOIN #sPitTran spt 
		ON spt.PitTranRID = pc.PitTranRID
	WHERE 
		pc.RecType = 'CAPITAL'  AND  pc.PitDate = @pPitDate
		AND pc.RecStatus = 'A'
	GROUP BY pc.PitDate, pc.PitTranRID

	SELECT TOP 1
		@sPrevTableAmt = ptr.TableAmt
	FROM dbo.PitTranRoll ptr
	WHERE 
		ptr.PitDate = @sPrePitDate
		AND ptr.PitTranRID = @pPitTranRID
		AND ptr.IsShiftSum = 'Y'
	ORDER BY ptr.CrtTimestamp DESC
 
	--  ADD dbo.PitTranRoll Max UpdDT
	-- @sPitTranRollUpdDT
	SELECT
    @sPitTranRollUpdDTStr = CONVERT( VARCHAR(30), MAX(ptr.UpdDT))
	FROM dbo.PitTranRoll ptr
	WHERE
    ptr.PitTranRID = @pPitTranRID
	AND
    ptr.IsShiftSum = 'N'

	-- add dbo.PitTranSeat Max UpdDT
	-- @sPitTranSeatUpdDT

	SELECT
	@sPitTranSeatUpdDTStr = CONVERT( VARCHAR(30), MAX(pts.UpdDT))
	FROM dbo.PitTranSeat pts
	WHERE pts.PitTranRID = @pPitTranRID


	INSERT INTO #sRollTranDetail
	(
	    PitTranRID,
	    RefNoBPlay,
		RollTranNo,
	    Ratio
	)
	SELECT 
		pt.PitTranRID,
		ert.wRefNoBPlay,
		ert.wTranNo,
		0 
	FROM #sPitTran pt
	INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = pt.RollTranNo

	;WITH cteBplayDetail AS (
		SELECT 
			ebpt.wRefNo,
			SUM(ebpta.wRatio) AS wRatio
		FROM RollsMary.dbo.eBPlayTran ebpt
		INNER JOIN #sRollTranDetail srtd 
			ON srtd.RefNoBPlay = ebpt.wRefNo
		INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta
			ON ebpta.wBPlayTranRID = ebpt.RowID
		WHERE ebpta.wRatio > 0
		GROUP BY ebpt.wRefNo
	)
	UPDATE srtd 
	SET srtd.Ratio = cbd.wRatio 
	FROM #sRollTranDetail srtd
	INNER join cteBplayDetail cbd 
		ON cbd.wRefNo = srtd.RefNoBPlay

	SELECT 
		pt.PitTranRID,
        pt.CompNo,
        pt.CageCodeIn,
        pt.PitDate,
        pt.PitYear,
        pt.PitMonth,
        pt.CheckInDT,
        pt.CheckOutDT,
        pt.AgentCodeIn,
		ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END AS AgentNameDisplay,
		ISNULL(pt.CustType, '') AS CustType,
        ISNULL(pt.CustNameDisplay, '') AS CustNameDisplay,
		pt.TableRID,
		pt.SeatType,
		pt.OccupiedTable,
		pt.OccupiedRoom, -- added on 10/10/2019
		pt.SeatID,
		pt.TableUpAmt,
		ISNULL(mt.wTableCName + ' (' + CASE WHEN pt.SeatType = 'SIT' THEN CAST(pt.SeatID AS VARCHAR(1)) ELSE N'企' END + ')', '') AS Seat_Display,
		pt.Rolling,
        pt.WinLoss,
        pt.TableAmt,
        pt.PitAuthType,
        pt.AgentType,
        pt.MDAgentType,
        pt.RollTranNo,
		pt.RollTranSection,
        pt.AgentStaffName,
        pt.CurrCode,
        pt.ChipCode,
        pt.PlayType,
		sptd.PlayTypeDisplay,
        pt.FxRate,
        pt.OperateType,
        pt.RouteUsrID,
        pt.Remark,
        pt.SMSRemark,
		ISNULL(srtd.RefNoBPlay, '') AS BPlayRefNo,
		ISNULL(srtd.Ratio, 0) AS Ratio,
		DATEDIFF(MINUTE, pt.CheckInDT, dbo.fnUTC8Now()) AS StayTime,		-- 留枱時間 (分鐘)
        pt.RecStatus,
		NULL AS Photo,
		pt.TmpTableAmt,
		ISNULL(mu.wCName, '') AS UpdByCName,
		ISNULL(@sPrevTableAmt,0) + ISNULL(@sCurrCapital,0) AS LastTableAmt,		
		FORMAT((ISNULL(@sPrevTableAmt,0)/10000), '0.####') + ' + ' + FORMAT((ISNULL(@sCurrCapital,0)/10000) , '0.####') AS LastTableAmtDisplay,
		CASE WHEN pt.RecStatus = 'A' THEN 0 ELSE ISNULL(@sTotalWinLoss, 0) END AS TotalWinLoss,
		pt.IsNextShiftCheckIn,
		pt.IsNextShiftCheckOut,
		pt.CheckOutPitDate,
        pt.UpdBy,
        pt.UpdDT,
		ISNULL(p.ProgramName, N'') +  
		CASE WHEN pc.CustType = 'OWNER' THEN  N' 戶主'
			WHEN pc.CustType = 'BOSS' THEN  N' 幕老'
			WHEN pc.CustType IN ('CUST','WALKIN') THEN N' ' + ISNULL(pc.CustName, N'') 
			ELSE N''
			END 
		AS ProgramDisplay, -- added on 30/01/2020
		pt.IsAnonymous,
		pt.AnonymousName,
		pt.MemberClubCode, -- added on 27/11/2020
		pt.MemberCodeID, -- added on 27/11/2020
		pt.PitRemark, -- added on 05/11/2021
		@sPitTranRollUpdDTStr AS PitTranRollUpdDTStr,
		@sPitTranSeatUpdDTStr AS PitTranSeatUpdDTStr
	FROM #sPitTran pt
	INNER JOIN #sPlayTypeDisplay sptd
		ON sptd.PlayType = pt.PlayType
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = pt.AgentCodeIn
	LEFT JOIN #sRollTranDetail srtd
		ON srtd.RollTranNo = pt.RollTranNo
	LEFT JOIN RollsMary.dbo.mTable mt
		ON mt.RowID = pt.TableRID
		AND mt.wCompNo = pt.CompNo
		AND mt.wCageCodeIn = pt.CageCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu 
		ON mu.RowID = pt.UpdBy
	LEFT JOIN dbo.ProgramCentreDtl pcd
		ON pcd.RefRID = @pPitTranRID AND pcd.RecType = 'PIT'
	LEFT JOIN dbo.ProgramCentre pc
		ON pcd.ProgramCentreRID = pc.RowID
	LEFT JOIN dbo.Program p
		ON p.RowID = pc.ProgramRID
	

	IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL 
		DROP TABLE #sPitCustTmpList

	IF OBJECT_ID('tempdb..#sPitCustList') IS NOT NULL 
		DROP TABLE #sPitCustList

	IF OBJECT_ID('tempdb..#sPitWinLoss') IS NOT NULL 
		DROP TABLE #sPitWinLoss

	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL 
		DROP TABLE #sPitTran

	IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL 
		DROP TABLE #sWinLoss

	IF OBJECT_ID('tempdb..#sPlayTypeDisplay') IS NOT NULL 
		DROP TABLE #sPlayTypeDisplay

	IF OBJECT_ID('tempdb..#sTmpPitTran') IS NOT NULL 
		DROP TABLE #sTmpPitTran

	IF OBJECT_ID('tempdb..#sRollTranDetail') IS NOT NULL 
		DROP TABLE #sRollTranDetail		

		



END


GO
