SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [dbo].[spqGetAgentSummaryCredit_UpLvl] (
	/*
		exec dbo.spqGetAgentSummaryCredit_UpLvl '1000010180'
		exec dbo.spqGetAgentSummaryCredit_UpLvl '1600029856'
		exec dbo.spqGetAgentSummaryCredit_UpLvl '1000031235'
		
		exec dbo.spqGetAgentSummaryCredit_UpLvl '1000010181'
		exec dbo.spqGetAgentSummaryCredit_UpLvl '1000010016'
		exec dbo.spqGetAgentSummaryCredit_UpLvl '1000014967'
	*/
	/*
	Remark:
		wCreditAmt - 股本M Type
		wCreditCapitalAmt - IOU, 公司U Type
		wCashLoanAmt - 現金M eIOUTran (wIOUType = 'CH')
		wCreditAmtYellow - 營運M
		wCreditAmtForeign - 海外M
	*/
	@pAgentCodeIn varchar(14),
	@pIsUpAgent VARCHAR(1) = 'N' -- 'Y' = 包哂所有上線(借貨批額用) 'N' = 只顯示自己(唱歌仔用)
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--DECLARE @AgentSummaryCredit_UpLvl TABLE(
	--		wAgentCodeIn			VARCHAR(14),
	--		wAgentCode_Display		NVARCHAR(30),
	--		wAgentLevel				INT,
	--		wCreditAmt				NUMERIC(18,4),
	--		wMthInterestAmt			NUMERIC(18,4),  
	--		wCapitalAmt				NUMERIC(18,4),
	--		wMasterCasinoCreditAmt	NUMERIC(18,4),
	--		wNonGroupCreditAmt		NUMERIC(18,4),
	--		wCreditCapitalAmt		NUMERIC(18,4),
	--		wCreditAmtYellow		NUMERIC(18,4),
	--		wCreditAmtForeign		NUMERIC(18,4),
	--		wCashLoanAmt			NUMERIC(18,4),
	--		wURemark				VARCHAR(20)
	--);
	--SELECT * FROM @AgentSummaryCredit_UpLvl
	CREATE TABLE #sAgentUpLv (
		wAgentCodeIn varchar(14) NOT NULL DEFAULT '',
		wAgentLevel INT NOT NULL DEFAULT 0,
		wUpAgentCodeIn varchar(14) NOT NULL DEFAULT '',
		wShareLevel INT,
		wGroupHasCapital BIT DEFAULT 0,
		PRIMARY KEY (
			wUpAgentCodeIn,
			wAgentCodeIn
			)
		);

	-- SHR_MODE ----------------------------------------------------------------
	DECLARE @sYearMth varchar(6)
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'

	SELECT @sYearMth = max(wYear + wMonth)
	FROM mSettlePeriod s
	INNER JOIN (
		SELECT Max(wDate) AS wDate
		FROM eCompShift
		WHERE wComplete = 0
		) f
		ON f.wDate BETWEEN s.wStartDate AND s.wEndDate

	--	
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
	BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

	----------------------------------------------------------------------------
	-- AgentLevel Set
	----------------------------------------------------------------------------------------------------
	-- 搵此Agent 全線所有Agent 及是那一層
	DECLARE @sAgentCodeIn varchar(14)

	SELECT @sAgentCodeIn = wLvlAgentCodeIn
	FROM mAgentLevel
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wAgentLevel = 1

	IF (@pIsUpAgent = 'N')
	BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn
	END

	-- ADD Level 1 Agent Downline seperate if SHR Interface
	IF (@sSHRInterfaceOn = 'Y')
	BEGIN
		DECLARE @sAgentCodeIn_Level1 VARCHAR(14)

		SELECT @sAgentCodeIn_Level1 = wLvlAgentCodeIn
		FROM mAgentLevel v
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND wAgentLevel = 1

		INSERT INTO #sAgentUpLv (
			wUpAgentCodeIn,
			wAgentCodeIn,
			wAgentLevel,
			wShareLevel,
			wGroupHasCapital
			)
		SELECT v.wLvlAgentCodeIn,
			v.wAgentCodeIn,
			v.wLevel,
			v.wShareLevel,
			wGroupHasCapital
		FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn_Level1, 0, 'Y') v

		--用來把自己Agent 的 Level 變得高過其他的Agent 的 Level
		UPDATE #sAgentUpLv
		SET wAgentLevel = 0
		WHERE wAgentCodeIn = @pAgentCodeIn
	END
	ELSE
	BEGIN
		INSERT INTO #sAgentUpLv (
			wUpAgentCodeIn,
			wAgentCodeIn,
			wAgentLevel,
			wShareLevel,
			wGroupHasCapital
			)
		SELECT a.wLvlAgentCodeIn,
			a.wAgentCodeIn,
			b.wAgentLevel,
			a.wShareLevel,
			a.wGroupHasCapital
		FROM mAgentLevel a
		INNER JOIN mAgentLevel b
			ON a.wAgentCodeIn = b.wLvlAgentCodeIn
				AND b.wAgentCodeIn = b.wLvlAgentCodeIn
		WHERE a.wLvlAgentCodeIn = @sAgentCodeIn
			AND a.wType = 'AGENT'
			AND a.wExpireYearMth = ''
			AND b.wType = 'AGENT'
			AND b.wExpireYearMth = ''
	END;

	--WITH cteCreditTran
	--AS (
	--	SELECT c.wAgentCodeIn,
	--		wCreditAmt AS wCreditAmtGroup,
	--		wCreditCapitalAmt AS wCreditCapitalAmtGroup,
	--		wCapitalAmt AS wCapitalAmtGroup,
	--		wMasterCasinoCreditAmt AS wMasterCasinoCreditAmtGroup,
	--		wCashLoanAmt AS wCashLoanAmtGroup,
	--		wCreditAmtYellow,
	--		wCreditAmtForeign,
	--		wURemark
	--	FROM eCreditTran c
	--	INNER JOIN (
	--		SELECT wAgentCodeIn
	--		FROM #sAgentUpLv
	--		GROUP BY wAgentCodeIn
	--		) a
	--		ON c.wAgentCodeIn = a.wAgentCodeIn
	--	WHERE c.wStatus = 'O'
	--	),
	;WITH cteAgentBal
	AS (
		SELECT wAgentCodeIn,
			SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
			SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
			SUM(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,
			SUM(wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
		FROM mAgentBal ma
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
			) mcp
			ON ma.wCurrCode = mcp.wCurr
		GROUP BY wAgentCodeIn
			/*For mac01
			SELECT 
        		wAgentCodeIn, 
				SUM(wStoreCashChip) AS wStoreCashChip, SUM(wMthInterestAmt) AS wMthInterestAmt,
				SUM(wCapitalAmt) AS wCapitalAmt, SUM(wYellowAmt) AS wYellowAmt
			FROM
        		mAgentBal ma
			LEFT JOIN 
				mCompany mc  on ma.wCompNo =mc.wCompNo and ma.wCurrCode = mc.wCurrCode
			WHERE
				--(@pLocation='' or mc.wLocation = @pLocation)
				--ma.wCurrCode = 'HKD'
				mc.wLocationGrp ='mac01'
			GROUP BY 
        		wAgentCodeIn
		*/
		),
	cteAgentCredit
	AS (
		SELECT ac.wAgentCodeIn, 
			   ISNULL(CAST(ac.wCreditAmt AS NUMERIC(18, 4)), 0) AS wCreditAmt, 
			   ISNULL(CAST(ac.wCreditAmtYellow AS NUMERIC(18, 4)),  0) AS wCreditAmtYellow, 
			   ISNULL(CAST(ac.wCreditAmtForeign AS NUMERIC(18, 4)), 0) AS wCreditAmtForeign, 
			   ISNULL(CAST(ac.wCapitalAmt AS NUMERIC(18, 4)), 0) AS wCapitalAmt, 
			   ISNULL(CAST(ac.wMasterCasinoCreditAmt AS NUMERIC(18, 4)), 0) AS wMasterCasinoCreditAmt,
			   ISNULL(CAST(ac.wCreditCapitalAmt AS NUMERIC(18, 4)), 0) AS wCreditCapitalAmt,
			   ISNULL(CAST(ac.wCashLoanAmt AS NUMERIC(18, 4)), 0) AS wCashLoanAmt,
			   ISNULL(CAST(ab.wMthInterestAmt AS NUMERIC(18, 4)), 0) AS wMthInterestAmt,
			   ac.wURemark
		FROM (
			SELECT a.wAgentCodeIn,
				wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
				wCreditAmtYellow = SUM(ISNULL(wCreditAmtYellow, 0)),
				wCreditAmtForeign = SUM(ISNULL(wCreditAmtForeign, 0)),
				wCapitalAmt = (SUM(ISNULL(wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wForeignCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1))),
				wMasterCasinoCreditAmt = SUM(ISNULL(wMasterCasinoCreditAmt, 0)),
				wCreditCapitalAmt = SUM(ISNULL(wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
				wCashLoanAmt = SUM(ISNULL(wCashLoanAmt, 0)),
				MAX(wURemark) AS wURemark
			FROM mAgent a WITH (NOLOCK)
			LEFT JOIN eCreditTran ct WITH (NOLOCK)
				ON a.wAgentCodeIn = ct.wAgentCodeIn
					AND ct.wStatus = 'O'
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', 'HKD', null) -- use 日rate
				) mcp
				ON ct.wCurrCode = mcp.wCurr
			WHERE a.wStatus = 'A'
				AND a.wType = 'AGENT'
			GROUP BY a.wAgentCodeIn--,
				--wURemark
			) AS ac
		FULL JOIN cteAgentBal ab
			ON ac.wAgentCodeIn = ab.wAgentCodeIn
		INNER JOIN (
			SELECT wAgentCodeIn
			FROM #sAgentUpLv
			GROUP BY wAgentCodeIn
			) al
			ON al.wAgentCodeIn = ac.wAgentCodeIn
		)
	SELECT wAgentCodeIn,
		wType,
		wAmount,
		wURemark
	INTO #Rtn
	FROM cteAgentCredit
	UNPIVOT(wAmount FOR wType IN ([wCapitalAmt], [wMthInterestAmt], [wMasterCasinoCreditAmt], [wCreditAmt], [wCreditCapitalAmt], [wCreditAmtYellow], [wCreditAmtForeign], [wCashLoanAmt])) pv

	SELECT sa.wAgentCodeIn,
		sa.wAgentLevel,
		sa.wShareLevel,
		sa.wGroupHasCapital,
		wCreditAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END) + SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt' THEN rt.wAmount ELSE 0 END) + SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END) + SUM(CASE WHEN rt.wType = 'wMthInterestAmt' THEN rt.wAmount ELSE 0 END),
		wMthInterestAmt = SUM(CASE WHEN rt.wType = 'wMthInterestAmt' THEN rt.wAmount ELSE 0 END),
		wCapitalAmt = SUM(CASE WHEN rt.wType = 'wCapitalAmt' THEN rt.wAmount ELSE 0 END),
		wMasterCasinoCreditAmt = SUM(CASE WHEN rt.wType = 'wMasterCasinoCreditAmt' THEN rt.wAmount ELSE 0 END),
		wNonGroupCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),
		wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END),
		wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),
		wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END),
		wCashLoanAmt = SUM(CASE WHEN rt.wType = 'wCashLoanAmt' THEN rt.wAmount ELSE 0 END),
		wURemark
	INTO #RtnResult
	FROM #sAgentUpLv sa
	INNER JOIN #Rtn rt
		ON sa.wAgentCodeIn = rt.wAgentCodeIn
	GROUP BY sa.wAgentCodeIn,
		sa.wAgentLevel,
		sa.wShareLevel,
		sa.wGroupHasCapital,
		wURemark

	UPDATE rr
	SET wCreditAmt = wCreditAmt + r.wAmount
	FROM #RtnResult rr
	INNER JOIN #Rtn r
		ON rr.wAgentCodeIn = r.wAgentCodeIn
			AND r.wType = 'wCreditAmt'

	UPDATE rr
	SET wCreditAmt = wCreditAmt + r.wAmount
	FROM #RtnResult rr
	INNER JOIN #Rtn r
		ON rr.wAgentCodeIn = r.wAgentCodeIn
			AND r.wType = 'wCashLoanAmt'

	UPDATE rr
	SET wCreditAmt = wCreditAmt + r.wAmount
	FROM #RtnResult rr
	INNER JOIN #Rtn r
		ON rr.wAgentCodeIn = r.wAgentCodeIn
			AND r.wType = 'wCreditAmtForeign'

	UPDATE rr
	SET wCreditAmt = wCreditAmt + r.wAmount
	FROM #RtnResult rr
	INNER JOIN #Rtn r
		ON rr.wAgentCodeIn = r.wAgentCodeIn
			AND r.wType = 'wCreditAmtYellow'

	SELECT a.*,
		b.wAgentCode_Display
	FROM #RtnResult a
	INNER JOIN mAgent b
		ON a.wAgentCodeIn = b.wAgentCodeIn
	WHERE (
			wMthInterestAmt != 0
			OR wCapitalAmt != 0
			)
		OR (
			a.wAgentCodeIn IN (
				SELECT a.wLvlAgentCodeIn
				FROM mAgentLevel a
				WHERE a.wAgentCodeIn = @pAgentCodeIn
					AND a.wType = 'AGENT'
					AND a.wExpireYearMth = ''
				)
			)

	IF OBJECT_ID('tempdb..#sAgentUpLv') IS NOT NULL
		DROP TABLE #sAgentUpLv
END



GO
