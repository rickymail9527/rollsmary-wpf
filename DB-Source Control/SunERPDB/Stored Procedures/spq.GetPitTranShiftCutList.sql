SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranShiftCutList]
	/*
	EXEC  [spq].[GetPitTranShiftCutList] 80 , '8000000001', '2018-03-28'
	*/
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pPitDate		DATE

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	@sCompNo		INT = @pCompNo,
	@sCageCodeIn	VARCHAR(14) = @pCageCodeIn,
	@sPitDate		DATE = @pPitDate

			/*
	DECLARE @sResult TABLE (
		RowID				BIGINT,
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentName			NVARCHAR(50),
		CapitalDisplay		NVARCHAR(100),
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4),
		TableRID			BIGINT,
		TableCName			NVARCHAR(50),
		SeatID				INT,
		SeatType			varchar(5)
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		LastTableAmtDisplay	VARCHAR(50)
	)
	*/


	CREATE TABLE #sPitTranList (
		RowID				BIGINT,
		AgentCodeIn			VARCHAR(14),
		RecStatus			CHAR(1),
		RollTranNo			varchar(14),
		AgentType			VARCHAR(15), -- added on 18/06/2019
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7)
	)

	CREATE TABLE #sPitCapital (
		PitTranRID			BIGINT,
		RecType				VARCHAR(10),
		Amt_M				NUMERIC(18,4),
		Amt_M_Display		VARCHAR(20),
		Amt_C				NUMERIC(18,4),
		Amt_C_Display		VARCHAR(20),
		Amt_NN				NUMERIC(18,4),
		Amt_NN_Display		VARCHAR(20)
	)

	CREATE TABLE #sCapitalDisplayList (
		PitTranRID			BIGINT,
		AmtDisplay			NVARCHAR(500)
	)

	-- added on 17/06/2019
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
		CustName_Display	NVARCHAR(500)
	)
	-----------

	CREATE TABLE #sPitWinLoss (
		PitTranRID			BIGINT,
		PitDate				DATE,
		TableAmt			NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		IsShiftSum			CHAR(1)
	)

	CREATE TABLE #sPitTranRoll (
		RowID				BIGINT,
		PitTranRID			BIGINT,
		PitDate				DATE,
		CrtTimestamp		DATETIME2(7),
		TableAmt			NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		IsShiftSum			CHAR(1),
		RecStatus			CHAR(1)
	)

	CREATE TABLE #sCurrCapitalAmt (
		PitTranRID		BIGINT,
		CapitalAmt		NUMERIC(18,4)
	)

	CREATE TABLE #sPrevTableTAmt (
		PitTranRID		BIGINT,
		TableAmt		NUMERIC(18,4)
	)

	DECLARE @sPrePitDate DATE
	SELECT TOP 1 @sPrePitDate = pts.PitDate 	
	FROM dbo.PitShift pts
	WHERE 
		pts.CompNo = @sCompNo 
		AND pts.CageCodeIn = @sCageCodeIn 
		AND pts.EndDT <> dbo.fnShiftCurrEndDT() 
	ORDER BY pts.PitDate DESC

	INSERT INTO #sPitTranList
	(
	    RowID,
	    AgentCodeIn,
	    RecStatus,
		RollTranNo,
		AgentType, -- added on 18/06/2019
	    UpdBy,
	    UpdDT
	)
	SELECT 
		RowID,
	    AgentCodeIn,
	    RecStatus,
		RollTranNo,
		AgentType, -- added on 18/06/2019
	    UpdBy,
	    UpdDT
	FROM dbo.PitTran
	WHERE 
		RecStatus = 'A' 
		AND CompNo = @sCompNo 
		AND CageCodeIn = @sCageCodeIn
		AND PitDate <= @sPitDate

	-- 拎本金
	;WITH cteCapitalAmt AS (
		SELECT 
			ptc.PitTranRID,
			ptc.RecType,
			SUM(CASE WHEN ptc.AmtType IN ('M', 'SM', 'WKM') THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_M,
			SUM(CASE WHEN ptc.AmtType IN ('C', 'WC', 'CC', 'CA', 'CCRD', 'WKC') THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_C,
			SUM(CASE WHEN ptc.AmtType = 'CH' THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_NN
		FROM dbo.PitTranCapital ptc		
		INNER JOIN #sPitTranList spt ON spt.RowID = ptc.PitTranRID
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'
		GROUP BY 
			ptc.PitTranRID,
			ptc.RecType
	)
	INSERT INTO #sPitCapital
	(
	    PitTranRID,
		RecType,
	    Amt_M,
	    Amt_M_Display,
	    Amt_C,
	    Amt_C_Display,
		Amt_NN,
	    Amt_NN_Display
	)
	SELECT 
		cca.PitTranRID,
		RecType,
        cca.Amt_M,
		CASE WHEN cca.Amt_M > 0 THEN CAST(FORMAT(cca.Amt_M , '0.####') AS VARCHAR(10)) + 'M + ' ELSE '' END,
        cca.Amt_C,
		CASE WHEN cca.Amt_C > 0 THEN CAST(FORMAT(cca.Amt_C , '0.####') AS VARCHAR(10)) + 'C + ' ELSE '' END,
		cca.Amt_NN,
		CASE WHEN cca.Amt_NN > 0 THEN CAST(FORMAT(cca.Amt_NN , '0.####') AS VARCHAR(10)) + 'NN + ' ELSE '' END
	FROM cteCapitalAmt cca

	

	INSERT INTO #sCapitalDisplayList
	(	
		PitTranRID,
	    AmtDisplay
	)
	SELECT 
		spc.PitTranRID,
		LEFT(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display, 
		CASE WHEN (LEN(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display) - 2) > 0 THEN 
			LEN(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display) - 2 ELSE 0 END)
		AS AmtDisplay
	FROM #sPitCapital spc


	--- new logic ------ -- added on 18/06/2019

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
	ON sptl.RowID = ptc.PitTranRID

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
		CustName_Display = c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')'	ELSE ''	END
	FROM #sPitCustTmpList spctl
	INNER JOIN dbo.Customer c
		ON spctl.ReferRID = c.RowID
	WHERE 
		spctl.CustType = 'CUST';
	
	--INSERT INTO #sPitCustList
	--(
	--	PitTranRID,
	--	CustType,
	--	CustName_Display
	--)
	--SELECT 
	--	DISTINCT
	--	spctl.PitTranRID,
	--	spctl.CustType,
	--	STRING_AGG( spctl.CustName_Display ,N'、') AS CustName_Display
	--FROM #sPitCustTmpList spctl
	--GROUP BY spctl.PitTranRID, spctl.CustType

	 -- SELECT * FROM #sPitCustList

	 ;WITH ctePitCustList AS(
		SELECT 
		DISTINCT
			spctl.PitTranRID,
			spctl.CustType,
			STRING_AGG( spctl.CustName_Display ,N'、') AS CustName_Display
		FROM #sPitCustTmpList spctl
		GROUP BY spctl.PitTranRID, spctl.CustType
	 )
	 INSERT INTO #sPitCustList
	(
		PitTranRID,
		CustType,
		CustName_Display
	)
	SELECT 
	cpcl.PitTranRID,
	cpcl.CustType,
	cpcl.CustName_Display
	FROM ctePitCustList cpcl
	-- INNER JOIN #sPitCustTmpList ON 
	INNER JOIN #sPitTranList sptl ON cpcl.PitTranRID = sptl.RowID
	AND ((sptl.AgentType = 'AGENT' AND cpcl.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
			OR sptl.AgentType = 'GAMBLERS' AND cpcl.CustType IN ('OWNER', 'BOSS', 'TELBCUST')) 

	-- SELECT * FROM #sPitCustList
	------------------------------------------------------------------------


	INSERT INTO #sPitTranRoll
	(	RowID,
	    PitTranRID,
	    PitDate,
	    CrtTimestamp,
	    TableAmt,
	    WinLoss,
	    IsShiftSum,
		RecStatus
	)
	SELECT ptr.RowID,
           ptr.PitTranRID,
           ptr.PitDate,
           ptr.CrtTimestamp,  
		   ptr.TableAmt,        
           ptr.WinLoss,
           ptr.IsShiftSum,
		   ptr.RecStatus
    FROM dbo.PitTranRoll ptr
	INNER JOIN #sPitTranList sptl
	ON sptl.RowID = ptr.PitTranRID
	WHERE ptr.RecStatus = 'A'

	-- 拎Rolling & WinLoss
	;WITH cteMaxPitRollDate AS (
		SELECT 
			ptr.PitTranRID,
			MAX(ptr.PitDate) AS PitDate
		FROM #sPitTranRoll ptr
		GROUP BY 
			ptr.PitTranRID
	), cteMaxPitRoll AS (
		SELECT 
			ptr.PitTranRID,
			ptr.PitDate,
			MAX(ptr.CrtTimestamp) AS CrtTimestamp
		FROM #sPitTranRoll ptr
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
		TableAmt,
		WinLoss,
		IsShiftSum
	)
	SELECT 
		DISTINCT
		ptr.PitTranRID,
		ptr.PitDate,
		ptr.TableAmt,
		ptr.WinLoss,
		ptr.IsShiftSum
	FROM #sPitTranRoll ptr
	INNER JOIN cteMaxPitRoll sptl
		ON sptl.PitTranRID = ptr.PitTranRID
		AND sptl.CrtTimestamp = ptr.CrtTimestamp
		AND sptl.PitDate = ptr.PitDate;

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
		ON spl.RowID = pc.PitTranRID
	INNER JOIN dbo.PitShift pts 
		ON pts.EndDT = dbo.fnShiftCurrEndDT() 
		AND pc.PitDate = pts.PitDate
	WHERE  
		pts.CompNo = @sCompNo 
		AND pts.CageCodeIn = @sCageCodeIn 
		AND pc.RecType = 'CAPITAL' 
		AND pc.RecStatus = 'A'
	GROUP BY pc.PitTranRID

	INSERT INTO #sPrevTableTAmt
	(
		PitTranRID,
		TableAmt
	)
	SELECT  
		ptr.PitTranRID,
		ptr.TableAmt
	FROM #sPitTranRoll ptr
	WHERE 
		ptr.PitDate = @sPrePitDate
		AND ptr.RecStatus = 'A' 
		AND ptr.IsShiftSum = 'Y'


	SELECT		
		spt.RowID,
		spt.AgentCodeIn,
		ma.wAgentCode_Display + ISNULL(ert.wCardCode, '') AS AgentCodeDisplay,
		ma.wCName + CASE WHEN ma.wNickName <> '' THEN '(' + ma.wNickName + ')' ELSE '' END AS AgentName,
		ISNULL(spclc.CustName_Display, '') AS CustomerName, -- added on 17/06/2019
		ISNULL(spwl.WinLoss,0) AS WinLoss,
		ISNULL(spwl.TableAmt,0) AS TableAmt,
		pts.TableRID,
		mt.wTableCName AS TableCName,
		pts.SeatID,
		pts.SeatType,
		ISNULL(scdl.AmtDisplay, '') AS CapitalDisplay,
		spt.RecStatus,
		spt.UpdBy,
		spt.UpdDT,
		FORMAT((ISNULL(pta.TableAmt,0)/10000), '0.####') + ' + ' + FORMAT((ISNULL(scca.CapitalAmt,0)/10000) , '0.####') AS LastTableAmtDisplay
	FROM #sPitTranList spt
	INNER JOIN RollsMary.dbo.magent ma 
		ON ma.wAgentCodeIn = spt.AgentCodeIn
	LEFT JOIN #sPitCustList spclc -- added on 17/06/2019
		ON spt.RowID = spclc.PitTranRID
		--AND ((spt.AgentType = 'AGENT' AND spclc.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
		--	OR spt.AgentType = 'GAMBLERS' AND spclc.CustType IN ('OWNER', 'BOSS', 'TELBCUST')) 
	LEFT JOIN #sPitWinLoss spwl 
		ON spwl.PitTranRID = spt.RowID
	LEFT JOIN dbo.PitTranSeat pts 
		ON pts.PitTranRID = spt.RowID
	INNER JOIN RollsMary.dbo.mTable mt 
		ON mt.RowID = pts.TableRID
	LEFT JOIN #sCapitalDisplayList scdl 
		ON scdl.PitTranRID = spt.RowID
	LEFT JOIN #sCurrCapitalAmt scca
		ON scca.PitTranRID = spt.RowID
	LEFT JOIN #sPrevTableTAmt pta
		ON pta.PitTranRID = spt.RowID
	LEFT JOIN RollsMary.dbo.eRollTran ert 
		ON ert.wTranNo = spt.RollTranNo
	WHERE 
		pts.RecStatus IN ('A', 'P')
	ORDER BY pts.TableRID, pts.SeatID


	IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
		DROP TABLE #sPitTranList

	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital

	IF OBJECT_ID('tempdb..#sPitWinLoss') IS NOT NULL 
		DROP TABLE #sPitWinLoss

	IF OBJECT_ID('tempdb..#sCapitalDisplayList') IS NOT NULL 
		DROP TABLE #sCapitalDisplayList
	IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL 
		DROP TABLE #sPitCustTmpList

	IF OBJECT_ID('tempdb..#sPitCustList') IS NOT NULL 
		DROP TABLE #sPitCustList

	IF OBJECT_ID('tempdb..#sCurrCapitalAmt') IS NOT NULL 
		DROP TABLE #sCurrCapitalAmt

	IF OBJECT_ID('tempdb..#sPrevTableTAmt') IS NOT NULL 
		DROP TABLE #sPrevTableTAmt

	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
		DROP TABLE #sPitTranRoll
	END











GO
