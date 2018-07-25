SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpTran_Queue]
	@pRowId	BIGINT
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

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
			    eet.wExtUpdBy FROM dbo.eExpTran AS eet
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
			    vet.wExtUpdBy FROM arch.vwExpTran AS vet
     )
	SELECT et.RowID
      ,et.wCompNo
      ,et.wCageCodeIn
      ,et.wTranNo
      ,et.wDate
      ,et.wCurDateTime
      ,et.wShift
      ,et.wAgentCodeIn
      ,et.wCardCodeIn
      ,et.wCustName
      ,et.wShopName
      ,et.wExpTypeCode
      ,et.wExpTargetCode
      ,et.wExpCode
      ,et.wExpSubCode1
      ,et.wCurCode
      ,et.wRoomNo
      ,et.wRoomCfmCode
      ,et.wRoomBookDt
      ,et.wRoomCheckInDt
      ,et.wRoomDeptDt
      ,et.wNight
      ,et.wUnit
      ,et.wPrice
      ,et.wRoomExpAmt
      ,et.wAmount
      ,et.wExpLocation
      ,et.wVoucherNo
      ,et.wVoucherDt
      ,et.wRemark
      ,et.wPeriodCodeIn
      ,et.wExpType
      ,et.wExpGroup
      ,et.wDeductType
      ,et.wPrtPage
      ,et.wPrtRow
      ,et.wTotSetAmt
      ,et.wUpdBy
      ,et.wUpdDt
      ,et.wRefRid
      ,et.wReferId
      ,et.wExpSite
      ,et.wReferUpdBy
      ,et.wEliteCodeIn
      ,et.wSettleInstantTranNo
      ,et.wIsAdj
      ,et.wForeignTranRefNo
      ,et.wFxRateHKD
      ,et.wFxRateRMB
      ,et.wExpDesc
      ,et.wExtUpdBy
  FROM cteAllExpTran et
  WHERE et.RowID = @pRowId
  COMMIT;
END
GO
