SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentBal]
(
	/*
	   Finance App
	   7.1 Get Agent Bal 戶口存款

	   EXEC [apiGet].[Finance_GetAgentBal]  '1000010180', 'macau', 'CNY'
	*/

	@pAgentCodeIn	VARCHAR(14),
	@pLocation		VARCHAR(50) = '',
	@pCurrCode		VARCHAR(3) = '',
	@pAppType		VARCHAR(20)=''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	 ( 
	    RowNum INT IDENTITY(1,1), 
		JsonType VARCHAR(10),         -- 'CURRLST'/'TOTAL'
	    AgentCodeIn VARCHAR(14),
		TotalAmountHKD  NUMERIC(18,4) NOT NULL,--總存款
		CurrCode VARCHAR(3),          --貨幣
		Amount  NUMERIC(18,4) NOT NULL,        --戶口結餘
		ChipBAmt NUMERIC(18,4) NOT NULL,      --存款結餘
		ChipIAmt NUMERIC(18,4) NOT NULL,       --存單
		MthInterestAmt NUMERIC(18,4) NOT NULL, --月息
		CapitalAmt NUMERIC(18,4) NOT NULL     --股本
	);

	----FOR DBML 
	 
	  --Select * from @sRtnLst
	  --RETURN
	
    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	----------CREATE TABLE  --------------
	CREATE TABLE #sAgentBalCurrLst(
		AgentCodeIn VARCHAR(14),
		CurrCode VARCHAR(3),
		Amount NUMERIC(18,4),
		ChipBAmt NUMERIC(18,4),
		ChipIAmt NUMERIC(18,4),
		MthInterestAmt NUMERIC(18,4),
		CapitalAmt NUMERIC(18,4)
	)

	CREATE TABLE #sCurrLst (
	   AgentCodeIn VARCHAR(14),
	   CurrCode	   VARCHAR(3)
    );

	--匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate NUMERIC(18,6),
		wFxRateDivide NUMERIC(18,6),
		wFxRate_Mth NUMERIC(18,6),
		wFxRateDivide_Mth NUMERIC(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)
	----------CREATE TABLE END --------------
	
	---------------------------------------------------------------------------------------------------
	-- AppType Handle
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)

	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@pAppType = 'MACAU' OR mc.wLocation <> 'macau' OR @pAppType = '') 
		AND (@pAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau' OR @pAppType = '')
		
	---------------------------------------------------------------------------------------------------
    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10)

	SELECT  @sAgentCode =  ma.wAgentCode,
	        @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	DECLARE @sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE()),
			@sTotalAmountHKD NUMERIC(18,4)

	-- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END
	
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')

	INSERT INTO #sCurrLst(CurrCode) 
	SELECT mc.wCurrCode
	FROM Rollsmary.dbo.mCurrency mc
	GROUP BY mc.wCurrCode

	UPDATE #sCurrLst
	SET AgentCodeIn = @sAgentCodeIn

	;WITH cteAgentBalCurrLst AS (	   
	   SELECT mab.wCurrCode,
		      wChipB = SUM(mab.wStoreCashChip),
			  wChipI = SUM(mab.wStoreChip),
			  wMthInterestAmt = SUM(ISNULL(mab.wMthInterestAmt,0)),
			  wCapitalAmt = SUM(ISNULL(mab.wCapitalAmt,0) + ISNULL(mab.wForeignCapitalAmt,0))
	   FROM Rollsmary.dbo.mAgentBal mab
	   INNER JOIN @sCompList scl
			ON scl.wCompNo = mab.wCompNo
	   INNER JOIN　RollsMary.dbo.mCompany AS mcomp 
			ON mcomp.wCompNo = mab.wCompNo
	   WHERE mab.wAgentCodeIn = @sAgentCodeIn 
			AND (mcomp.wLocation = @pLocation  OR ISNULL(@pLocation, '') = '')
			AND (mab.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
	   GROUP BY mab.wCurrCode
	)
	INSERT INTO #sAgentBalCurrLst (AgentCodeIn ,CurrCode,Amount,ChipBAmt,ChipIAmt,MthInterestAmt,CapitalAmt)
	   SELECT cl.AgentCodeIn,
		    cl.CurrCode,
			Amount = ISNULL(cabcl.wChipB,0) + ISNULL(cabcl.wChipI,0) + ISNULL(cabcl.wMthInterestAmt,0) + ISNULL(cabcl.wCapitalAmt,0),
			ISNULL(cabcl.wChipB,0) ,
			ISNULL(cabcl.wChipI,0) ,
			ISNULL(cabcl.wMthInterestAmt,0) ,
			ISNULL(cabcl.wCapitalAmt,0)          
	 FROM #sCurrLst cl
	 LEFT JOIN cteAgentBalCurrLst cabcl ON cabcl.wCurrCode = cl.CurrCode
	 WHERE ISNULL(cabcl.wChipB,0) + ISNULL(cabcl.wChipI,0) + ISNULL(cabcl.wMthInterestAmt,0) + ISNULL(cabcl.wCapitalAmt,0) <> 0

	-------------------------------------------------------------------------------
	-- Handle MACAU Data to HKD only
	IF (@pAppType = 'MACAU')
	BEGIN
		UPDATE stdl
		SET stdl.CurrCode = 'HKD', 
			stdl.Amount = stdl.Amount * tcr.wFxRate, 
			stdl.ChipBAmt = stdl.ChipBAmt * tcr.wFxRate, 
			stdl.ChipIAmt = stdl.ChipIAmt * tcr.wFxRate, 
			stdl.MthInterestAmt = stdl.MthInterestAmt * tcr.wFxRate, 
			stdl.CapitalAmt = stdl.CapitalAmt * tcr.wFxRate
		--SELECT * 
		FROM #sAgentBalCurrLst stdl
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = stdl.CurrCode
		WHERE stdl.CurrCode <> 'HKD'
	END
		
	-------------------------------------------------------------------------------
	 --insert CurrLst
	INSERT INTO @sRtnLst (JsonType ,AgentCodeIn,TotalAmountHKD ,CurrCode, Amount, ChipBAmt , ChipIAmt, MthInterestAmt,CapitalAmt )  
	SELECT 'CURRLST',
	        abl.AgentCodeIn,
			0,
			abl.CurrCode,
			SUM(abl.Amount),
			SUM(abl.ChipBAmt),
		    SUM(abl.ChipIAmt),
			SUM(abl.MthInterestAmt),
			SUM(abl.CapitalAmt)
	FROM #sAgentBalCurrLst abl 
	GROUP BY abl.AgentCodeIn, abl.CurrCode

	SELECT @sTotalAmountHKD = SUM(ISNULL(abl.Amount,0) * curr.wFxRate)
	FROM #sAgentBalCurrLst abl
	LEFT JOIN #tmpCurrRate curr ON abl.CurrCode = curr.wCurrCode
	GROUP BY abl.AgentCodeIn

	--insert total
	 INSERT INTO @sRtnLst (JsonType ,AgentCodeIn,TotalAmountHKD ,CurrCode, Amount, ChipBAmt , ChipIAmt, MthInterestAmt,CapitalAmt )  
     SELECT 'TOTAL',
	        @sAgentCodeIn,
			ISNULL(@sTotalAmountHKD,0),
			NULL,  --貨幣
			0,     --戶口結餘
			0,     --存款結餘
			0,     --存單
			0,     --月息
			0     --股本

	SELECT * FROM  @sRtnLst

	IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
		DROP TABLE #sCurrLst
	IF OBJECT_ID('tempdb..#sAgentBalCurrLst') IS NOT NULL
		DROP TABLE #sAgentBalCurrLst
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate


END








GO
