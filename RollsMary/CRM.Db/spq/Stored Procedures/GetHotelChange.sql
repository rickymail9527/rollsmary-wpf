
CREATE PROCEDURE [spq].[GetHotelChange] @pRowID BIGINT
AS
  BEGIN
      SET NOCOUNT ON;

      IF @@TRANCOUNT = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

      SELECT hc_t.RowID,
             hc_t.wBookingRid,
             hc_t.wRoomBookingRid,
             hc_t.wAllotmentRid,
             hc_t.wAction,
             hc_t.wRequestDeptCd,
             hc_t.wRequestStaffRid,
             hc_t.wAsstBooker,
             hc_t.wAsstBookerPhone,
             hc_t.wOriStartDate,
             hc_t.wOriEndDate,
             hc_t.wNewStartDate,
             hc_t.wNewEndDate,
             hc_t.wDayOfStay,
             hc_t.wDebitDt,
             hc_t.wExpDt,
             hc_t.wVoucherNo,
             hc_t.wCashReceiptNo,
             hc_t.wCashTransferReceiptNo,
             hc_t.wUseMemeberCard,
             hc_t.wUseExtraAllotment,
             hc_t.wUseUpAllotment,
             hc_t.wGetKeyMethod,
             hc_t.wReGetKey,
             hc_t.wChangeCheckinPwd,
             hc_t.wCurrCode,
             hc_t.wPaymentMethod,
             hc_t.wRemark,
             hc_t.wCrtDt,
             hc_t.wCrtBy,
             hc_t.wUpdDt,
             hc_t.wUpdBy,
             hc_t.wOrderNo,
             hc_t.wReqCounterRid,
             hc_t.wAmountChange,
			 hc_t.wCostChange,
			 hc_t.wTotalAmount,
			 hc_t.wTotalCost,
             'N' AS RecordState,
			 hc_t.wDateChange
      FROM   dbo.eHotelChange hc_t
      WHERE  @pRowID = hc_t.RowID
  END;