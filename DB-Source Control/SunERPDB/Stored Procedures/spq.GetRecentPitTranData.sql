SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRecentPitTranData]
/*
	Description:
	************
	OP# 43252
	實名客人關聯欠M新增最近30日場面數

	desc: 最近30日用此實名客人的場面數


	場面實名客人: (BB) 003組1 潘志立
	開工場數: 10次
	總上下數: 上XXXX萬(港幣)
	總取袋數: XXXX 萬(港幣)    **(睇場面離枱數中袋+取現總數)

	Remarks: 
	********
	開工場數:
	睇 最近 30 日 在場 / 離場 既pittran
	總上下數, 總取袋數:
	只睇 最近 30 日 離場左 既數

	to HKD 用日RATE


	Example Execution:
	******************
	exec spq.GetRecentPitTranData  @pCustomerRIDJson = '[{"CustomerRID":10000000010003}]'
	
	-- test venetian macau DEV
	exec test.GetRecentPitTranData  @pCustomerRIDJson = '[{"CustomerRID":10000000010003}]'
	-- test venetian macau UAT
	exec test.GetRecentPitTranData  @pCustomerRIDJson = '[{"CustomerRID":50000000010181},{"CustomerRID":10000000010023}]'


	*/
	@pCustomerRIDJson			NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		wCustomerRID			BIGINT,
		wAgentCodeIn			VARCHAR(14),
		wAgentCodeDisplay		NVARCHAR(30), -- 場面實名客人 個AGENT DISPLAY
		wCustName				NVARCHAR(50),  -- 場面實名客人 個CUSTNAME
		wPitTranCount			INT,  -- 開工場數
		wTotalWinLossAmtHKD		NUMERIC(18,4), -- 總上下數
		wTotalLeaveKTAmtHKD		NUMERIC(18,4) -- 總取袋數 LEAVE_ACTION = 'K' (取現) or 'T' (袋)
	)
	
	SELECT * FROM @sResult
	RETURN;
	*/

	
	/*
		1001	Step 1:  Get 最近30日用此實名客人的場面數
		1002	Step 2:  拎最近30日用此實名客人的場數
		1003	Step 3:  拎STEP 1 場面數 已離場的 總上下數, 總取袋數
		1004	Step 4:  出result
	*/

	DECLARE	@sStartDate DATETIME2(7);	
	SET @sStartDate = DATEADD(DAY, -30 , dbo.fnUTC8Now()); -- use > @startDate 

	CREATE TABLE #sTmpCustomer(
		CustomerRID BIGINT,
		CustName	NVARCHAR(100),
		IDNo		VARCHAR(50),
		CustType	VARCHAR(10)
	)

	CREATE TABLE #sCustomerRID(
		CustomerRID BIGINT
	)

	CREATE TABLE #sCurrDayRate (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6)
	);

	CREATE TABLE #sTmpPitTran(
		PitTranRID		BIGINT,
		CustomerRID		BIGINT,
		AgentCodeIn		VARCHAR(14),
		CurrCode		VARCHAR(3),
		PitStatus		CHAR(1)
	)

	CREATE TABLE #sPitTranCount(
		CustomerRID		BIGINT,
		AgentCodeIn		VARCHAR(14),
		PitTranCount	INT
	)



	INSERT INTO #sCurrDayRate
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate
	)
	SELECT 
		wCurr AS wCurrCode,
		wToCurr AS wToCurrCode,
		wFxRate
	FROM RollsMary.dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())


	INSERT INTO #sTmpCustomer
	(
	    CustomerRID,
	    CustName,
	    IDNo,
	    CustType
	)
	SELECT
		CustomerRID,
		CustName,
		CustomerID,
		ISNULL(CustType, 'PITCUST')
	FROM OPENJSON(@pCustomerRIDJson) WITH (
		CustomerRID BIGINT '$.CustomerRID',
		CustName NVARCHAR(100) '$.CustName',
		CustomerID VARCHAR(50) '$.CustomerID',
		CustType VARCHAR(10) '$.CustType'
	)


	INSERT INTO #sCustomerRID
	(
	    CustomerRID
	)
	SELECT
		DISTINCT
		CustomerRID
	FROM #sTmpCustomer stc
	WHERE 
		stc.CustType = 'PITCUST'

	INSERT INTO #sCustomerRID
	(
	    CustomerRID
	)
	SELECT 
		DISTINCT
		c.RowID 
	FROM dbo.Customer c
	INNER JOIN dbo.CustomerID ci
		ON ci.CustomerRID = c.RowID
	INNER JOIN #sTmpCustomer stc
		ON stc.CustName = c.CustName
		AND stc.IDNo = ci.IDNo
		AND stc.CustType = 'CUST'
		


	-- 1001  Step 1:  Get 最近30日用此實名客人的場面數
	INSERT INTO #sTmpPitTran
	(
	    PitTranRID,
		CustomerRID,
	    AgentCodeIn,
		CurrCode,
	    PitStatus
	)
	SELECT
    pt.RowID AS PitTranRID,
	scr.CustomerRID,
	pt.AgentCodeIn,
	pt.CurrCode,
	pt.RecStatus AS PitStatus -- for calculating wTotalWinLossAmtHKD and wTotalLeaveKTAmtHKD
	FROM dbo.PitTran AS pt
	INNER JOIN dbo.PitTranCust AS ptc
		ON pt.RowID = ptc.PitTranRID
	INNER JOIN #sCustomerRID AS scr
		ON scr.CustomerRID = ptc.ReferRID
	WHERE
    (	
		-- 最近 30 日 在場 / 離場 既pittran
		pt.RecStatus = 'A' 
		OR (pt.CheckOutDT IS NOT NULL AND  @sStartDate < pt.CheckOutDT )
	)
	AND ptc.CustType = 'CUST'

	
	-- SELECT * FROM #sTmpPitTran

	-- 1002 Step 2: 拎最近30日用此實名客人的場數
	INSERT INTO #sPitTranCount
	(	
		CustomerRID,
	    AgentCodeIn,
	    PitTranCount
	)
	SELECT
	stcr.CustomerRID,
	stcr.AgentCodeIn,
    COUNT(stcr.PitTranRID) AS PitTranCount
	FROM #sTmpPitTran stcr
	GROUP BY stcr.CustomerRID, stcr.AgentCodeIn

	-- SELECT * FROM #sPitTranCount

	-- 1003 Step 3: 拎STEP 1 場面數 已離場的 總上下數, 總取袋數
	;WITH cteWinLoss AS (
		SELECT
		stcr.CustomerRID,
		stcr.AgentCodeIn,
		SUM(CASE ptc.RecType WHEN 'LEAVE' THEN ptc.Amt * scdr.FxRate ELSE -ptc.Amt * scdr.FxRate END) AS WinLoss
		FROM #sTmpPitTran AS stcr
		INNER JOIN dbo.PitTranCapital AS ptc
			ON stcr.PitTranRID = ptc.PitTranRID
		LEFT JOIN #sCurrDayRate AS scdr
			ON stcr.CurrCode = scdr.CurrCode
		WHERE
        ptc.RecStatus = 'A'
		AND
        (
			(ptc.RecType = 'CAPITAL'
			AND 
			ptc.IsAddCapital = 'Y')
			OR 
			ptc.RecType = 'LEAVE'
		)
		AND
        stcr.PitStatus = 'T' -- 離場 ONLY
		GROUP BY 
		stcr.CustomerRID, stcr.AgentCodeIn
	)
	,cteLeaveKT as (
		SELECT
		stcr.CustomerRID,
		stcr.AgentCodeIn,
		SUM(ptc.Amt * scdr.FxRate) AS LeaveKT
		FROM #sTmpPitTran AS stcr
		INNER JOIN dbo.PitTranCapital AS ptc
			ON stcr.PitTranRID = ptc.PitTranRID
		LEFT JOIN #sCurrDayRate AS scdr
			ON stcr.CurrCode = scdr.CurrCode
		WHERE
        ptc.RecStatus = 'A'
		AND
		ptc.RecType = 'LEAVE'
		AND 
		ptc.LeaveAction IN ('K', 'T')
		AND
        stcr.PitStatus = 'T' -- 離場 ONLY
		GROUP BY 
		stcr.CustomerRID, stcr.AgentCodeIn
	)
	, ctePitTranAgent AS (
		SELECT DISTINCT	
		stcr.CustomerRID,
		stcr.AgentCodeIn
		FROM #sTmpPitTran AS stcr
	)
	-- 1004 Step 4:  出result
	SELECT
	cpta.CustomerRID AS wCustomerRID,
	cpta.AgentCodeIn AS wAgentCodeIn,
	ma.wAgentCode_Display AS wAgentCodeDisplay,
	c.CustName AS wCustName,
	sptc.PitTranCount AS wPitTranCount,
	CAST(ISNULL(cws.WinLoss, 0) AS NUMERIC(18,4)) AS wTotalWinLossAmtHKD,
	CAST(ISNULL(clkt.LeaveKT, 0) AS NUMERIC(18,4)) AS wTotalLeaveKTAmtHKD
    
	FROM ctePitTranAgent AS cpta
	INNER JOIN RollsMary.dbo.mAgent AS ma
		ON ma.wAgentCodeIn = cpta.AgentCodeIn
	INNER JOIN SUNERP.dbo.Customer AS c
		ON cpta.CustomerRID = c.RowID
	INNER JOIN #sPitTranCount sptc
		ON sptc.AgentCodeIn = cpta.AgentCodeIn AND sptc.CustomerRID = cpta.CustomerRID
	LEFT JOIN cteWinLoss cws
		ON cws.AgentCodeIn = cpta.AgentCodeIn AND cws.CustomerRID = cpta.CustomerRID
	LEFT JOIN cteLeaveKT clkt
		ON clkt.AgentCodeIn = cpta.AgentCodeIn AND clkt.CustomerRID = cpta.CustomerRID
	WHERE
    ma.wStatus IN ('A','I')
	ORDER BY cpta.CustomerRID
	
	IF OBJECT_ID('tempdb..#sTmpCustomer') IS NOT NULL
		DROP TABLE #sTmpCustomer
	IF OBJECT_ID('tempdb..#sCustomerRID') IS NOT NULL
		DROP TABLE #sCustomerRID
	IF OBJECT_ID('tempdb..#sCurrDayRate') IS NOT NULL
		DROP TABLE #sCurrDayRate
	IF OBJECT_ID('tempdb..#sTmpPitTran') IS NOT NULL
		DROP TABLE #sTmpPitTran
	IF OBJECT_ID('tempdb..#sPitTranCount') IS NOT NULL
		DROP TABLE #sPitTranCount
	

END
GO
