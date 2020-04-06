SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





create VIEW [testvipRpt].[vwAgentCreditTran_VIP] AS 

	SELECT 
	RowID,
	wAgentCodeIn,
	wCurrCode,
	wCreditAmt,
	ISNULL(wCreditCapitalAmt, 0 ) AS wCreditCapitalAmt,
	wCapitalAmt,
	ISNULL(wForeignCapitalAmt, 0 ) AS wForeignCapitalAmt,
	ISNULL(wMthInterestAmt, 0) AS wMthInterestAmt,
	ISNULL(wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt,
	ISNULL(wCashLoanAmt, 0) AS wCashLoanAmt,
	wCurDateTime,
	ISNULL(wRemark,'') AS wRemark,
	wStatus
	FROM eCreditTran;






GO
