SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



Create VIEW [test].[vwCreditTran]
AS
SELECT 
RowID
,wCompNo
,wCageCodeIn
,wCurDateTime
,wAgentCodeIn
,wType
,wCreditDay
,wCreditAmt
,wCapitalAmt
,wMthInterestAmt
,wPercent
,wGuarantorCodeIn
,wCreateDate
,wRemark
,wUpdBy
,wUpdDt
,wCreditCapitalAmt
,wStatus
,wURemark
,wMasterCasinoCreditAmt
,wCashLoanAmt
,wCreditAmtYellow
,wCreditAmtForeign
,wCreditYellow_Type
,wCreditForeign_Type
,wCreditAmtDiff
,wCapitalAmtDiff
,wMthInterestAmtDiff
,wCreditCapitalAmtDiff
,wMasterCasinoCreditAmtDiff
,wCashLoanAmtDiff
,wCreditAmtYellowDiff
,wCreditAmtForeignDiff
,wURemarkDiff
,wCreditYellow_TypeDiff
,wCreditForeign_TypeDiff
,wIOUContractNo
,wAuthBy
,wLocationGrp
,wCurrCode
,wExpiryDateTime
,wForeignCapitalAmt
,wForeignCapitalAmtDiff
,wFxRate
,wShareDate
,wCreditExpiryDate
,wExtGrpCreditAmt
,wExtGrpCreditAmtDiff
FROM eCreditTran





GO
