SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[CRM_vwExpenseTran]
AS
SELECT 
	TOP 10000
  	et.RowID, et.wCompNo, et.wCageCodeIn, et.wTranNo, et.wDate, et.wCurDateTime, et.wShift, et.wCardCodeIn, et.wCustName, et.wShopName, et.wExpTypeCode, et.wExpTargetCode, et.wExpCode, et.wExpSubCode1, et.wCurCode, et.wRoomNo, et.wRoomCfmCode, et.wRoomBookDt, et.wRoomCheckInDt, et.wRoomDeptDt, et.wNight, et.wUnit, et.wPrice, et.wRoomExpAmt, et.wAmount, et.wExpLocation, et.wVoucherNo, et.wVoucherDt, et.wRemark, et.wPeriodCodeIn, et.wExpType, et.wExpGroup, et.wDeductType, et.wTotSetAmt, et.wUpdDt,
    a.wAgentCode
FROM
	eExpTran et
LEFT JOIN
	mAgent a ON et.wAgentCodeIn = a.wAgentCodeIn AND a.wAgentCode LIKE 'B%'




GO
