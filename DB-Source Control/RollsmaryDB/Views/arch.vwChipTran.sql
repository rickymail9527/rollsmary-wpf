SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwChipTran]
AS
SELECT
    ect.RowID,
    ect.wCompNo,
    ect.wCageCodeIn,
    ect.wDate,
    ect.wCurDateTime,
    ect.wShift,
    ect.wOrgDate,
    ect.wCounter,
    ect.wTranType,
    ect.wAgentCodeIn,
    ect.wDepositor,
    ect.wRefNo,
    ect.wChipCode,
    ect.wCashChip,
    ect.wNNChip,
    ect.wCashChip_ToNew,
    ect.wNNChip_ToNew,
    ect.wStoreType,
    ect.wType,
    ect.wSysRemark,
    ect.wRemark,
    ect.wStatus,
    ect.wLastSettleDate,
    ect.wTotSetAmt_Cash,
    ect.wTotSetAmt_NN,
    ect.wPeriodCodeIn,
    ect.wPrtPage,
    ect.wPrtRow,
    ect.wLinkRefNo,
    ect.wGuid,
    ect.wUpdBy,
    ect.wUpdDt,
    ect.wGrpTotAmt_Cash,
    ect.wIsInternal,
    ect.wIsInterest,
    ect.wInterestYearMth,
    ect.wAuthBy,
    ect.wIOURefNo,
    ect.wGuidType,
    ect.wCustomerRid,
    ect.wSettleInstantTranNo,
    ect.wCurrCode,
    ect.wFxRate,
    ect.wMonthlyRowID,
    ect.wToken,
    ect.wIsTransfer,
    ect.wLocGrpTotAmt_Cash,
    ect.wTotAmt_Store,
    ect.wGrpTotAmt_Store,
    ect.wLocTotAmt_Store,
    ect.wTotAmt_Win,
    ect.wGrpTotAmt_Win,
    ect.wLocTotAmt_Win,
    ect.wLineGrp
FROM [RollsMary].[dbo].eChipTran AS ect
WHERE 1 = 0;








GO
