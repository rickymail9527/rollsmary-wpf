SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[ExportVLineIOU]
AS
BEGIN

	SELECT
	  apiName = 'ImportIOU',
	  cageno = iou.wCompNo,
	  date = iou.wDate,
	  shift = iou.wShift,
	  yearMth = ISNULL(sp.wYear + sp.wMonth,''), -- dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N','N'),
	  agent = iou.wAgentCode,
	  curDatetime = iou.wCurDatetime,
	  amount = iou.wAmount,
	  customer = iou.wborrower, 
	  remark = iou.wRemark,
	  acsid = iou.rowid,
	  refNo = iou.wRefNo,
	  type = LEFT(iou.wTranType, LEN(wTranType) -1) ,
	  rate = iou.wPenaltyRate,
	  day = iou.wCreditDay,
	  inOut = CASE WHEN RIGHT(iou.wTranType, 1) ='O' THEN 1 ELSE 0 END
	FROM
	  vwIOUTran iou
	LEFT JOIN dbo.mSettlePeriod sp ON iou.wPeriodCodeIn = sp.wPeriodCodeIn
	WHERE
	  wLineGrp = 'V'
	ORDER BY
	  wCurDateTime

END


GO
