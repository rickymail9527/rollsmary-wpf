SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



create VIEW [mdRpt].[vwAgentCreditTran_MD] AS 

SELECT wAgentCodeIn,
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
