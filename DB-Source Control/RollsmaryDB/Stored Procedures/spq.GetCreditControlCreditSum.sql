SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlCreditSum] (
	@pAgentCodeIn VARCHAR(14),
	@pLineGrp     NVARCHAR(10) --2017-05-19 R#30577 加上wLineGrp處理 
	/*
		版面:信貸-->集團信貸 集團的各種總數
		exec [spq].[GetCreditControlCreditSum] '',N''
	*/
	)
AS
BEGIN
	SET NOCOUNT ON
	-- for dbml
	--DECLARE @sRtn TABLE (
	--	wTotIOUCapitalAmt DECIMAL(18,4),
	--	wTotIOUCapitalAmtOverDue DECIMAL(18,4),
	--	wTotIOUCapitalAmtNonOverDue DECIMAL(18,4),
	--	wTotIOUMthIntAmt DECIMAL(18,4),
	--	wTotIOUMthIntAmtOverDue DECIMAL(18,4),
	--	wTotIOUMthIntAmtNonOverDue DECIMAL(18,4),
	--	wTotIOUCashAmt DECIMAL(18,4),
	--	wTotIOUCashAmtOverDue DECIMAL(18,4),
	--	wTotIOUCashAmtNonOverDue DECIMAL(18,4),
	--	wTotIOUCreditAmt DECIMAL(18,4),
	--	wTotIOUCreditAmtOverDue DECIMAL(18,4),
	--	wTotIOUCreditAmtNonOverDue DECIMAL(18,4),
	--	wTotIOUCreditAmtBadDebt DECIMAL(18,4),
	--	wTotCapitalAmt DECIMAL(18,4),
	--	wTotMthIntAmt DECIMAL(18,4),
	--	wTotCreditAmt DECIMAL(18,4),
	--	wDirectCreditAcctTotCnt INT,
	--	wDirectCreditAcctHasIOUTotCnt INT
	--)
	--SELECT * FROM @sRtn sr
	

	----------------------------------------------------------------------------
	-- Exclude LineGrp
	----------------------------------------------------------------------------
	DECLARE @sExcludeLineGrp AS TABLE (wLineGrp NVARCHAR(10) PRIMARY KEY)

	INSERT INTO @sExcludeLineGrp (wLineGrp)
	SELECT wLineGrp
	FROM mCompanyLineGrp clg
	WHERE wLineGrp != ''
		AND clg.wExpireYearMth = ''
		AND wHaveCounter = 1
	GROUP BY wLineGrp

	----------------------------------------------------------------------------
    -- For Agent Grouping & Agent Scope
    ----------------------------------------------------------------------------
    CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL
        UNIQUE(wAgentCodeIn, wLvlAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping(wAgentCodeIn)
    
    CREATE TABLE #sAgentFilter (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL,
        wAgentLevel			INT
    )
    
    -- For filter out 直接授信 & LineGrp
	INSERT INTO #sAgentFilter (
		wAgentCodeIn,
		wAgentLevel
		)
	SELECT wAgentCodeIn,
		a.wAgentLevel
	FROM mAgent a
	LEFT JOIN @sExcludeLineGrp filLineGrp
		ON a.wLineGrp = filLineGrp.wLineGrp
	WHERE (ISNULL(wIsDirectCreditAcc, 'N') = 'Y') -- only takes wIsDirectCreditAcc
		AND filLineGrp.wLineGrp IS NULL
		AND (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-19 R#30577 加上wLineGrp處理

	;WITH cteDirectAgent
	AS (
		SELECT wAgentCodeIn = a.wAgentCodeIn,
			a.wAgentLevel
		FROM mAgent a
		INNER JOIN #sAgentFilter fil
			ON a.wAgentCodeIn = fil.wAgentCodeIn
		WHERE ISNULL(a.wIsShareGrp, 'N') != 'Y'
			AND a.wAgentLevel > 2
			AND wType = 'AGENT'
			AND a.wStatus = 'A'
		),
	cteDirectCreditLevel
	AS (
		SELECT al.wAgentCodeIn,
			wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
		FROM dbo.mAgentLevel al
		INNER JOIN cteDirectAgent dc
			ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
		WHERE al.wExpireYearMth = ''
		GROUP BY al.wAgentCodeIn
		)
	INSERT INTO #sAgentGrouping (
		wAgentCodeIn,
		wLvlAgentCodeIn
		)
	SELECT dcal.wAgentCodeIn,
		wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
	FROM cteDirectCreditLevel dcal
	INNER JOIN dbo.mAgentLevel al
		ON al.wAgentCodeIn = dcal.wAgentCodeIn
			AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
	WHERE al.wExpireYearMth = ''
	GROUP BY dcal.wAgentCodeIn,
		al.wLvlAgentCodeIn

	TRUNCATE TABLE #sAgentFilter
   	INSERT #sAgentFilter (wAgentCodeIn)
    SELECT wAgentCodeIn FROM #sAgentGrouping GROUP BY wAgentCodeIn ORDER BY wAgentCodeIn

	-------------------------------------------------------------------------
	DECLARE @sTotCapitalAmt DECIMAL(18,4),
			@sTotMthIntAmt DECIMAL(18,4),
			@sTotCreditAmt DECIMAL(18,4),
			@sDirectCreditAcctTotCnt INT,
			@sDirectCreditAcctHasIOUTotCnt INT

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	exec [spq].[GetCurrList] '', 'HKD', '', ''

	------------------------------------------------------------------------
	;WITH cteAgentBal
	AS (
		SELECT wAgentCodeIn,
			SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
			SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
			SUM(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,
			SUM(wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
		FROM mAgentBal ma
		LEFT JOIN #tmpCurrRate AS mcp
			ON ma.wCurrCode = mcp.wCurrCode
		GROUP BY wAgentCodeIn
		),
	cteAllCreditTran 
	AS (
		SELECT RowID, wAgentCodeIn, wStatus, wCurrCode, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt,
		wForeignCapitalAmt, wMasterCasinoCreditAmt, wCreditCapitalAmt, wCashLoanAmt 
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wStatus, wCurrCode, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt,
		-- wForeignCapitalAmt, wMasterCasinoCreditAmt, wCreditCapitalAmt, wCashLoanAmt  
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteCreditTran
	AS (
		SELECT ct.wAgentCodeIn,
			wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			wCreditAmtYellow = SUM(ISNULL(wCreditAmtYellow, 0)),
			wCreditAmtForeign = SUM(ISNULL(wCreditAmtForeign, 0)),
			wCapitalAmt = (SUM(ISNULL(wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wForeignCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1))),
			wMasterCasinoCreditAmt = SUM(ISNULL(wMasterCasinoCreditAmt, 0)),
			wCreditCapitalAmt = SUM(ISNULL(wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
			wCashLoanAmt = SUM(ISNULL(wCashLoanAmt, 0))
		FROM cteAllCreditTran ct
		LEFT JOIN #tmpCurrRate mcp
			ON ct.wCurrCode = mcp.wCurrCode
		WHERE ct.wStatus = 'O'
		GROUP BY ct.wAgentCodeIn
		)
	SELECT @sTotCapitalAmt = SUM(ISNULL(cct.wCapitalAmt, 0)),
		   @sTotMthIntAmt = SUM(ISNULL(cab.wMthInterestAmt, 0)),
		   @sTotCreditAmt = SUM(ISNULL(cct.wCreditAmt, 0)) + SUM(ISNULL(cct.wCreditCapitalAmt, 0)) + SUM(ISNULL(cct.wCreditAmtYellow, 0)) + SUM(ISNULL(cct.wCreditAmtForeign, 0))
	FROM dbo.mAgent ma
	LEFT JOIN cteAgentBal cab
		ON cab.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteCreditTran cct
		ON cct.wAgentCodeIn = ma.wAgentCodeIn
	WHERE ma.wStatus = 'A'
		AND ma.wType = 'AGENT'
		AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-19 R#30577 加上wLineGrp處理

	-- Get total direct credit account
	SELECT @sDirectCreditAcctTotCnt = COUNT(1)
	FROM dbo.mAgent ma
	WHERE ma.wType = 'AGENT'
		AND ma.wStatus = 'A'
		AND ma.wIsDirectCreditAcc = 'Y'
		AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-19 R#30577 加上wLineGrp處理 
		
	-- Get total direct credit account and has marker outstanding
	;WITH cteIOUALL AS (
		SELECT fil.wLvlAgentCodeIn
		FROM mAgentIOU miou
		INNER JOIN #sAgentGrouping fil
			ON miou.wAgentCodeIn = fil.wAgentCodeIn
		WHERE (miou.wCheckOutDateTime IS NOT NULL)
		GROUP BY fil.wLvlAgentCodeIn
	)
	SELECT @sDirectCreditAcctHasIOUTotCnt = COUNT(1)
	FROM cteIOUALL c

	--Return Result 
	SELECT 
		wTotIOUCapitalAmt = SUM(CASE WHEN (cai.wRollSource = 'CAPITAL' OR cai.wRollSource = 'CAPITAL_M') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCapitalAmtOverDue = SUM(CASE WHEN (cai.wOverdue = 'Y') AND (cai.wRollSource = 'CAPITAL' OR cai.wRollSource = 'CAPITAL_M') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCapitalAmtNonOverDue = SUM(CASE WHEN (cai.wOverdue = 'N') AND (cai.wRollSource = 'CAPITAL' OR cai.wRollSource = 'CAPITAL_M') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUMthIntAmt = SUM(CASE WHEN (cai.wRollSource = 'MTHINT' OR cai.wRollSource = 'MTHINT') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUMthIntAmtOverDue = SUM(CASE WHEN (cai.wOverdue = 'Y') AND (cai.wRollSource = 'MTHINT' OR cai.wRollSource = 'MTHINT') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUMthIntAmtNonOverDue = SUM(CASE WHEN (cai.wOverdue = 'N') AND (cai.wRollSource = 'MTHINT' OR cai.wRollSource = 'MTHINT') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCashAmt = SUM(CASE WHEN (cai.wRollSource = 'HOLD_COMM' OR cai.wRollSource = 'HOLD_STORE') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCashAmtOverDue = SUM(CASE WHEN (cai.wOverdue = 'Y') AND (cai.wRollSource = 'HOLD_COMM' OR cai.wRollSource = 'HOLD_STORE') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCashAmtNonOverDue = SUM(CASE WHEN (cai.wOverdue = 'N') AND (cai.wRollSource = 'HOLD_COMM' OR cai.wRollSource = 'HOLD_STORE') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCreditAmt = SUM(CASE WHEN (cai.wRollSource = 'CREDIT' OR cai.wRollSource = 'CIO' OR cai.wRollSource = 'IOU' OR cai.wRollSource = '') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCreditAmtOverDue = SUM(CASE WHEN (cai.wBadDebt = 'N') AND (cai.wOverdue = 'Y') AND (cai.wRollSource = 'CREDIT' OR cai.wRollSource = 'CIO' OR cai.wRollSource = 'IOU' OR cai.wRollSource = '') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCreditAmtNonOverDue = SUM(CASE WHEN (cai.wBadDebt = 'N') AND (cai.wOverdue = 'N') AND (cai.wRollSource = 'CREDIT' OR cai.wRollSource = 'CIO' OR cai.wRollSource = 'IOU' OR cai.wRollSource = '') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotIOUCreditAmtBadDebt = SUM(CASE WHEN (cai.wBadDebt = 'Y') AND (cai.wRollSource = 'CREDIT' OR cai.wRollSource = 'CIO' OR cai.wRollSource = 'IOU' OR cai.wRollSource = '') THEN cai.wOutstandingHKD ELSE 0 END),
		wTotCapitalAmt = @sTotCapitalAmt,
		wTotMthIntAmt = @sTotMthIntAmt,
		wTotCreditAmt = @sTotCreditAmt,
		wDirectCreditAcctTotCnt = @sDirectCreditAcctTotCnt,
		wDirectCreditAcctHasIOUTotCnt = @sDirectCreditAcctHasIOUTotCnt
	FROM dbo.mAgentIOU cai	
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = cai.wAgentCodeIn
	WHERE ma.wLineGrp NOT IN (
			SELECT mclg.wLineGrp
			FROM dbo.mCompanyLineGrp mclg
			WHERE mclg.wExpireYearMth = ''
				AND mclg.wLineGrp != ''
			)
		  AND (@pLineGrp = '' OR (@pLineGrp IN (ma.wLineGrp,ma.wViewGrp))) --2017-05-19 R#30577 加上wLineGrp處理

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END

GO
