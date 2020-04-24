SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpTranByRowId_ForCRM]
(	
	--exec [spq].[GetExpTranByRowId_ForCRM]
	@pRowId		AS bigint,
	@pReferId	AS VARCHAR(40)
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllExpTran AS (
		  SELECT eet.RowID,
			    eet.wCompNo,
			    eet.wCageCodeIn,
			    eet.wTranNo,
			    eet.wDate,
			    eet.wCurDateTime,
			    eet.wShift,
			    eet.wAgentCodeIn,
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
			    eet.wCardNo_CRM FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.RowID,
			    vet.wCompNo,
			    vet.wCageCodeIn,
			    vet.wTranNo,
			    vet.wDate,
			    vet.wCurDateTime,
			    vet.wShift,
			    vet.wAgentCodeIn,
			    vet.wCardCodeIn,
			    vet.wCustName,
			    vet.wRequestAgentCodeIn,
			    vet.wShopName,
			    vet.wExpTypeCode,
			    vet.wExpTargetCode,
			    vet.wExpCode,
			    vet.wExpSubCode1,
			    vet.wCurCode,
			    vet.wRoomNo,
			    vet.wRoomCfmCode,
			    vet.wRoomBookDt,
			    vet.wRoomCheckInDt,
			    vet.wRoomDeptDt,
			    vet.wNight,
			    vet.wUnit,
			    vet.wPrice,
			    vet.wRoomExpAmt,
			    vet.wAmount,
			    vet.wExpLocation,
			    vet.wVoucherNo,
			    vet.wVoucherDt,
			    vet.wRemark,
			    vet.wPeriodCodeIn,
			    vet.wExpType,
			    vet.wExpGroup,
			    vet.wDeductType,
			    vet.wPrtPage,
			    vet.wPrtRow,
			    vet.wTotSetAmt,
			    vet.wUpdBy,
			    vet.wUpdDt,
			    vet.wRefRid,
			    vet.wReferId,
			    vet.wExpSite,
			    vet.wReferUpdBy,
			    vet.wEliteCodeIn,
			    vet.wSettleInstantTranNo,
			    vet.wIsAdj,
			    vet.wForeignTranRefNo,
			    vet.wFxRateHKD,
			    vet.wFxRateRMB,
			    vet.wExpDesc,
			    vet.wExtUpdBy,
			    vet.wInvoiceDateTime_CRM,
			    vet.wAmountActual_CRM,
			    vet.wCardNo_CRM FROM arch.vwExpTran AS vet
	)
	SELECT e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, e.wShopName, e.wExpTypeCode, e.wExpTargetCode
		,e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt, e.wRoomCheckInDt, e.wRoomDeptDt, e.wNight, e.wUnit, e.wPrice, e.wRoomExpAmt, e.wAmount
		,e.wExpLocation, e.wVoucherNo, e.wVoucherDt, e.wRemark, e.wPeriodCodeIn, e.wExpType, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, e.wTotSetAmt, e.wUpdBy, e.wUpdDt
		,e.wRefRid, e.wReferId, e.wExpSite, e.wReferUpdBy, e.wEliteCodeIn, e.wSettleInstantTranNo, e.wIsAdj, e.wForeignTranRefNo, e.wFxRateHKD, e.wFxRateRMB, e.wExpDesc, e.wExtUpdBy
		,c.wLocationGrp, dbo.fnIsMonthEndExist(e.wAgentCodeIn, e.wPeriodCodeIn, c.wLocationGrp) AS wIsMonthEndExist
		,e.wInvoiceDateTime_CRM, e.wAmountActual_CRM, e.wCardNo_CRM
		FROM cteAllExpTran AS e 
			 INNER JOIN dbo.mCompany AS c ON e.wCompNo = e.wCompNo
		WHERE (e.RowID = @pRowId OR e.wReferId = @pReferId) AND e.wExpGroup = 'CRM';
END
GO
