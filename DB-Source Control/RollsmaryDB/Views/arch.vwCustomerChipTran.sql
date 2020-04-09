SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwCustomerChipTran]
AS
SELECT
    ecct.RowID,
    ecct.wCompNo,
    ecct.wCageCodeIn,
    ecct.wDate,
    ecct.wCurDateTime,
    ecct.wShift,
    ecct.wOrgDate,
    ecct.wCounter,
    ecct.wTranType,
    ecct.wAgentCodeIn,
    ecct.wRefNo,
    ecct.wChipCode,
    ecct.wCashChip,
    ecct.wNNChip,
    ecct.wCashChip_ToNew,
    ecct.wNNChip_ToNew,
    ecct.wStoreType,
    ecct.wType,
    ecct.wRemark,
    ecct.wStatus,
    ecct.wLastSettleDate,
    ecct.wTotSetAmt_Cash,
    ecct.wTotSetAmt_NN,
    ecct.wPeriodCodeIn,
    ecct.wPrtPage,
    ecct.wPrtRow,
    ecct.wLinkRefNo,
    ecct.wGuid,
    ecct.wUpdBy,
    ecct.wUpdDt,
    ecct.wGrpTotAmt_Cash,
    ecct.wIsInternal,
    ecct.wIsInterest,
    ecct.wInterestYearMth,
    ecct.wAuthBy,
    ecct.wIOURefNo,
    ecct.wGuidType,
    ecct.wCustomerRid,
    ecct.wSettleInstantTranNo,
    ecct.wCurrCode,
    ecct.wFxRate,
    ecct.wMonthlyRowID,
    ecct.wToken,
    ecct.wIsTransfer
FROM [RollsMary].[dbo].eCustomerChipTran AS ecct
WHERE 1 = 0;









GO
