SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzAnyTranInShift]
(
    @pDate AS		DATETIME,
    @pShift AS		INT
)
AS
BEGIN
SET NOCOUNT ON

SELECT
	c.wCompNo, c.wCName,
    iou.wDate, iou.wShift,
    wIOUCnt, wRollTranCnt, wRollTranDtlCnt, wChipTranCnt, wExpCnt
FROM
	mCompany c
LEFT JOIN
	(SELECT wCompNo, wDate, wShift, COUNT(*) AS wIOUCnt FROM eIOUTran WHERE wDate=@pDate AND wShift=@pShift GROUP BY wCompNo, wDate, wShift) AS iou ON c.wCompNo = iou.wCompNo
LEFT JOIN 
	(SELECT wCompNo, wDate, wShift, COUNT(*) AS wRollTranCnt 
	FROM (SELECT wCompNo, wDate, wShift FROM eRollTran WHERE wDate=@pDate AND wShift=@pShift UNION SELECT wCompNo, wDate, wShift from arch.vwRollTran AS vrt WHERE wDate=@pDate AND wShift=@pShift) r
	GROUP BY wCompNo, wDate, wShift) AS rt ON c.wCompNo = rt.wCompNo
LEFT JOIN
	(SELECT wCompNo, wDate, wShift, COUNT(*) AS wRollTranDtlCnt FROM eROllTranDtl WHERE wDate=@pDate AND wShift=@pShift GROUP BY wCompNo, wDate, wShift) AS rtd ON c.wCompNo = rtd.wCompNo
LEFT JOIN
	(SELECT wCompNo, wDate, wShift, COUNT(*) AS wChipTranCnt FROM eChipTran WHERE wDate=@pDate AND wShift=@pShift GROUP BY wCompNo, wDate, wShift) AS ct ON c.wCompNo = ct.wCompNo
LEFT JOIN
	(SELECT wCompNo, wDate, wShift, COUNT(*) AS wExpCnt FROM eExpTran WHERE wDate=@pDate AND wShift=@pShift GROUP BY wCompNo, wDate, wShift) AS et ON c.wCompNo = et.wCompNo
WHERE
	c.wStatus='A'
END



GO
