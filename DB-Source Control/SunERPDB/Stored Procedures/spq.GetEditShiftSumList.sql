SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEditShiftSumList]
/*
	Description:
	************
	- 攞番個日的所有截更數

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetEditShiftSumList] 10, '1000000001', '2019-03-27', '1000010180'

	*/
	@pCompNo			INT ,
	@pCageCodeIn		VARCHAR(14),
	@pPitDate			DATE,
	@pAgentCodeIn		VARCHAR(14) = ''
AS
BEGIN

DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sPitDate			DATE = @pPitDate,
	@sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn

    -- result table
				/*
	DECLARE @sResult TABLE (
		RowID				BIGINT,
		PitTranRollRID		BIGINT,
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentName			NVARCHAR(50),

		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		Remark				NVARCHAR(500),

		CapitalDisplay		NVARCHAR(100),
		WinLoss				NUMERIC(18,4),
		TableAmt			NUMERIC(18,4),
		TableRID			BIGINT,
		TableCName			NVARCHAR(50),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
	)
	*/

	-- DECLARE @sMaxPitTranRollRID INT = 0; -- this is a placeholder variable for getting last PitTranRoll record 

	CREATE TABLE #sPitTranList (
		RowID				BIGINT,
		AgentCodeIn			VARCHAR(14),
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		Remark				NVARCHAR(500),
		RecStatus			CHAR(1),
		RollTranNo			varchar(14),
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

	-- temp table for dbo.PitTranRoll 
	CREATE TABLE #sPitTranRoll (
		RowNum				BIGINT,
		RowID				BIGINT,
		PitTranRID			BIGINT,
		PitDate				DATE,
		CrtTimestamp		DATETIME2(7),
		TableAmt			NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		IsShiftSum			CHAR(1),
		RecStatus			CHAR(1)
	)

	-- table for storing latest PitTranRoll winloss
	CREATE TABLE #sMaxPitTranRoll (
		RowID				BIGINT,
		PitTranRID			BIGINT,
		PitDate				DATE,
		CrtTimestamp		DATETIME2(7),
		TableAmt			NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		IsShiftSum			CHAR(1),
		RecStatus			CHAR(1)
	)


	-- first get all PitTran Records of the cage

	INSERT INTO #sPitTranList
	(
	    RowID,
	    AgentCodeIn,
		CheckInDT,
		CheckOutDT,
		Remark,
	    RecStatus,
		RollTranNo,
	    UpdBy,
	    UpdDT
	)
	SELECT 
		pt.RowID,
	    pt.AgentCodeIn,
		pt.CheckInDT,
		pt.CheckOutDT,
		pt.Remark,
	    pt.RecStatus,
		pt.RollTranNo,
	    pt.UpdBy,
	    pt.UpdDT
	FROM dbo.PitTran pt
	WHERE 
		pt.CompNo = @sCompNo 
		AND pt.CageCodeIn = @sCageCodeIn
		AND  pt.RecStatus IN ('A', 'T')
		AND (@sAgentCodeIn = '' OR  pt.AgentCodeIn = @sAgentCodeIn)  -- added on 05/07/2019
	-- end of fetch

	-- next  get all records with isShiftSum = 'Y' of that old PitDate
	-- 攞番個日的所有截更數


	INSERT INTO #sPitTranRoll
	(	RowNum,
		RowID,
	    PitTranRID,
	    PitDate,
	    CrtTimestamp,
	    TableAmt,
	    WinLoss,
	    IsShiftSum,
		RecStatus
	)
	SELECT 
		   ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum,
		   ptr.RowID,
           ptr.PitTranRID,
           ptr.PitDate,
           ptr.CrtTimestamp,  
		   ptr.TableAmt,        
           ptr.WinLoss,
           ptr.IsShiftSum,
		   ptr.RecStatus
    FROM dbo.PitTranRoll ptr
	INNER JOIN #sPitTranList pt ON 
	pt.RowID = ptr.PitTranRID
	WHERE 
		ptr.PitDate = @sPitDate 
		--AND ptr.IsShiftSum = 'Y'
		-- AND (@sAgentCodeIn = '' OR  ptr.RecStatus ='A') -- added on 05/07/2019 (get the last pittranroll record if AgentCodeIn is inputted) 

	-- insert into #sMaxPitTranRoll
	INSERT INTO #sMaxPitTranRoll
	(
		RowID,
		PitTranRID,
		PitDate	,
		CrtTimestamp,
		TableAmt,
		WinLoss,
		IsShiftSum,
		RecStatus	

	)
	SELECT 
		ptr.RowID,
		ptr.PitTranRID,
		ptr.PitDate,
		ptr.CrtTimestamp,
		ptr.TableAmt,
		ptr.WinLoss,
		ptr.IsShiftSum,
		ptr.RecStatus	
	FROM #sPitTranRoll ptr
	WHERE 
		ptr.RowNum = 1
	
	-- get capital by PitTranRID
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

	SELECT		
		spt.RowID,
		smptr.RowID AS PitTranRollRID,
		spt.AgentCodeIn,
		ma.wAgentCode_Display + ISNULL(ert.wCardCode, '') AS AgentCodeDisplay,
		ma.wCName + CASE WHEN ma.wNickName <> '' THEN '(' + ma.wNickName + ')' ELSE '' END AS AgentName,
		spt.CheckInDT,
		spt.CheckOutDT,
		spt.Remark,
		smptr.WinLoss,
		smptr.TableAmt,
		pts.TableRID,
		mt.wTableCName + ' (' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')' AS TableCName,
		ISNULL(scdl.AmtDisplay, '') AS CapitalDisplay,
		spt.RecStatus,
		spt.UpdBy,
		spt.UpdDT
	FROM #sPitTranList spt
	INNER JOIN RollsMary.dbo.magent ma 
		ON ma.wAgentCodeIn = spt.AgentCodeIn
	INNER JOIN #sMaxPitTranRoll smptr
		ON smptr.PitTranRID = spt.RowID
	LEFT JOIN dbo.PitTranSeat pts 
		ON pts.PitTranRID = spt.RowID
	INNER JOIN RollsMary.dbo.mTable mt 
		ON mt.RowID = pts.TableRID
	LEFT JOIN #sCapitalDisplayList scdl 
		ON scdl.PitTranRID = spt.RowID
	LEFT JOIN RollsMary.dbo.eRollTran ert 
		ON ert.wTranNo = spt.RollTranNo
	WHERE pts.RecStatus IN( 'A', 'P')
	ORDER BY spt.CheckInDT

	

	-- drop temp tables
	IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
		DROP TABLE #sPitTranList

	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital


	IF OBJECT_ID('tempdb..#sCapitalDisplayList') IS NOT NULL 
		DROP TABLE #sCapitalDisplayList

	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
		DROP TABLE #sPitTranRoll
	IF OBJECT_ID('tempdb..#sMaxPitTranRoll') IS NOT NULL 
		DROP TABLE #sMaxPitTranRoll
		


END



GO
