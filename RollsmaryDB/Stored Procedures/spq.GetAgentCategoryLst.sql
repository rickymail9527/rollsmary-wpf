SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetAgentCategoryLst] (
	@pType VARCHAR(30),
	@pYearMth VARCHAR(6),
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20

	/*
		版面: 代理類別管理
	*/
	/*
		exec [spq].[GetAgentCategoryLst] '', '', 1, 20
	*/
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAgentCategoryLst AS (
		SELECT mac.RowID,
			mac.wType,
			mac.wValue,
			mac.wYearMth,
			CASE WHEN (ma.wAgentCode_Display IS NULL) THEN mac.wValue ELSE ma.wAgentCode_Display END AS wValue_Display,
			mac.wUpdBy,
			mac.wUpdDt,
			mu.wCName AS wUpdByCName,
			mac.wRemark
		FROM dbo.mAgentCategory mac
		LEFT JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mac.wValue
		LEFT JOIN dbo.mUsr mu
			ON mu.RowID = mac.wUpdBy
		WHERE (
				mac.wType = @pType
				OR (@pType = '' 
					AND mac.wType <> 'SPECIAL_OPERATE_BPLAY_ACC')  -- OP#16849 特批營運B數戶口設定管理 20180305
				)
			AND (
				mac.wYearMth = @pYearMth
				OR @pYearMth = ''
				)
	), cteCount AS (
		SELECT COUNT(1) AS wRecordCount FROM cteAgentCategoryLst
	)
	SELECT cacl.RowID ,
           cacl.wType ,
           cacl.wValue ,
           cacl.wYearMth ,
           cacl.wValue_Display ,
           cacl.wUpdBy ,
           cacl.wUpdDt ,
           cacl.wUpdByCName ,
		   cacl.wRemark,
           cc.wRecordCount
	FROM cteAgentCategoryLst AS cacl, cteCount AS cc
	ORDER BY cacl.RowID OFFSET (@pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY OPTION (RECOMPILE);
END

GO
