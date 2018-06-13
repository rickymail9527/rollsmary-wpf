SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCreditHistory]
(
	/*
		SUN CRM 1.21 GetAgentCreditHistory

		exec [apiGet].[SUNCRM_GetAgentCreditHistory] '1000010180'
	*/

	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    --For dbml
	--DECLARE @sTemp TABLE(
	--	wCreditAmt				NUMERIC(18,4),
	--	wCashLoanAmt			NUMERIC(18,4),
	--	wCapitalAmt				NUMERIC(18,4),
	--	wCreditCapitalAmt		NUMERIC(18,4),
	--	wMthInterestAmt			NUMERIC(18,4),
	--	wUpdDt					DATETIME2(7),
	--	wMasterCasinoCreditAmt	NUMERIC(18,4),
	--	wRemark					NVARCHAR(500),
	--	wURemark				VARCHAR(20),
	--	wForeignCapitalAmt		NUMERIC(18,4),
	--	wCurrCode				VARCHAR(3),
	--	wSetAmtDate				DATETIME2(7)
	--)
	--SELECT * FROM @sTemp RETURN;

	SET NOCOUNT ON;

	CREATE TABLE #sTmpCreditTran (
		wRowOrder				INT,
		RowID					BIGINT,
		wCageCodeIn				VARCHAR(14),
		wAgentCodeIn			VARCHAR(14),
		wCreditAmt				NUMERIC(18,4),
		wCashLoanAmt			NUMERIC(18,4),
		wCapitalAmt				NUMERIC(18,4),
		wCreditCapitalAmt		NUMERIC(18,4),
		wMthInterestAmt			NUMERIC(18,4),
		wMasterCasinoCreditAmt	NUMERIC(18,4),
		wRemark					NVARCHAR(500),
		wURemark				VARCHAR(20),
		wCreditAmtForeign		NUMERIC(18,4),
		wForeignCapitalAmt		NUMERIC(18,4),
		wIOUContractNo			NVARCHAR(50),
		wUpdBy					BIGINT,
		wUpdDt					DATETIME2(7),
		wCurDateTime			DATETIME2(7),
		wCreateDate				DATETIME2(7),
		wCurrCode				VARCHAR(3),
		wStatus					CHAR(1)
	)

	CREATE TABLE #sCreditTranLst (
		wRowOrder				INT,
		RowID					BIGINT,
		wCageCodeIn				VARCHAR(14),
		wAgentCodeIn			VARCHAR(14),
		wCreditAmt				NUMERIC(18,4),
		wCashLoanAmt			NUMERIC(18,4),
		wCapitalAmt				NUMERIC(18,4),
		wCreditCapitalAmt		NUMERIC(18,4),
		wMthInterestAmt			NUMERIC(18,4),
		wMasterCasinoCreditAmt	NUMERIC(18,4),
		wRemark					NVARCHAR(500),
		wURemark				VARCHAR(20),
		wCreditAmtForeign		NUMERIC(18,4),
		wForeignCapitalAmt		NUMERIC(18,4),
		wIOUContractNo			NVARCHAR(50),
		wUpdBy					BIGINT,
		wUpdDt					DATETIME2(7),
		wCurDateTime			DATETIME2(7),
		wCreateDate				DATETIME2(7),
		wCurrCode				VARCHAR(3),
		wStatus					CHAR(1)
	)

	-- Get all CreditTran with sorting
	INSERT INTO #sTmpCreditTran
			( wRowOrder, RowID, wCageCodeIn, wAgentCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
				wMthInterestAmt, wMasterCasinoCreditAmt, wRemark, wURemark, wCreditAmtForeign, wForeignCapitalAmt,
				wIOUContractNo, wUpdBy, wUpdDt, wCurDateTime, wCreateDate, wCurrCode, wStatus )
	SELECT 
		ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, ect.wCurrCode ORDER BY ect.wCurDateTime DESC) AS wRowOrder, 
		ect.RowID, 
		ect.wCageCodeIn, 
		ect.wAgentCodeIn, 
		ect.wCreditAmt, 
		ect.wCashLoanAmt, 
		ect.wCapitalAmt, 
		ect.wCreditCapitalAmt, 
		ect.wMthInterestAmt, 
		ect.wMasterCasinoCreditAmt, 
		ect.wRemark, 
		ect.wURemark, 
		ect.wCreditAmtForeign, 
		ect.wForeignCapitalAmt, 
		ect.wIOUContractNo, 
		ect.wUpdBy,
		ect.wUpdDt, 
		ect.wCurDateTime, 
		ect.wCreateDate, 
		ect.wCurrCode, 
		ect.wStatus
	FROM dbo.eCreditTran ect
	LEFT JOIN dbo.eCreditTranPreset ectp 
		ON ectp.wCreditTranRefRID = ect.RowID
	WHERE 
		ectp.RowID IS NULL
		AND (ect.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')

	-- 拎最新果1條
	INSERT INTO #sCreditTranLst
			( wRowOrder, RowID, wCageCodeIn, wAgentCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
				wMthInterestAmt, wMasterCasinoCreditAmt, wRemark, wURemark, wCreditAmtForeign, wForeignCapitalAmt,
				wIOUContractNo, wUpdBy, wUpdDt, wCurDateTime, wCreateDate, wCurrCode, wStatus )	
	SELECT stct.wRowOrder, stct.RowID, stct.wCageCodeIn, stct.wAgentCodeIn, stct.wCreditAmt, stct.wCashLoanAmt,
			stct.wCapitalAmt, stct.wCreditCapitalAmt, stct.wMthInterestAmt, stct.wMasterCasinoCreditAmt, stct.wRemark,
			stct.wURemark, stct.wCreditAmtForeign, stct.wForeignCapitalAmt, stct.wIOUContractNo, stct.wUpdBy, stct.wUpdDt,
			stct.wCurDateTime, stct.wCreateDate, stct.wCurrCode, stct.wStatus
	FROM #sTmpCreditTran stct
	WHERE stct.wRowOrder = 1

	-- 取當中最後3個月的變化部份記錄
	;WITH cteEndDateLst AS (
		SELECT 
			stct.wAgentCodeIn, 
			stct.wCurrCode, 
			DATEADD(mm, DATEDIFF(mm, 0, DATEADD(MONTH, -3, ISNULL(stct.wCurDateTime, stct.wCreateDate))), 0) AS wEndDate 
		FROM #sTmpCreditTran stct
		WHERE stct.wRowOrder = 2
	)
	INSERT INTO #sCreditTranLst
			( wRowOrder, RowID, wCageCodeIn, wAgentCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
				wMthInterestAmt, wMasterCasinoCreditAmt, wRemark, wURemark, wCreditAmtForeign, wForeignCapitalAmt,
				wIOUContractNo, wUpdBy, wUpdDt, wCurDateTime, wCreateDate, wCurrCode, wStatus )
	SELECT stct.wRowOrder, stct.RowID, stct.wCageCodeIn, stct.wAgentCodeIn, stct.wCreditAmt, stct.wCashLoanAmt,
			stct.wCapitalAmt, stct.wCreditCapitalAmt, stct.wMthInterestAmt, stct.wMasterCasinoCreditAmt, stct.wRemark,
			stct.wURemark, stct.wCreditAmtForeign, stct.wForeignCapitalAmt, stct.wIOUContractNo, stct.wUpdBy, stct.wUpdDt,
			stct.wCurDateTime, stct.wCreateDate, stct.wCurrCode, stct.wStatus
	FROM #sTmpCreditTran stct
	INNER JOIN cteEndDateLst cel
		ON cel.wAgentCodeIn = stct.wAgentCodeIn
		AND cel.wCurrCode = stct.wCurrCode
	WHERE stct.wRowOrder != 1
		AND ISNULL(stct.wCurDateTime, stct.wCreateDate) >= cel.wEndDate
		

	;WITH cteFirstCredit AS (
		SELECT 
			stct.wAgentCodeIn, 
			stct.wCurrCode, 
			MAX(stct.wRowOrder) AS wFirstCreditOrder
		FROM #sTmpCreditTran stct
		WHERE stct.wRowOrder != 1
		GROUP BY stct.wAgentCodeIn, stct.wCurrCode
	)
	INSERT INTO #sCreditTranLst
			( wRowOrder, RowID, wCageCodeIn, wAgentCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
				wMthInterestAmt, wMasterCasinoCreditAmt, wRemark, wURemark, wCreditAmtForeign, wForeignCapitalAmt,
				wIOUContractNo, wUpdBy, wUpdDt, wCurDateTime, wCreateDate, wCurrCode, wStatus )
	SELECT stct.wRowOrder, stct.RowID, stct.wCageCodeIn, stct.wAgentCodeIn, stct.wCreditAmt, stct.wCashLoanAmt,
			stct.wCapitalAmt, stct.wCreditCapitalAmt, stct.wMthInterestAmt, stct.wMasterCasinoCreditAmt, stct.wRemark,
			stct.wURemark, stct.wCreditAmtForeign, stct.wForeignCapitalAmt, stct.wIOUContractNo, stct.wUpdBy, stct.wUpdDt,
			stct.wCurDateTime, stct.wCreateDate, stct.wCurrCode, stct.wStatus
	FROM #sTmpCreditTran stct
	INNER JOIN cteFirstCredit cf
		ON cf.wAgentCodeIn = stct.wAgentCodeIn
		AND cf.wCurrCode = stct.wCurrCode
		AND stct.wRowOrder = cf.wFirstCreditOrder
	LEFT JOIN #sCreditTranLst sctl
		ON sctl.RowID = stct.RowID
	WHERE 
		sctl.RowID IS NULL


	SELECT 
		--ct.RowID,
		--ct.wCageCodeIn,
		--ct.wAgentCodeIn,
		ct.wCreditAmt AS wCreditAmt, --批額(萬)
		ISNULL(ct.wCashLoanAmt,0) AS wCashLoanAmt, --個人借貸額(萬)
		ct.wCapitalAmt AS wCapitalAmt, --股本(萬)
		ISNULL(ct.wCreditCapitalAmt,0) AS wCreditCapitalAmt, --U可簽額(萬)
		ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt, --月息(萬)
		--u.wCName AS wUserCName,
		--ISNULL(agBal.wStoreCashChip,0) AS wStoreCashChip,
		ct.wUpdDt AS wUpdDt, --批額日期
		ISNULL(ct.wMasterCasinoCreditAmt,0) AS wMasterCasinoCreditAmt, --Credit額(萬)
		ISNULL(ct.wRemark, '') as wRemark,
		ISNULL(ct.wURemark, '') as wURemark,
		--ISNULL(ct.wCreditAmtForeign,0) AS wCreditAmtForeign,
		--a.wAgentCode,
		--a.wCName,
		--ct.wIOUContractNo,
		ISNULL(ct.wForeignCapitalAmt,0) AS wForeignCapitalAmt, --海外股本(萬)
		ct.wCurrCode AS wCurrCode, --貨幣
		--ct.wStatus,
		ct.wCreateDate AS wSetAmtDate
	FROM
		#sCreditTranLst ct
	INNER JOIN
		dbo.mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		dbo.mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID	
	LEFT JOIN 
		  (SELECT wAgentCodeIn,SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
		  SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
		  SUM(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,SUM(wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
		  FROM dbo.mAgentBal ma
		  LEFT JOIN (
				SELECT wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr
				FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
				) mcp
				ON ma.wCurrCode = mcp.wCurr
		   WHERE ma.wAgentCodeIn = @pAgentCodeIn 
		   GROUP BY wAgentCodeIn)
		   agBal ON ct.wAgentCodeIn = agBal.wAgentCodeIn
	ORDER BY ct.wAgentCodeIn, ct.wCurrCode DESC, ct.wCurDateTime DESC

	IF OBJECT_ID('tempdb..#sTmpCreditTran') IS NOT NULL
		DROP TABLE #sTmpCreditTran
	IF OBJECT_ID('tempdb..#sCreditTranLst') IS NOT NULL
		DROP TABLE #sCreditTranLst

	--CREATE TABLE #sCreditTranPresetLst (
	--	RowID					BIGINT,
	--	wAgentCodeIn			VARCHAR(14),
	--	wCurrCode				VARCHAR(3),
	--	wStatus					CHAR(1),
	--	wCreditStartDate		DATETIME2(7),
	--	wCreditEndDate			DATETIME2(7),
	--	wRemark					NVARCHAR(50),
	--	wCreditCapitalAmt		NUMERIC(18,4)
	--)

	--INSERT INTO #sCreditTranPresetLst
	--exec [spq].[GetAgentCreditPreset_AgentCodeIn] @pAgentCodeIn

	--SELECT ROW_NUMBER() OVER (
	--		ORDER BY wCreditStartDate ASC
	--		) AS RowNum
	--	--,RowID
	--	,wAgentCodeIn
	--	,wCurrCode
	--	,wStatus
	--	,wCreditStartDate
	--	,wCreditEndDate
	--	,wRemark
	--	,wCreditCapitalAmt
	--FROM #sCreditTranPresetLst

	--IF OBJECT_ID('tempdb..#sCreditTranPresetLst') IS NOT NULL
	--	DROP TABLE #sCreditTranPresetLst
END
GO
