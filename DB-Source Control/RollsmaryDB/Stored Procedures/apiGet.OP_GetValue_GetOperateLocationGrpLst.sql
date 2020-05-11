SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [apiGet].[OP_GetValue_GetOperateLocationGrpLst]
(
	/*
	版面:運營場地管理
	Remark: 用於查詢場地組別列表 		@Preload   function
	exec  [apiGet].[OP_GetValue_GetOperateLocationGrpLst] null, '','OPERATELOCATION','' ,'',1,20
	*/
	 
	@pRowID BIGINT ,
	@pTitle NVARCHAR (100),
	@pActive CHAR(1) ,
	@pType VARCHAR(15),
	@pSort			AS VARCHAR(20),
	@pPageNum		AS INT ,
	@pPageSize		AS INT 
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pRowID = ISNULL(@pRowID,0);
	SET @pTitle = ISNULL(@pTitle,'');
	SET @pActive = ISNULL(@pActive,'');
	SET @pSort		= ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize	= ISNULL(@pPageSize, 0);
	SET @pPageNum	= ISNULL(@pPageNum, 1);
  
	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;
		
	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @dFirstRow = (@pPageNum - 1) * @pPageSize + 1,
		   @dLastRow = @pPageNum * @pPageSize;

	;WITH cteOperateGameSite AS(
		SELECT
		 CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY lu.wUpdDt DESC)
			END AS wRowNum,
		lu.RowID, lu.wType, lu.wCode, lu.wSeqNo, lu.wTitle, lu.wDescr, lu.wActive, lu.wUpdBy, u.wCName AS wUpdByCName, lu.wUpdDt, lu.wUserLineGrp, wParentCode,
		0 AS wHaveStaff ,lu.wCanEdit,lu.wCanSelect
		--wHaveStaff = ISNULL(c.wHavePlaceStaff, 0)
		FROM
		mLookUp lu WITH (NOLOCK)
		LEFT JOIN dbo.mUsr AS u ON lu.wUpdBy = u.RowID
		WHERE
		wType = @pType
		AND ( lu.RowID = @pRowID OR ISNULL(@pRowID,0) = 0 )
		AND (lu.wTitle LIKE '%' + @pTitle + '%'  OR  ISNULL(@pTitle,'') = '')
		AND
		(lu.wActive = @pActive OR ISNULL(@pActive,'') = '')
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM cteOperateGameSite
	)
	SELECT RowID, wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy,wUpdByCName, wUpdDt, wUserLineGrp, wParentCode, wHaveStaff,wCanEdit,wCanSelect,tCount.wRecordCount
    FROM cteOperateGameSite,tCount
	WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum;
END






GO
