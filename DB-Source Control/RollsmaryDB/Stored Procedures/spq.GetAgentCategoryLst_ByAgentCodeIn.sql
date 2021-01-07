SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgentCategoryLst_ByAgentCodeIn] (
	@pType VARCHAR(30),
	@pAgentCodeIn VARCHAR(14),
	@pPageNum		AS INT = 1,
	@pPageSize		AS INT = 20

	/*
		版面: 特批營運B數戶口設定管理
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

	SET @pType = ISNULL(@pType,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');

	;WITH cteAgentCategoryLst AS (
		SELECT mac.RowID,
			mac.wType,
			mac.wValue,
			mac.wYearMth,
			CASE WHEN (ma.wAgentCode_Display IS NULL) THEN mac.wValue ELSE ma.wAgentCode_Display END AS wValue_Display,
			mac.wUpdBy,
			mac.wUpdDt,
			mu.wCName AS wUpdByCName,
			mac.wRemark,
			ma.wCName AS wValue_CName
		FROM dbo.mAgentCategory mac
		LEFT JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mac.wValue
		LEFT JOIN dbo.mUsr mu
			ON mu.RowID = mac.wUpdBy
		WHERE (
				mac.wType = @pType
				OR @pType = ''
				)
			AND (
				mac.wValue = @pAgentCodeIn
				OR @pAgentCodeIn = ''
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
		   cacl.wValue_CName,
           cc.wRecordCount
	FROM cteAgentCategoryLst AS cacl, cteCount AS cc
	ORDER BY cacl.RowID OFFSET (@pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY OPTION (RECOMPILE);
END

GO
