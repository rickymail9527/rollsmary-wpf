SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPrintoutAlignLst]
/*
	版面： 列印
	 exec [spq].[GetPrintoutAlignLst] -1,'SUNCITY',10, null, 'PrintPreviewMarker'
*/
	@pRowID			BIGINT,
	@pCompGroupID	VARCHAR(30),
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pLineGrp		NVARCHAR(10),
	@pTableName		NVARCHAR(50)
AS
BEGIN
	SET @pRowID = ISNULL(@pRowID, -1);
	SET @pCompGroupID = ISNULL(@pCompGroupID, '');
	SET @pCompNo = ISNULL(@pCompNo, -1);
	SET @pLineGrp = ISNULL(@pLineGrp, '');
	SET @pTableName = ISNULL(@pTableName, '');
	;WITH tDefualtPos AS(	-- 取出 所有指定@pTableName的默認坐標
		SELECT RowID, wCompGroupID, wCompNo, wCageCodeIn, wLineGrp, wTableName, wFieldName, wLeft   --加上 PARTITION BY wCompNo,wLineGrp,wTableName,wFieldName(Fix 有幾個FILED 無論SET 了幾次都是SHOW DEFAULT  Update by simon  @2017-1-4 )
		, wTop, wIsHeader, wWidth, wHeight, wFontSize, wConverter, wConverterParam, wStringFormat ,wRowNum = ROW_NUMBER() OVER(PARTITION BY wCompNo,wLineGrp,wTableName,wFieldName ORDER BY wTableName,wFieldName,RowID)--加wRowNum 爲了區分新系統中會有重複wFieldName的情況
		FROM mPrintoutAlign
		WHERE (@pRowID = -1 OR @pRowID = RowID)
		--特別處理, 全部場統一用-1
		AND (-1 = wCompNo)
		AND (@pLineGrp = '' OR @pLineGrp = wLineGrp)
		AND (@pTableName = wTableName)
	), tCompPos AS (	-- 取出所有@pTableName的設定坐標
		SELECT RowID, wCompGroupID, wCompNo, wCageCodeIn, wLineGrp, wTableName, wFieldName, wLeft
		, wTop, wIsHeader, wWidth, wHeight, wFontSize, wConverter, wConverterParam, wStringFormat ,wRowNum = ROW_NUMBER() OVER(PARTITION BY wCompNo,wLineGrp,wTableName,wFieldName ORDER BY wTableName,wFieldName,RowID)--加wRowNum 爲了區分新系統中會有重複wFieldName的情況
		FROM mPrintoutAlign
		WHERE (@pRowID = -1 OR @pRowID = RowID)
		AND (@pCompNo = wCompNo)
		AND (@pCageCodeIn = wCageCodeIn)
		AND (@pLineGrp = '' OR @pLineGrp = wLineGrp)
		AND (@pTableName = wTableName)
	)
	/****
	 * 如果不存在设定的坐标的话，使用默认的坐标来显示元素
	 * 如果不存在设定的坐标，把RowID设置为-1， 保存坐标的时候会以新增的方式来保存
	 * 保存坐标的sp查看：[spa].[SetPrintoutAlignLst]
	 */
	SELECT ISNULL(c.RowID, -1)	AS RowID
			, ISNULL(c.wCompGroupID, d.wCompGroupID) AS wCompGroupID
			, ISNULL(c.wCompNo, d.wCompNo) AS wCompNo
			, ISNULL(c.wCageCodeIn, d.wCageCodeIn) AS wCageCodeIn
			, ISNULL(c.wLineGrp, d.wLineGrp) AS wLineGrp
			, ISNULL(c.wTableName, d.wTableName) AS wTableName
			, ISNULL(c.wFieldName, d.wFieldName) AS wFieldName
			, ISNULL(c.wLeft, d.wLeft) AS wLeft
			, ISNULL(c.wTop, d.wTop) AS wTop
			, ISNULL(c.wIsHeader, d.wIsHeader) AS wIsHeader
			, ISNULL(c.wWidth, d.wWidth) AS wWidth
			, ISNULL(c.wHeight, d.wHeight) AS wHeight
			, ISNULL(c.wFontSize, d.wFontSize) AS wFontSize
			, ISNULL(c.wConverter, d.wConverter) AS wConverter
			, ISNULL(c.wConverterParam, d.wConverterParam) AS wConverterParam
			, ISNULL(c.wStringFormat, d.wStringFormat) AS wStringFormat
		FROM tDefualtPos d LEFT JOIN tCompPos c ON d.wTableName = c.wTableName AND d.wFieldName = c.wFieldName AND d.wRowNum = c.wRowNum;
END
GO
