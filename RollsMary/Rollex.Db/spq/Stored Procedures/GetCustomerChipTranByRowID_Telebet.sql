
CREATE PROCEDURE [spq].[GetCustomerChipTranByRowID_Telebet] @pRowID BIGINT
AS
SET NOCOUNT ON;

SELECT ecct.RowID,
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
FROM dbo.eCustomerChipTran ecct
WHERE RowID = @pRowID
		

RETURN 0