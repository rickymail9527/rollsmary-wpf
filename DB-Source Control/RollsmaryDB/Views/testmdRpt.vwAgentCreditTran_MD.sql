SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [testmdRpt].[vwAgentCreditTran_MD] AS 

SELECT crr.wAgentCodeIn,
wCurrCode,
wCreditAmt,
ISNULL(wCreditCapitalAmt, 0 ) AS wCreditCapitalAmt,
wCapitalAmt,
ISNULL(wForeignCapitalAmt, 0 ) AS wForeignCapitalAmt,
ISNULL(wMthInterestAmt, 0) AS wMthInterestAmt,
ISNULL(wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt,
ISNULL(wCashLoanAmt, 0) AS wCashLoanAmt,
wCurDateTime,
ISNULL(crr.wRemark,'') AS wRemark,
crr.wStatus
FROM eCreditTran crr
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = crr.wAgentCodeIn
WHERE ma.wLineGrp <> 'V'






GO
