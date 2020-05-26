SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateLocationMapping](
	/*
	版面:運營場地管理
	Remark: 用於查詢場地組別列表 		@Preload   function

	exec  [spq].[GetOperateLocationMapping] ''
	*/
	
	@pLoacationGrpRid BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @pLoacationGrpRid IS NULL BEGIN
	 SET @pLoacationGrpRid = ''
	END
  

	SELECT RowID, wLocationGrpRid, wPlaceCode
    FROM mOperateLocationMapping
	WHERE wLocationGrpRid = @pLoacationGrpRid OR  @pLoacationGrpRid =''
	
END



GO
