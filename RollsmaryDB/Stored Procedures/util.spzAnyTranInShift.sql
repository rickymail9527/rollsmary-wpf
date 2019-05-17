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

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

	;WITH cteAllIOUTran AS (
		SELECT wCompNo, wDate, wShift FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT wCompNo, wDate, wShift FROM arch.vwIOUTran AS vit
	),
	cteAllRollTran AS (
		SELECT wCompNo, wDate, wShift FROM dbo.eRollTran AS eit
		UNION ALL
		SELECT wCompNo, wDate, wShift FROM arch.vwRollTran AS vit WHERE @sUseArch = 'Y'
	),
	cteAllRollTranDtl AS (
		SELECT wCompNo, wDate, wShift FROM dbo.eRollTranDtl AS eit
		UNION ALL
		SELECT wCompNo, wDate, wShift FROM arch.vwRollTranDtl AS vit WHERE @sUseArch = 'Y'
	),
	cteAllChipTran AS (
		SELECT wCompNo, wDate, wShift FROM dbo.eChipTran AS eit
		UNION ALL
		SELECT wCompNo, wDate, wShift FROM arch.vwChipTran AS vit WHERE @sUseArch = 'Y'
	),
	cteAlleExpTran AS (
		SELECT wCompNo, wDate, wShift FROM dbo.eExpTran AS eit
		UNION ALL
		SELECT wCompNo, wDate, wShift FROM arch.vwExpTran AS vit WHERE @sUseArch = 'Y'
	)
	SELECT
		c.wCompNo, c.wCName,
		iou.wDate, iou.wShift,
		iou.wIOUCnt, rt.wRollTranCnt, rtd.wRollTranDtlCnt, ct.wChipTranCnt, et.wExpCnt
	FROM
		dbo.mCompany c
	LEFT JOIN
		(SELECT wCompNo, wDate, wShift, COUNT(*) AS wIOUCnt FROM cteAllIOUTran WHERE wDate=@pDate AND wShift=@pShift GROUP BY wCompNo, wDate, wShift) AS iou ON c.wCompNo = iou.wCompNo
	LEFT JOIN 
		(SELECT r.wCompNo, r.wDate, r.wShift, COUNT(*) AS wRollTranCnt 
		FROM (SELECT wCompNo, wDate, wShift FROM cteAllRollTran WHERE wDate=@pDate AND wShift=@pShift UNION SELECT vrt.wCompNo, vrt.wDate, vrt.wShift from arch.vwRollTran AS vrt WHERE vrt.wDate=@pDate AND vrt.wShift=@pShift) r
		GROUP BY r.wCompNo, r.wDate, r.wShift) AS rt ON c.wCompNo = rt.wCompNo
	LEFT JOIN
		(SELECT wCompNo, wDate, wShift, COUNT(*) AS wRollTranDtlCnt FROM cteAllRollTranDtl WHERE wDate=@pDate AND wShift=@pShift GROUP BY wCompNo, wDate, wShift) AS rtd ON c.wCompNo = rtd.wCompNo
	LEFT JOIN
		(SELECT wCompNo, wDate, wShift, COUNT(*) AS wChipTranCnt FROM cteAllChipTran WHERE wDate=@pDate AND wShift=@pShift GROUP BY wCompNo, wDate, wShift) AS ct ON c.wCompNo = ct.wCompNo
	LEFT JOIN
		(SELECT wCompNo, wDate, wShift, COUNT(*) AS wExpCnt FROM cteAlleExpTran WHERE wDate=@pDate AND wShift=@pShift GROUP BY wCompNo, wDate, wShift) AS et ON c.wCompNo = et.wCompNo
	WHERE
		c.wStatus='A'
END




GO
