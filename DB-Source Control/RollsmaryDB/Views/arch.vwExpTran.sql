SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwExpTran]
AS
SELECT        RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wAgentCodeIn, wAgentCodeIn_Auth, wCardCodeIn, wCustName, wRequestAgentCodeIn, wShopName, wExpTypeCode, wExpTargetCode, wExpCode, 
                         wExpSubCode1, wCurCode, wRoomNo, wRoomCfmCode, wRoomBookDt, wRoomCheckInDt, wRoomDeptDt, wNight, wUnit, wPrice, wRoomExpAmt, wAmount, wExpLocation, wVoucherNo, wVoucherDt, wRemark, wPeriodCodeIn, 
                         wExpType, wExpGroup, wDeductType, wPrtPage, wPrtRow, wTotSetAmt, wUpdBy, wUpdDt, wRefRid, wReferId, wExpSite, wReferUpdBy, wEliteCodeIn, wSettleInstantTranNo, wIsAdj, wForeignTranRefNo, wFxRateHKD, 
                         wFxRateRMB, wExpDesc, wExtUpdBy, wInvoiceDateTime_CRM, wAmountActual_CRM, wCardNo_CRM, wAuthorizer_CRM, wExpCategory, wGuid, wIsDeposit, wIsDepositDone, wProductCategory, wProductDetail, 
                         wIsDepositExposed, wBookingActionRid, wBookingRid, wBookingStatus
FROM            dbo.eExpTran AS eet
WHERE        (1 = 0)
GO
