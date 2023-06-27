SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwCreditTran]
AS
SELECT
    ect.RowID,
    ect.wCompNo,
    ect.wCageCodeIn,
    ect.wCurDateTime,
    ect.wAgentCodeIn,
    ect.wType,
    ect.wCreditDay,
    ect.wCreditAmt,
    ect.wCapitalAmt,
    ect.wMthInterestAmt,
    ect.wPercent,
    ect.wGuarantorCodeIn,
    ect.wCreateDate,
    ect.wRemark,
    ect.wUpdBy,
    ect.wUpdDt,
    ect.wCreditCapitalAmt,
    ect.wStatus,
    ect.wURemark,
    ect.wMasterCasinoCreditAmt,
    ect.wCashLoanAmt,
    ect.wCreditAmtYellow,
    ect.wCreditAmtForeign,
    ect.wCreditYellow_Type,
    ect.wCreditForeign_Type,
    ect.wCreditAmtDiff,
    ect.wCapitalAmtDiff,
    ect.wMthInterestAmtDiff,
    ect.wCreditCapitalAmtDiff,
    ect.wMasterCasinoCreditAmtDiff,
    ect.wCashLoanAmtDiff,
    ect.wCreditAmtYellowDiff,
    ect.wCreditAmtForeignDiff,
    ect.wURemarkDiff,
    ect.wCreditYellow_TypeDiff,
    ect.wCreditForeign_TypeDiff,
    ect.wIOUContractNo,
    ect.wAuthBy,
    ect.wLocationGrp,
    ect.wCurrCode,
    ect.wExpiryDateTime,
    ect.wForeignCapitalAmt,
    ect.wForeignCapitalAmtDiff,
    ect.wFxRate,
    ect.wShareDate,
    ect.wCreditExpiryDate,
    ect.wExtGrpCreditAmt,
    ect.wExtGrpCreditAmtDiff,
    ect.wCentralCreditUpdBy,
    ect.wCentralCreditUpdDt,
	ect.wCreditPresetAmt,
	ect.wPokerCreditAmt, 
	ect.wPokerCreditAmtDiff,
	ect.wPokerPropsCreditAmt,
	ect.wPokerProsCreditAmtDiff,
	ect.wPokerPropsUnlimit

FROM [RollsMary].[dbo].eCreditTran AS ect
WHERE 1 = 0;











GO
