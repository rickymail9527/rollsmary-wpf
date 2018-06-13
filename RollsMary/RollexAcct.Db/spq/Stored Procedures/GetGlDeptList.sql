CREATE PROCEDURE [spq].[GetGlDeptList]
-- Exec [spq].[GetGlDeptList] 
-- 會計 - >部門設定List
(
  @pSort AS VARCHAR(200)=''
)
AS
BEGIN
	SET NOCOUNT ON;
	IF ISNULL(@pSort,'')=''
	BEGIN
       SET @pSort = '|RowID|' 
    END ;
	SELECT g.RowID, g.wDeptCode, g.wDeptName,g.wDeptEName
		FROM [dbo].[GlDept]	AS g
		--ORDER BY g.wOrdering
	    ORDER BY 
		CASE WHEN CHARINDEX('|wDeptCode_DESC|',@pSort) = 1
		THEN wDeptCode
		END DESC,
		CASE WHEN CHARINDEX('|wDeptCode|',@pSort) = 1
		THEN wDeptCode
		END,
		CASE WHEN CHARINDEX('|wDeptName_DESC|',@pSort) = 1
		THEN wDeptName
		END DESC,
		CASE WHEN CHARINDEX('|wDeptName|',@pSort) = 1
		THEN wDeptName
		END,
		CASE WHEN CHARINDEX('|wDeptEName_DESC|',@pSort) = 1
		THEN wDeptEName
		END DESC,
		CASE WHEN CHARINDEX('|wDeptEName|',@pSort) = 1
		THEN wDeptEName
		END,--More than one
		CASE WHEN CHARINDEX('|wDeptCode_DESC|',@pSort) >1
		THEN wDeptCode
		END DESC,
		CASE WHEN CHARINDEX('|wDeptCode|',@pSort) > 1
		THEN wDeptCode
		END,
		CASE WHEN CHARINDEX('|wDeptName_DESC|',@pSort) > 1
		THEN wDeptName
		END DESC,
		CASE WHEN CHARINDEX('|wDeptName|',@pSort) > 1
		THEN wDeptName
		END,
		CASE WHEN CHARINDEX('|wDeptEName_DESC|',@pSort) > 1
		THEN wDeptEName
		END DESC,
		CASE WHEN CHARINDEX('|wDeptEName|',@pSort) > 1
		THEN wDeptEName
		END
END