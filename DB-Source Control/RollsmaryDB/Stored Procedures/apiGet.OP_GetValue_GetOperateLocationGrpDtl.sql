SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetValue_GetOperateLocationGrpDtl](
	/*
	版面:運營場地管理
	Remark: 用於查詢場地列表 		@GetOperateLoacationGrpDtl   function
	exec   [apiGet].[OP_GetValue_GetOperateLocationGrpDtl]'<DataSet><Record RowID="1" wLoacationGrpRid = "1" wPlaceCode="10" /><Record RowID="1" wLoacationGrpRid = "1" wPlaceCode="60" /></DataSet>','',1,20
	*/
	
	@pXML  XML ,
	@pSort			AS VARCHAR(20),
	@pPageNum		AS INT ,
	@pPageSize		AS INT 
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pSort		= ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize	= ISNULL(@pPageSize, 0);
	SET @pPageNum	= ISNULL(@pPageNum, 1);

	DECLARE @sDocHandle	INT

	DECLARE @sOperateLocationMappingLst TABLE (
		RowID	BIGINT,
		wLoacationGrpRid	BIGINT,
		wPlaceCode	VARCHAR(30)
	)
  
  	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO @sOperateLocationMappingLst( RowID,	wLoacationGrpRid,	wPlaceCode)
	SELECT
	   RowID,	wLoacationGrpRid,	wPlaceCode
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID	BIGINT,
		wLoacationGrpRid	BIGINT,
		wPlaceCode	VARCHAR(30)
	)

	;WITH cteOperateGameSite AS(
		SELECT
		CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY lu.wUpdDt DESC)
			END AS wRowNum,
		lu.RowID, lu.wType, lu.wCode, lu.wSeqNo, lu.wTitle, lu.wDescr, lu.wActive, lu.wUpdBy,u.wCName AS wUpdByCName, lu.wUpdDt, lu.wUserLineGrp, wParentCode,
		0 AS wHaveStaff ,olm.RowID AS  wLocationMappingRowId
		--wHaveStaff = ISNULL(c.wHavePlaceStaff, 0)
		FROM
		mLookUp lu WITH (NOLOCK) 
		INNER JOIN  @sOperateLocationMappingLst AS olm ON lu.wCode = olm.wPlaceCode
		LEFT JOIN dbo.mUsr AS u ON lu.wUpdBy = u.RowID
		WHERE
		wType = 'OPERATESITE' 
		--AND (lu.wTitle = @pTitle OR  isnull(@pTitle,'') = '')
		AND
		lu.wActive = 'Y'
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM cteOperateGameSite
	)
	SELECT RowID, wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy,wUpdByCName, wUpdDt, wUserLineGrp, wParentCode, wHaveStaff,wLocationMappingRowId,tCount.wRecordCount
    FROM cteOperateGameSite,tCount
	ORDER BY wRowNum
	OFFSET (@pPageNum-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END




GO
