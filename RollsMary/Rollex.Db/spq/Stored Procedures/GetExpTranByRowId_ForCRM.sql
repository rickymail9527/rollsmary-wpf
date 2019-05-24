CREATE PROCEDURE [spq].[GetExpTranByRowId_ForCRM]
(	
	--exec [spq].[GetExpTranByRowId_ForCRM]
	@pRowId		AS bigint,
	@pReferId	AS VARCHAR(40)
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, e.wShopName, e.wExpTypeCode, e.wExpTargetCode
		,e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt, e.wRoomCheckInDt, e.wRoomDeptDt, e.wNight, e.wUnit, e.wPrice, e.wRoomExpAmt, e.wAmount
		,e.wExpLocation, e.wVoucherNo, e.wVoucherDt, e.wRemark, e.wPeriodCodeIn, e.wExpType, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, e.wTotSetAmt, e.wUpdBy, e.wUpdDt
		,e.wRefRid, e.wReferId, e.wExpSite, e.wReferUpdBy, e.wEliteCodeIn, e.wSettleInstantTranNo, e.wIsAdj, e.wForeignTranRefNo, e.wFxRateHKD, e.wFxRateRMB, e.wExpDesc, e.wExtUpdBy
		,c.wLocationGrp, [dbo].[fnIsMonthEndExist](e.wAgentCodeIn, e.wPeriodCodeIn, c.wLocationGrp) AS wIsMonthEndExist
		,wInvoiceDateTime_CRM, wAmountActual_CRM, wCardNo_CRM
		FROM dbo.eExpTran AS e 
			 INNER JOIN dbo.mCompany AS c ON e.wCompNo = e.wCompNo
		WHERE (e.RowId = @pRowId OR e.wReferId = @pReferId) AND e.wExpGroup = 'CRM';
END