SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetIOUBonusWorkListDtl]
(
	@pRollTranRID AS BIGINT
)
AS
BEGIN
SET NOCOUNT ON;

WITH cteRolling AS (
SELECT 
	wIOURefNo, SUM(rtdr.wRollRatio) AS wRollingWithoutCash
FROM
	eRollTranDtl rtd
INNER JOIN
	eRollTranDtlRatio rtdr ON rtd.RowId = rtdr.wReferRID
INNER JOIN
	eRollTran rt ON rt.wTranNo = rtd.wTranNo
WHERE
	rtd.wTranNo = @pROllTranRID
AND
	rtdr.wRollTypeCode != 'C'
AND
	ISNULL(rtd.wIOURefNo,'') != ''
AND 
	ISNULL(rt.wShowType,'') in ('','BX','E')
GROUP BY
	rtd.wIOURefNo
)

SELECT
	r.wRollingWithoutCash, iou.*
FROM
	cteRolling r
INNER JOIN
	vwIOUTran iou ON r.wIOURefNo = iou.wRefNo
WHERE
	RIGHT(iou.wTranType, 1) = 'O'
END



GO
