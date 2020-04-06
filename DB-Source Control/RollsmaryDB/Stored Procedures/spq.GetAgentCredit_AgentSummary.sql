SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetAgentCredit_AgentSummary] (

	/*
		exec [spq].[GetAgentCredit_AgentSummary] '1000010180','HKD','CREDITCAPITAL'
		exec [spq].[GetAgentCredit_AgentSummary] '1000010180','HKD','CREDIT'
		exec [spq].[GetAgentCredit_AgentSummary] '1000010180','HKD','CASHLOAN'
		exec [spq].[GetAgentCredit_AgentSummary] '1000010180','HKD','CREDITAMTFOREIGN'
		exec [spq].[GetAgentCredit_AgentSummary] '1000010180','HKD','CREDITAMTYELLOW'
		SELECT * FROM dbo.eCreditTran
	*/

	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3),
	@pType VARCHAR(50) = 'CREDIT' --CREDITCAPITAL = U可簽額 ,CREDIT = 信賃額, CASHLOAN = 個人借貸, CREDITAMTFOREIGN 海外, CREDITAMTYELLOW 營運
	)
AS

BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	DECLARE @CurrencyList AS TABLE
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

	INSERT INTO @CurrencyList SELECT * FROM dbo.fnGetCurrList_All('', @pCurrCode, '', '')

	;WITH cteAllCreditTran AS (
		SELECT RowID, wCreditAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt, wCashLoanAmt,wCreditAmtForeign, wCreditAmtYellow,ect.wPokerCreditAmt,ect.wPokerPropsCreditAmt,wCurrCode, wAgentCodeIn, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		--UNION ALL
		--SELECT RowID, wCreditAmt, wCurrCode, wAgentCodeIn, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT ROW_NUMBER() OVER (
			ORDER BY ect.wCurrCode
			) AS RowID,
		ect.wCurrCode,
		mcp.wCName,
		CASE @pType
			--WHEN 'MasterCasinoCredit' THEN ISNULL(ect.wMasterCasinoCreditAmt, 0) 
			WHEN 'CREDITCAPITAL' THEN ISNULL(ect.wCreditCapitalAmt, 0) 
			WHEN 'CREDIT' THEN ISNULL(ect.wCreditAmt, 0) 
			WHEN 'CASHLOAN' THEN ISNULL(ect.wCashLoanAmt, 0) 
			WHEN 'CREDITAMTFOREIGN' THEN ISNULL(ect.wCreditAmtForeign, 0) 
			WHEN 'CREDITAMTYELLOW' THEN ISNULL(ect.wCreditAmtYellow, 0) 
			WHEN 'POKER' THEN ISNULL(ect.wPokerCreditAmt, 0) 
			WHEN 'POKERPROS' THEN ISNULL(ect.wPokerPropsCreditAmt,0)
		END AS wCreditAmt,
		@pCurrCode AS wToCurrCode,
		CASE @pType
			--WHEN 'MasterCasinoCredit' THEN ISNULL(ect.wMasterCasinoCreditAmt, 0) 
			WHEN 'CREDITCAPITAL' THEN ISNULL(wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)
			WHEN 'CREDIT' THEN ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)
			WHEN 'CASHLOAN' THEN ISNULL(wCashLoanAmt, 0) * ISNULL(mcp.wFxRate, 1)
			WHEN 'CREDITAMTFOREIGN' THEN ISNULL(wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)
			WHEN 'CREDITAMTYELLOW' THEN ISNULL(wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)
			WHEN 'POKER' THEN ISNULL(wPokerCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)
			WHEN 'POKERPROS' THEN ISNULL(ect.wPokerPropsCreditAmt,0) * ISNULL(mcp.wFxRate,1)
		END AS wCreditAmtRatedTo
	FROM cteAllCreditTran ect
	LEFT JOIN @CurrencyList mcp ON ect.wCurrCode = mcp.wCurrCode
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
		AND ect.wStatus = 'O'
END


GO
