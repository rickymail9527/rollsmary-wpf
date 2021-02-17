SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateCompCredit]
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

	;WITH cteAllOperateCompCredit AS (
	   SELECT eocc.RowID
		  ,eocc.wOperateCompRID
		  ,eocc.wPeriodCodeIn
		  ,eocc.wDate
		  ,eocc.wCurDateTime
		  ,eocc.wCredit
		  ,eocc.wCreditBal
		  ,eocc.wStatus
		  ,eocc.wCurrCode
		  ,eocc.wFxRate
		  ,eocc.wCreditHKD
		  ,eocc.wCreditBalHKD
		  ,eocc.wRemark
		  ,eocc.wUpdBy
		  ,eocc.wUpdDt FROM dbo.eOperateCompCredit AS eocc
	   --UNION ALL
	   --SELECT vocc.RowID
		  --,vocc.wOperateCompRID
		  --,vocc.wPeriodCodeIn
		  --,vocc.wDate
		  --,vocc.wCurDateTime
		  --,vocc.wCredit
		  --,vocc.wCreditBal
		  --,vocc.wStatus
		  --,vocc.wCurrCode
		  --,vocc.wFxRate
		  --,vocc.wCreditHKD
		  --,vocc.wCreditBalHKD
		  --,vocc.wRemark
		  --,vocc.wUpdBy
		  --,vocc.wUpdDt FROM arch.vwOperateCompCredit AS vocc
	),
	cteData AS(
	  Select c.RowID, c.wOperateCompRID, comp.wCName as wOperateCompCName, c.wPeriodCodeIn, c.wDate, c.wCurDateTime, c.wCredit, c.wCreditBal,
		c.wStatus, c.wCurrCode, c.wFxRate, c.wCreditHKD, c.wCreditBalHKD, c.wRemark, c.wUpdBy, upd.wCName as wUpdByCName, c.wUpdDt
      From   cteAllOperateCompCredit c
		INNER JOIN dbo.mOperateComp comp on comp.RowID = c.wOperateCompRID
		LEFT JOIN dbo.mUsr upd on upd.RowID = c.wUpdBy
	),tResult AS(
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY cteData.wCurDateTime DESC)
			END AS wRowNum
		  ,cteData.RowID
		  ,cteData.wOperateCompRID
		  ,cteData.wOperateCompCName
		  ,cteData.wPeriodCodeIn
		  ,cteData.wDate
		  ,cteData.wCurDateTime
		  ,cteData.wCredit
		  ,cteData.wCreditBal
		  ,cteData.wStatus
		  ,cteData.wCurrCode
		  ,cteData.wFxRate
		  ,cteData.wCreditHKD
		  ,cteData.wCreditBalHKD
		  ,cteData.wRemark
		  ,cteData.wUpdBy
		  ,cteData.wUpdByCName
		  ,cteData.wUpdDt
		  FROM cteData 
		  WHERE (@pOperateCompRID = cteData.wOperateCompRID OR @pOperateCompRID <= 0)
		  AND (@pCompName = '' OR cteData.wOperateCompCName LIKE '%' + @pCompName + '%')
		  AND (@pRowID = -1 OR @pRowID = cteData.RowID)
		  AND (@pNoStatus = '' OR @pNoStatus <> cteData.wStatus)
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, tCount.wRecordCount
	FROM tResult,tCount
	--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY tResult.wRowNum
	OFFSET (@pPageNum-1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
