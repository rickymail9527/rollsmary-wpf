SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentCapital]
(
    @pAgentCodeIn VARCHAR(14),
	@pAppType VARCHAR(20)=''
	/*
       Finance App
	   5.1 Get Agent Capital 戶口股本

	   EXEC [apiGet].[Finance_GetAgentCapital]  '1000010180'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	 ( 
	    RowNum INT IDENTITY(1,1), 
		JsonType VARCHAR(10), 
	    AgentCodeIn VARCHAR(14),
		TotalAmountHKD NUMERIC(18,4) NOT NULL,
		CurrCode VARCHAR(3),
		Amount NUMERIC(18,4) NOT NULL
	);

	--FOR DBML 
	 
	  --select * from @sRtnLst
	  --RETURN
	
    DECLARE @sAgentCodeIn VARCHAR(14),
		    @sTotalAmountHKD NUMERIC(18,4)

	SET @sAgentCodeIn = @pAgentCodeIn;

	----------CREATE TABLE  --------------

	CREATE TABLE #sAgentCapitalCurrLst(
		AgentCodeIn VARCHAR(14),
		CurrCode VARCHAR(3),
		Amount  NUMERIC(18,4) 
	)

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
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')

    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10);

	SELECT  @sAgentCode =  ma.wAgentCode,
	        @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	;WITH cteAgentCapitalCurrLst AS(
		SELECT mab.wAgentCodeIn,	
			   mab.wCurrCode,
			   wCapitalAmt = SUM((ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0))) 
		FROM Rollsmary.dbo.mAgentBal mab
		WHERE mab.wAgentCodeIn = @sAgentCodeIn
		GROUP BY mab.wAgentCodeIn, mab.wCurrCode
	)

	INSERT INTO #sAgentCapitalCurrLst (AgentCodeIn , CurrCode ,Amount)
	SELECT  caccl.wAgentCodeIn ,
			caccl.wCurrCode ,
			ISNULL(caccl.wCapitalAmt,0) 
	FROM  cteAgentCapitalCurrLst caccl
	WHERE caccl.wCapitalAmt > 0

	--insert CurrLst
	INSERT INTO @sRtnLst (JsonType,AgentCodeIn,TotalAmountHKD,CurrCode,Amount)
	SELECT 'CURRLST',
	    ccl.AgentCodeIn,
		0,
		ccl.CurrCode,
		ccl.Amount
	FROM #sAgentCapitalCurrLst ccl

	SELECT @sTotalAmountHKD = SUM(ISNULL(ccl.Amount,0) * (1 /ISNULL(curr.wFxRate,1))) 
	FROM #sAgentCapitalCurrLst ccl
	LEFT JOIN #tmpCurrRate curr ON ccl.CurrCode = curr.wToCurrCode

	--insert total
	INSERT INTO @sRtnLst (JsonType,AgentCodeIn,TotalAmountHKD,CurrCode,Amount)
	SELECT 'TOTAL',
			@sAgentCodeIn,
			ISNULL(@sTotalAmountHKD,0),
			NULL,
			0

	
	SELECT * FROM @sRtnLst

	IF OBJECT_ID('tempdb..#sAgentCapitalCurrLst') IS NOT NULL
		DROP TABLE #sAgentCapitalCurrLst

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate


END



GO
