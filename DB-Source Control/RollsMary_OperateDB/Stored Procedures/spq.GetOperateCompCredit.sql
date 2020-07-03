SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateCompCredit]
/*
版面:	營運公司保證金管理
Remark:  用於初始化數據		@LoadData   function
*/

(
	@pRowID				bigint,
	@pOperateCompRID	bigint,
	@pCompName			nvarchar(50),
	@pNoStatus			nvarchar(1),  -- 不等於

	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;
	SET @pSort		= ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize	= ISNULL(@pPageSize, 0);
	SET @pPageNum	= ISNULL(@pPageNum, 1);

	SET @pOperateCompRID = ISNULL(@pOperateCompRID, -1);
	SET @pRowID = ISNULL(@pRowID, -1);
	SET @pCompName = ISNULL(@pCompName, '');
	SET @pNoStatus = ISNULL(@pNoStatus, '');

	;WITH cteData AS(
	  Select c.RowID, c.wOperateCompRID, comp.wCName as wOperateCompCName, c.wPeriodCodeIn, c.wDate, c.wCurDateTime, c.wCredit, c.wCreditBal,
		c.wStatus, c.wCurrCode, c.wFxRate, c.wCreditHKD, c.wCreditBalHKD, c.wRemark, c.wUpdBy, c.wUpdDt
      From   eOperateCompCredit c
		INNER JOIN mOperateComp comp on comp.RowID = c.wOperateCompRID

	),tResult AS(
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wCurDateTime DESC)
			END AS wRowNum
		  ,[RowID]
		  ,[wOperateCompRID]
		  ,[wOperateCompCName]
		  ,[wPeriodCodeIn]
		  ,[wDate]
		  ,[wCurDateTime]
		  ,[wCredit]
		  ,[wCreditBal]
		  ,[wStatus]
		  ,[wCurrCode]
		  ,[wFxRate]
		  ,[wCreditHKD]
		  ,[wCreditBalHKD]
		  ,[wRemark]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  FROM cteData 
		  WHERE (@pOperateCompRID = [wOperateCompRID] OR @pOperateCompRID <= 0)
		  AND (@pCompName = '' OR wOperateCompCName LIKE '%' + @pCompName + '%')
		  AND (@pRowID = -1 OR @pRowID = RowID)
		  AND (@pNoStatus = '' OR @pNoStatus <> wStatus)
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
	FROM tResult,tCount
	--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum
	OFFSET (@pPageNum-1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
