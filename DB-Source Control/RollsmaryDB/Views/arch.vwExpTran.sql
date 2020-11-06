SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [arch].[vwExpTran]
AS
SELECT
    eet.RowID,
    eet.wCompNo,
    eet.wCageCodeIn,
    eet.wTranNo,
    eet.wDate,
    eet.wCurDateTime,
    eet.wShift,
    eet.wAgentCodeIn,
	eet.wAgentCodeIn_Auth,
    eet.wCardCodeIn,
    eet.wCustName,
    eet.wRequestAgentCodeIn,
    eet.wShopName,
    eet.wExpTypeCode,
    eet.wExpTargetCode,
    eet.wExpCode,
    eet.wExpSubCode1,
    eet.wCurCode,
    eet.wRoomNo,
    eet.wRoomCfmCode,
    eet.wRoomBookDt,
    eet.wRoomCheckInDt,
    eet.wRoomDeptDt,
    eet.wNight,
    eet.wUnit,
    eet.wPrice,
    eet.wRoomExpAmt,
    eet.wAmount,
    eet.wExpLocation,
    eet.wVoucherNo,
    eet.wVoucherDt,
    eet.wRemark,
    eet.wPeriodCodeIn,
    eet.wExpType,
    eet.wExpGroup,
    eet.wDeductType,
    eet.wPrtPage,
    eet.wPrtRow,
    eet.wTotSetAmt,
    eet.wUpdBy,
    eet.wUpdDt,
    eet.wRefRid,
    eet.wReferId,
    eet.wExpSite,
    eet.wReferUpdBy,
    eet.wEliteCodeIn,
    eet.wSettleInstantTranNo,
    eet.wIsAdj,
    eet.wForeignTranRefNo,
    eet.wFxRateHKD,
    eet.wFxRateRMB,
    eet.wExpDesc,
    eet.wExtUpdBy,
    eet.wInvoiceDateTime_CRM,
    eet.wAmountActual_CRM,
    eet.wCardNo_CRM,
    eet.wAuthorizer_CRM,
    eet.wExpCategory,
    eet.wGuid,
    eet.wIsDeposit,
    eet.wIsDepositDone,
    eet.wProductCategory,
    eet.wProductDetail,
	eet.wIsDepositExposed,
	eet.wBookingActionRid,
	eet.wBookingRid,
	eet.wBookingStatus
FROM [RollsMary].[dbo].eExpTran AS eet
WHERE 1 = 0;








GO
