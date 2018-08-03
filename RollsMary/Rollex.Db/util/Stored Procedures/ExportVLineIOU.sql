CREATE PROCEDURE [util].[ExportVLineIOU]
AS
BEGIN

SELECT
  apiName = 'ImportIOU',
  cageno = wCompNo,
  date = wDate,
  shift = wShift,
  yearMth = dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N','N'),
  agent = wAgentCode,
  curDatetime = wCurDatetime,
  amount = wAmount,
  customer = wborrower, 
  remark = wRemark,
  acsid = rowid,
  refNo = wRefNo,
  type = LEFT(wTranType, LEN(wTranType) -1) ,
  rate = wPenaltyRate,
  day = wCreditDay,
  inOut = CASE WHEN RIGHT(wTranType, 1) ='O' THEN 1 ELSE 0 END
FROM
  vwIOUTran iou
WHERE
  wLineGrp = 'V'
ORDER BY
  wCurDateTime

END