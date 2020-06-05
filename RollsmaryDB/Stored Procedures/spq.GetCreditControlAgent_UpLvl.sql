SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetCreditControlAgent_UpLvl] (
	/*
		exec spq.GetCreditControlAgent_UpLvl '1000010180'
		exec spq.GetAgentSummaryCredit_UpLvl '1600029856'
		exec spq.GetAgentSummaryCredit_UpLvl '1000031235'
		
		exec spq.GetAgentSummaryCredit_UpLvl '1000010181'
		exec spq.GetAgentSummaryCredit_UpLvl '1000010016'
		exec spq.GetAgentSummaryCredit_UpLvl '1000014967'
	*/
	/*
	Remark:
		wCreditAmt - 股本M Type
		wCreditCapitalAmt - IOU, 公司U Type
		wCashLoanAmt - 現金M eIOUTran (wIOUType = 'CH')
		wCreditAmtYellow - 營運M
		wCreditAmtForeign - 海外M
	*/
	@pAgentCodeIn VARCHAR(18),
	@pIsUpAgent NVARCHAR(1) = 'N' -- 'Y' = 包哂所有上線(借貨批額用) 'N' = 只顯示自己(唱歌仔用)
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	/*
	DECLARE @sRtn TABLE(
	wAgentCodeIn			varchar(18),
	wAgentLevel				int,
	wShareLevel				int,
	wGroupHasCapital		bit,
	wCreditAmt				numeric(18,4),
	wMthInterestAmt			numeric(18,4),
	wCapitalAmt				numeric(18,4),
	wMasterCasinoCreditAmt	numeric(18,4),
	wNonGroupCreditAmt		numeric(18,4),
	wCreditCapitalAmt		numeric(18,4),
	wCreditAmtYellow		numeric(18,4),
	wCreditAmtForeign		numeric(18,4),
	wCashLoanAmt			numeric(18,4),
	wURemark				varchar(20),
	wAgentCode_Display		nvarchar(60),
	wExpenseHKD				numeric(18,4),
	wPenaltyHKD				numeric(18,4)
	)
	SELECT * FROM @sRtn 
    RETURN
	*/
	CREATE TABLE #sAgentUpLv (
		wAgentCodeIn VARCHAR(18) NOT NULL DEFAULT '',
		wAgentLevel INT NOT NULL DEFAULT 0,
		wUpAgentCodeIn VARCHAR(18) NOT NULL DEFAULT '',
		wShareLevel INT,
		wGroupHasCapital BIT DEFAULT 0,
		PRIMARY KEY (
			wUpAgentCodeIn,
			wAgentCodeIn
			)
		);

	-- SHR_MODE ----------------------------------------------------------------
	DECLARE @sYearMth NVARCHAR(6)
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'
	DECLARE @sExpenseHKD	numeric(18,4),@sPenaltyHKD NUMERIC(18,4),@sMainCompNo INT

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now()) 
	
		
	SELECT @sMainCompNo = dbo.fnGetMainCompNo(-1, '')
	SET @sYearMth = dbo.fnGetNowPeriodYearMonth(@sMainCompNo)

	--	
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
	BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END

	----------------------------------------------------------------------------
	-- AgentLevel Set
	----------------------------------------------------------------------------------------------------
	-- 搵此Agent 全線所有Agent 及是那一層
	DECLARE @sAgentCodeIn VARCHAR(18)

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
		DECLARE @sAgentCodeIn_Level1 VARCHAR(18)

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
		FROM 
        	mAgentBal ma
		LEFT JOIN
        	#sCurrRate AS mcp ON ma.wCurrCode = mcp.wCurrCode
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
	cteAllCreditTran 
	AS (
		SELECT RowID, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt, wForeignCapitalAmt, wMasterCasinoCreditAmt,
		wCreditCapitalAmt, wCashLoanAmt, wURemark, wAgentCodeIn, wStatus, wCurrCode
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wCreditAmt, wCreditAmtYellow, wCreditAmtForeign, wCapitalAmt, wForeignCapitalAmt, wMasterCasinoCreditAmt,
		-- wCreditCapitalAmt, wCashLoanAmt, wURemark, wAgentCodeIn, wStatus, wCurrCode 
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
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
			LEFT JOIN cteAllCreditTran ct WITH (NOLOCK)
				ON a.wAgentCodeIn = ct.wAgentCodeIn
					AND ct.wStatus = 'O'
			LEFT JOIN (
				SELECT *
				FROM #sCurrRate
				) mcp
				ON ct.wCurrCode = mcp.wCurrCode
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

		SELECT
			@sPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	eIOUPenalty (nolock) ip 
		
        WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
			AND wAgentCodeIn = @pAgentCodeIn
        GROUP BY
        	wAgentCodeIn

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@sYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;
								
    ;WITH cteAllExpTran AS (
		  SELECT wAmount, wTotSetAmt, wCurCode, wAgentCodeIn, wPeriodCodeIn FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT wAmount, wTotSetAmt, wCurCode, wAgentCodeIn, wPeriodCodeIn FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
    )
    SELECT 
	   @sExpenseHKD = SUM((wAmount - wTotSetAmt) * er.wFxRate) 
    FROM 
	   cteAllExpTran ep 
    LEFT JOIN 
	   #sCurrRate er ON ep.wCurCode = er.wCurrCode 
    WHERE 
	   wAgentCodeIn = @pAgentCodeIn AND wPeriodCodeIn LIKE '%' + @sYearMth + '%'

	
	SELECT a.*,
		b.wAgentCode_Display,
		@sExpenseHKD AS wExpenseHKD ,
		@sPenaltyHKD AS wPenaltyHKD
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

	IF OBJECT_ID('tempdb..#Rtn') IS NOT NULL
		DROP TABLE #Rtn

	IF OBJECT_ID('tempdb..#RtnResult') IS NOT NULL
		DROP TABLE #RtnResult

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
    
    
END

GO
